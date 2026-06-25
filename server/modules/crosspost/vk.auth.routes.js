const Router = require('express');
const crypto = require('crypto');
const jwt = require('jsonwebtoken');
const router = new Router();
const { requireAuth } = require('../../middleware/auth');
const asyncHandler = require('../../utils/asyncHandler');
const vkService = require('./vk.service');

const CLIENT_URL = process.env.CLIENT_URL || 'http://localhost:3000';

const PENDING_TTL_MS = 10 * 60 * 1000;
const pendingAuth = new Map();

function prunePending() {
  const now = Date.now();
  for (const [key, value] of pendingAuth) {
    if (now - value.ts > PENDING_TTL_MS) pendingAuth.delete(key);
  }
}

function base64url(buf) {
  return buf.toString('base64').replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

function authFromQueryOrHeader(req, res, next) {
  let token = req.query.token;
  if (!token && req.headers.authorization) {
    token = req.headers.authorization.split(' ')[1];
  }
  if (!token) return res.status(401).json({ message: 'Не авторизован' });
  try {
    req.user = jwt.verify(token, process.env.SECRET_KEY);
    return next();
  } catch (e) {
    return res.status(401).json({ message: 'Не авторизован' });
  }
}

router.get('/auth/vk', authFromQueryOrHeader, (req, res) => {
  prunePending();

  const state = base64url(crypto.randomBytes(24));
  const codeVerifier = base64url(crypto.randomBytes(48));
  const codeChallenge = base64url(crypto.createHash('sha256').update(codeVerifier).digest());

  pendingAuth.set(state, { userId: req.user.id, codeVerifier, ts: Date.now() });

  const params = new URLSearchParams({
    response_type: 'code',
    client_id: process.env.VK_APP_ID || '',
    redirect_uri: process.env.VK_REDIRECT_URI || '',
    scope: 'wall groups',
    state,
    code_challenge: codeChallenge,
    code_challenge_method: 'S256',
  });

  res.redirect(`https://id.vk.com/authorize?${params.toString()}`);
});

router.get('/auth/vk/callback', asyncHandler(async (req, res) => {
  const { code, state, device_id: deviceId } = req.query;

  const pending = state ? pendingAuth.get(state) : null;
  if (pending) pendingAuth.delete(state);

  if (!code || !deviceId || !pending) {
    return res.redirect(`${CLIENT_URL}/settings/crosspost?error=vk_oauth`);
  }

  const userId = pending.userId;

  try {
    const { accessToken, expiresIn } = await vkService.exchangeCodeForToken({
      code,
      codeVerifier: pending.codeVerifier,
      deviceId,
    });
    await vkService.upsertVkAccount(userId, accessToken, expiresIn);
    try {
      await vkService.syncVkGroups(userId, accessToken);
    } catch (syncErr) {
      console.error('[vk.callback] group sync failed:', syncErr.message);
    }
    return res.redirect(`${CLIENT_URL}/settings/crosspost?connected=vk`);
  } catch (err) {
    console.error('[vk.callback] error:', err.message);
    return res.redirect(`${CLIENT_URL}/settings/crosspost?error=vk_oauth`);
  }
}));

router.get('/auth/vk/disconnect', requireAuth, asyncHandler(async (req, res) => {
  const result = await vkService.disconnectVk(req.user.id);
  return res.status(200).json(result);
}));

module.exports = router;
