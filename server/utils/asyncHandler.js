const ServiceError = require('./ServiceError');
const { sendError } = require('./response');

const asyncHandler = (fn) => async (req, res, next) => {
  try {
    await fn(req, res, next);
  } catch (e) {
    if (e instanceof ServiceError) {
      return sendError(res, e.message, e.status);
    }
    console.error(e);
    return sendError(res, 'Internal server error', 500);
  }
};

module.exports = asyncHandler;
