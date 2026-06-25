const jwt = require('jsonwebtoken');

module.exports = function optionalAuth(req, res, next) {
  if (req.method === 'OPTIONS') return next();
  const header = req.headers.authorization;
  if (!header) return next();
  const token = header.split(' ')[1];
  if (!token) return next();
  try {
    req.user = jwt.verify(token, process.env.SECRET_KEY);
  } catch (e) {
  }
  return next();
};
