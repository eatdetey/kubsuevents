const {
  SocialAccount,
  VkGroup,
  CrosspostLog,
  NewsCrosspostTarget,
  EventCrosspostTarget,
} = require('../../models/models');
const { publishToQueue } = require('../../infrastructure/rabbitmq');
const ServiceError = require('../../utils/ServiceError');

const VK_API_VERSION = '5.131';
const SITE_URL = process.env.SITE_URL || 'http://localhost:3000';


async function exchangeCodeForToken({ code, codeVerifier, deviceId }) {
  const params = new URLSearchParams({
    grant_type: 'authorization_code',
    code,
    code_verifier: codeVerifier,
    client_id: process.env.VK_APP_ID || '',
    device_id: deviceId,
    redirect_uri: process.env.VK_REDIRECT_URI || '',
  });
  const res = await fetch('https://id.vk.com/oauth2/auth', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: params.toString(),
  });
  const data = await res.json();
  if (data.error) {
    throw new Error(`VK OAuth error: ${data.error} ${data.error_description || ''}`.trim());
  }
  return { accessToken: data.access_token, expiresIn: data.expires_in };
}

async function upsertVkAccount(userId, accessToken, expiresIn) {
  const tokenExpiresAt = expiresIn && Number(expiresIn) > 0
    ? new Date(Date.now() + Number(expiresIn) * 1000)
    : null;

  const existing = await SocialAccount.findOne({
    where: { user_id: userId, platform: 'vk' },
  });
  if (existing) {
    existing.access_token = accessToken;
    existing.token_expires_at = tokenExpiresAt;
    await existing.save();
    return existing;
  }
  return SocialAccount.create({
    user_id: userId,
    platform: 'vk',
    access_token: accessToken,
    token_expires_at: tokenExpiresAt,
  });
}


async function syncVkGroups(userId, accessToken) {
  const params = new URLSearchParams({
    filter: 'editor,admin',
    extended: '1',
    fields: 'name,screen_name,photo_50',
    access_token: accessToken,
    v: VK_API_VERSION,
  });
  const res = await fetch(`https://api.vk.com/method/groups.get?${params.toString()}`);
  const data = await res.json();
  if (data.error) {
    throw new Error(`VK groups.get error: ${data.error.error_code} ${data.error.error_msg}`);
  }

  const account = await SocialAccount.findOne({
    where: { user_id: userId, platform: 'vk' },
  });
  if (!account) throw new Error('VK account not found while syncing groups');

  await VkGroup.destroy({ where: { social_account_id: account.id } });

  const items = (data.response && data.response.items) || [];
  if (items.length === 0) return [];

  const rows = items.map((item) => ({
    social_account_id: account.id,
    vk_group_id: String(item.id),
    name: item.name || null,
    screen_name: item.screen_name || null,
    photo_url: item.photo_50 || null,
  }));
  await VkGroup.bulkCreate(rows);
  return rows;
}

async function getVkAccount(userId) {
  return SocialAccount.findOne({ where: { user_id: userId, platform: 'vk' } });
}

function isTokenExpired(account) {
  return account.token_expires_at != null
    && new Date(account.token_expires_at).getTime() <= Date.now();
}

async function listVkGroups(userId) {
  const account = await getVkAccount(userId);
  if (!account) {
    throw new ServiceError(404, 'VK account not connected');
  }
  if (isTokenExpired(account)) {
    throw new ServiceError(401, 'VK token expired, please reconnect');
  }
  const groups = await VkGroup.findAll({
    where: { social_account_id: account.id },
    order: [['name', 'ASC']],
  });
  return groups.map((g) => ({
    id: g.id,
    vkGroupId: g.vk_group_id,
    name: g.name,
    screenName: g.screen_name,
    photoUrl: g.photo_url,
  }));
}

async function getVkStatus(userId) {
  const account = await getVkAccount(userId);
  if (!account) {
    return { connected: false, groupsCount: 0, tokenExpiresAt: null };
  }
  const groupsCount = await VkGroup.count({ where: { social_account_id: account.id } });
  return {
    connected: true,
    groupsCount,
    tokenExpiresAt: account.token_expires_at,
  };
}

async function disconnectVk(userId) {
  await SocialAccount.destroy({ where: { user_id: userId, platform: 'vk' } });
  return { disconnected: true };
}


function truncate(text, max) {
  if (!text) return '';
  return text.length > max ? text.slice(0, max) + '…' : text;
}

function buildMessage(post, postType) {
  if (postType === 'event') {
    const parts = [
      post.title,
      '',
      truncate(post.description || post.content || '', 1000),
    ];
    if (post.date) parts.push(`\n📅 ${new Date(post.date).toLocaleString('ru-RU')}`);
    if (post.location) parts.push(`📍 ${post.location}`);
    parts.push('', `Подробнее: ${SITE_URL}/events/${post.id}`);
    return truncate(parts.join('\n'), 16000);
  }
  const msg = [
    post.title,
    '',
    truncate(post.content || post.description || '', 1000),
    '',
    `Читать полностью: ${SITE_URL}/news/${post.id}`,
  ].join('\n');
  return truncate(msg, 16000);
}

async function publishToVk({ post, groupId, accessToken, postType }) {
  const message = buildMessage(post, postType);
  const body = new URLSearchParams({
    owner_id: `-${groupId}`,
    from_group: '1',
    message,
    access_token: accessToken,
    v: VK_API_VERSION,
  });
  const res = await fetch('https://api.vk.com/method/wall.post', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: body.toString(),
  });
  const data = await res.json();
  if (data.error) {
    throw new Error(`VK wall.post error ${data.error.error_code}: ${data.error.error_msg}`);
  }
  return { externalPostId: data.response && data.response.post_id };
}


async function enqueueCrosspost(post, targets, postType) {
  if (!Array.isArray(targets) || targets.length === 0) return;

  const account = post.userId != null
    ? await SocialAccount.findOne({ where: { user_id: post.userId, platform: 'vk' } })
    : null;
  const accessToken = account ? account.access_token : null;

  const TargetModel = postType === 'event' ? EventCrosspostTarget : NewsCrosspostTarget;
  const fk = postType === 'event' ? 'event_post_id' : 'news_post_id';

  for (const target of targets) {
    const platform = target.platform;
    const targetId = String(target.target_id);

    const log = await CrosspostLog.create({
      platform,
      target_id: targetId,
      post_type: postType,
      post_id: post.id,
      status: 'pending',
    });

    await TargetModel.create({
      [fk]: post.id,
      platform,
      target_id: targetId,
      external_post_id: null,
    });

    const payload = {
      postId: post.id,
      postType,
      title: post.title,
      content: post.content || post.description,
      date: post.date || post.starts,
      location: post.location || post.place,
      groupId: targetId,
      logId: log.id,
    };

    if (platform === 'vk') {
      payload.accessToken = accessToken;
      publishToQueue('crosspost_vk', payload);
    } else if (platform === 'telegram') {
      publishToQueue('crosspost_telegram', payload);
    }
  }
}

module.exports = {
  exchangeCodeForToken,
  upsertVkAccount,
  syncVkGroups,
  getVkAccount,
  listVkGroups,
  getVkStatus,
  disconnectVk,
  publishToVk,
  enqueueCrosspost,
};
