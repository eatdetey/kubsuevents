const Router = require('express');
const router = new Router();
const { requireAuth, requireMinRole } = require('../../middleware/auth');
const { ROLES } = require('../../constants/roles');
const asyncHandler = require('../../utils/asyncHandler');
const { parseIntId } = require('../../utils/validate');
const ServiceError = require('../../utils/ServiceError');
const { CrosspostLog } = require('../../models/models');
const vkService = require('./vk.service');

router.get('/crosspost/vk/groups', requireAuth, asyncHandler(async (req, res) => {
  const groups = await vkService.listVkGroups(req.user.id);
  return res.status(200).json(groups);
}));

router.get('/crosspost/vk/status', requireAuth, asyncHandler(async (req, res) => {
  const status = await vkService.getVkStatus(req.user.id);
  return res.status(200).json(status);
}));

router.get(
  '/crosspost/logs/:postType/:postId',
  requireMinRole(ROLES.EDITOR),
  asyncHandler(async (req, res) => {
    const { postType } = req.params;
    if (postType !== 'news' && postType !== 'event') {
      throw new ServiceError(400, 'postType must be "news" or "event"');
    }
    const postId = parseIntId(req.params.postId, 'postId');

    const logs = await CrosspostLog.findAll({
      where: { post_type: postType, post_id: postId },
      order: [['created_at', 'ASC']],
    });
    return res.status(200).json(
      logs.map((l) => ({
        platform: l.platform,
        targetId: l.target_id,
        status: l.status,
        errorMessage: l.error_message,
        createdAt: l.created_at,
      }))
    );
  })
);

module.exports = router;
