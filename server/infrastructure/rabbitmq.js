const amqp = require('amqplib');

const QUEUES = ['crosspost_vk', 'crosspost_telegram'];
const RECONNECT_DELAY_MS = 5000;

let connection = null;
let channel = null;
let reconnectTimer = null;

async function connect() {
  try {
    const url = process.env.RABBITMQ_URL || 'amqp://localhost:5672';
    connection = await amqp.connect(url);

    connection.on('error', (err) => {
      console.error('[RabbitMQ] connection error:', err.message);
    });
    connection.on('close', () => {
      console.warn('[RabbitMQ] connection closed — will reconnect in 5s');
      channel = null;
      connection = null;
      scheduleReconnect();
    });

    channel = await connection.createChannel();
    for (const q of QUEUES) {
      await channel.assertQueue(q, { durable: true });
    }

    console.log('[RabbitMQ] connected, queues asserted:', QUEUES.join(', '));
    return channel;
  } catch (err) {
    console.warn(`[RabbitMQ] connect failed (${err.message}) — retrying in 5s`);
    channel = null;
    connection = null;
    scheduleReconnect();
    return null;
  }
}

function scheduleReconnect() {
  if (reconnectTimer) return;
  reconnectTimer = setTimeout(() => {
    reconnectTimer = null;
    connect();
  }, RECONNECT_DELAY_MS);
}

function getChannel() {
  if (!channel) {
    throw new Error('RabbitMQ channel is not initialized');
  }
  return channel;
}

function publishToQueue(queueName, payload) {
  const ch = getChannel();
  const buf = Buffer.from(JSON.stringify(payload));
  return ch.sendToQueue(queueName, buf, { persistent: true });
}

module.exports = { connect, getChannel, publishToQueue, QUEUES };
