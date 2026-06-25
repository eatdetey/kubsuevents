const {
  SocialAccount,
  TelegramChannel,
  CrosspostLog,
  NewsCrosspostTarget,
  EventCrosspostTarget,
} = require('../../models/models');
const { publishToQueue } = require('../../infrastructure/rabbitmq');
const ServiceError = require('../../utils/ServiceError');

const SITE_URL = process.env.SITE_URL || 'http://localhost:3000';


function botToken() {
  const token = process.env.TELEGRAM_BOT_TOKEN;
  if (!token) {
    throw new ServiceError(500, 'TELEGRAM_BOT_TOKEN is not configured');
  }
  return token;
}

async function callTelegram(method, params) {
  const res = await fetch(`https://api.telegram.org/bot${botToken()}/${method}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(params || {}),
  });
  const data = await res.json();
  if (!data.ok) {
    throw new Error(
      `Telegram ${method} error ${data.error_code || ''}: ${data.description || 'unknown'}`.trim()
    );
  }
  return data.result;
}

async function verifyBotAccess(channelId) {
  let chat;
  let admins;
  let me;
  try {
    chat = await callTelegram('getChat', { chat_id: channelId });
    me = await callTelegram('getMe', {});
    admins = await callTelegram('getChatAdministrators', { chat_id: channelId });
  } catch (err) {
    throw new ServiceError(
      400,
      `Не удалось получить доступ к каналу. Убедитесь, что бот добавлен в «${channelId}». (${err.message})`
    );
  }

  const isAdmin = Array.isArray(admins)
    && admins.some((a) => a.user && a.user.id === me.id);
  if (!isAdmin) {
    throw new ServiceError(
      400,
      'Бот не является администратором этого канала. Добавьте бота администратором и повторите.'
    );
  }
  return chat;
}


async function ensureTelegramAccount(userId) {
  const existing = await SocialAccount.findOne({
    where: { user_id: userId, platform: 'telegram' },
  });
  if (existing) return existing;
  return SocialAccount.create({
    user_id: userId,
    platform: 'telegram',
    access_token: null,
    token_expires_at: null,
  });
}

async function getTelegramAccount(userId) {
  return SocialAccount.findOne({ where: { user_id: userId, platform: 'telegram' } });
}

async function addChannel(userId, channelId) {
  const normalized = String(channelId || '').trim();
  if (!normalized) {
    throw new ServiceError(400, 'channelId is required');
  }

  const chat = await verifyBotAccess(normalized);
  const title = chat.title || chat.username || null;

  const account = await ensureTelegramAccount(userId);

  const existing = await TelegramChannel.findOne({
    where: { social_account_id: account.id, channel_id: normalized },
  });
  if (existing) {
    existing.title = title;
    await existing.save();
    return existing;
  }
  return TelegramChannel.create({
    social_account_id: account.id,
    channel_id: normalized,
    title,
  });
}

async function removeChannel(userId, channelRowId) {
  const account = await getTelegramAccount(userId);
  if (!account) {
    throw new ServiceError(404, 'Telegram account not connected');
  }
  const deleted = await TelegramChannel.destroy({
    where: { id: channelRowId, social_account_id: account.id },
  });
  if (deleted === 0) {
    throw new ServiceError(404, 'Channel not found');
  }
  return { removed: true };
}

async function listChannels(userId) {
  const account = await getTelegramAccount(userId);
  if (!account) return [];
  const channels = await TelegramChannel.findAll({
    where: { social_account_id: account.id },
    order: [['id', 'ASC']],
  });
  return channels.map((c) => ({
    id: c.id,
    channelId: c.channel_id,
    title: c.title,
  }));
}

async function getTelegramStatus(userId) {
  const account = await getTelegramAccount(userId);
  if (!account) {
    return { connected: false, channelsCount: 0 };
  }
  const channelsCount = await TelegramChannel.count({
    where: { social_account_id: account.id },
  });
  return { connected: channelsCount > 0, channelsCount };
}


function truncate(text, max) {
  if (!text) return '';
  return text.length > max ? text.slice(0, max) + '…' : text;
}

function buildPostText(post) {
  if (post.type === 'event') {
    const parts = [
      `📢 ${post.title}`,
      '',
      truncate(post.description || '', 1000),
    ];
    if (post.date) parts.push(`\n📅 ${new Date(post.date).toLocaleString('ru-RU')}`);
    if (post.location) parts.push(`📍 ${post.location}`);
    parts.push('', `🔗 Подробнее: ${SITE_URL}/events/${post.id}`);
    return truncate(parts.join('\n'), 4000);
  }
  const msg = [
    `📰 ${post.title}`,
    '',
    truncate(post.description || '', 1000),
    '',
    `🔗 Читать полностью: ${SITE_URL}/news/${post.id}`,
  ].join('\n');
  return truncate(msg, 4000);
}

async function publishToChannel(channelId, post) {
  const text = buildPostText(post);
  const result = await callTelegram('sendMessage', {
    chat_id: channelId,
    text,
    disable_web_page_preview: false,
  });
  return { externalPostId: result && result.message_id };
}

module.exports = {
  addChannel,
  removeChannel,
  listChannels,
  getTelegramStatus,
  publishToChannel,
  buildPostText,
};
