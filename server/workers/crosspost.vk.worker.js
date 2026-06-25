require('dotenv').config();

const { connect, getChannel } = require('../infrastructure/rabbitmq');
const {
  CrosspostLog,
  NewsCrosspostTarget,
  EventCrosspostTarget,
} = require('../models/models');

const QUEUE = 'crosspost_vk';

async function markLog(logId, status, errorMessage = null) {
  if (!logId) return;
  await CrosspostLog.update(
    { status, error_message: errorMessage },
    { where: { id: logId } }
  );
}

async function saveExternalPostId(payload, externalPostId) {
  if (externalPostId == null) return;
  const Model = payload.postType === 'event'
    ? EventCrosspostTarget
    : NewsCrosspostTarget;
  const fk = payload.postType === 'event' ? 'event_post_id' : 'news_post_id';
  try {
    await Model.update(
      { external_post_id: String(externalPostId) },
      { where: { [fk]: payload.postId, platform: 'vk', target_id: String(payload.groupId) } }
    );
  } catch (e) {
    console.warn('[worker:vk] could not save external_post_id:', e.message);
  }
}

async function processMessage(payload) {
  const { publishToVk } = require('../modules/crosspost/vk.service');

  const { externalPostId } = await publishToVk({
    post: {
      id: payload.postId,
      title: payload.title,
      content: payload.content,
      description: payload.content,
      date: payload.date,
      location: payload.location,
    },
    groupId: payload.groupId,
    accessToken: payload.accessToken,
    postType: payload.postType,
  });

  await saveExternalPostId(payload, externalPostId);
  await markLog(payload.logId, 'success', null);
}

async function start() {
  await connect();
  const channel = getChannel();
  await channel.prefetch(1);

  console.log(`[worker:vk] waiting for messages on "${QUEUE}"`);

  channel.consume(QUEUE, async (msg) => {
    if (!msg) return;

    let payload;
    try {
      payload = JSON.parse(msg.content.toString());
    } catch (e) {
      console.error('[worker:vk] bad JSON payload, dropping:', e.message);
      channel.nack(msg, false, false);
      return;
    }

    try {
      await processMessage(payload);
      channel.ack(msg);
      console.log(`[worker:vk] published log#${payload.logId} → success`);
    } catch (err) {
      if (msg.fields.redelivered) {
        await markLog(payload.logId, 'failed', err.message);
        channel.nack(msg, false, false);
        console.error(`[worker:vk] log#${payload.logId} failed permanently:`, err.message);
      } else {
        channel.nack(msg, false, true);
        console.warn(`[worker:vk] log#${payload.logId} failed, requeued:`, err.message);
      }
    }
  }, { noAck: false });
}

start().catch((e) => {
  console.error('[worker:vk] fatal:', e.message);
  process.exit(1);
});
