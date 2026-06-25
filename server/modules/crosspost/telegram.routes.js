const Router = require('express');
const router = new Router();
const { requireAuth } = require('../../middleware/auth');
const asyncHandler = require('../../utils/asyncHandler');
const { parseIntId } = require('../../utils/validate');
const telegramService = require('./telegram.service');

router.post(
  '/crosspost/telegram/channels',
  requireAuth,
  asyncHandler(async (req, res) => {
    const channel = await telegramService.addChannel(req.user.id, req.body.channelId);
    return res.status(201).json({
      id: channel.id,
      channelId: channel.channel_id,
      title: channel.title,
    });
  })
);

router.delete(
  '/crosspost/telegram/channels/:id',
  requireAuth,
  asyncHandler(async (req, res) => {
    const id = parseIntId(req.params.id, 'id');
    const result = await telegramService.removeChannel(req.user.id, id);
    return res.status(200).json(result);
  })
);

router.get(
  '/crosspost/telegram/channels',
  requireAuth,
  asyncHandler(async (req, res) => {
    const channels = await telegramService.listChannels(req.user.id);
    return res.status(200).json(channels);
  })
);

router.get(
  '/crosspost/telegram/status',
  requireAuth,
  asyncHandler(async (req, res) => {
    const status = await telegramService.getTelegramStatus(req.user.id);
    return res.status(200).json(status);
  })
);

module.exports = router;
