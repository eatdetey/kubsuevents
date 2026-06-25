require('dotenv').config();

const { connect, getChannel } = require('../infrastructure/rabbitmq');
const {
  CrosspostLog,
  NewsCrosspostTarget,
  EventCrosspostTarget,
} = require('../models/models');

const QUEUE = 'crosspost_telegram';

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
      { where: { [fk]: payload.postId, platform: 'telegram', target_id: String(payload.groupId) } }
    );
  } catch (e) {
    console.warn('[worker:telegram] could not save external_post_id:', e.message);
  }
}

async function processMessage(payload) {
  const { publishToChannel } = require('../modules/crosspost/telegram.service');

  const { externalPostId } = await publishToChannel(payload.groupId, {
    id: payload.postId,
    title: payload.title,
    description: payload.content,
    date: payload.date,
    location: payload.location,
    type: payload.postType,
  });

  await saveExternalPostId(payload, externalPostId);
  await markLog(payload.logId, 'success', null);
}

async function start() {
  await connect();
  const channel = getChannel();
  await channel.prefetch(1);

  console.log(`[worker:telegram] waiting for messages on "${QUEUE}"`);

  channel.consume(QUEUE, async (msg) => {
    if (!msg) return;

    let payload;
    try {
      payload = JSON.parse(msg.content.toString());
    } catch (e) {
      console.error('[worker:telegram] bad JSON payload, dropping:', e.message);
      channel.nack(msg, false, false);
      return;
    }

    try {
      await processMessage(payload);
      channel.ack(msg);
      console.log(`[worker:telegram] published log#${payload.logId} → success`);
    } catch (err) {
      if (msg.fields.redelivered) {
        await markLog(payload.logId, 'failed', err.message);
        channel.nack(msg, false, false);
        console.error(`[worker:telegram] log#${payload.logId} failed permanently:`, err.message);
      } else {
        channel.nack(msg, false, true);
        console.warn(`[worker:telegram] log#${payload.logId} failed, requeued:`, err.message);
      }
    }
  }, { noAck: false });
}

start().catch((e) => {
  console.error('[worker:telegram] fatal:', e.message);
  process.exit(1);
});
