const { User } = require('../../models/models');
const { ROLES } = require('../../constants/roles');
const ServiceError = require('../../utils/ServiceError');

const USER_ATTRS = ['id', 'email', 'username', 'role', 'createdAt'];

function toUserDTO(user) {
  return {
    id: user.id,
    email: user.email,
    username: user.username,
    role: user.role,
    createdAt: user.createdAt,
  };
}

async function listUsers() {
  const users = await User.findAll({
    attributes: USER_ATTRS,
    order: [['createdAt', 'DESC']],
  });
  return users.map(toUserDTO);
}

async function changeUserRole(adminId, targetUserId, newRole) {
  if (!Object.values(ROLES).includes(newRole)) {
    throw new ServiceError(
      400,
      `Unknown role; expected one of ${Object.values(ROLES).join(', ')}`
    );
  }

  if (adminId === targetUserId) {
    throw new ServiceError(400, 'Cannot change your own role');
  }

  const user = await User.findByPk(targetUserId, { attributes: USER_ATTRS });
  if (!user) {
    throw new ServiceError(404, 'User not found');
  }

  if (user.role === newRole) {
    return toUserDTO(user);
  }

  user.role = newRole;
  await user.save();
  return toUserDTO(user);
}

module.exports = { changeUserRole, listUsers };
