'use strict';


const NEW_ROLES = ['USER', 'SECURITY', 'EDITOR', 'MOD', 'ADMIN'];

module.exports = {
  up: async (queryInterface) => {
    await queryInterface.sequelize.query(`
      UPDATE users
      SET role = CASE LOWER(role)
        WHEN 'user'      THEN 'USER'
        WHEN 'moderator' THEN 'MOD'
        WHEN 'admin'     THEN 'ADMIN'
        ELSE role
      END;
    `);

    await queryInterface.sequelize.query(
      'ALTER TABLE users DROP CONSTRAINT IF EXISTS users_role_check;'
    );

    const allowed = NEW_ROLES.map((r) => `'${r}'`).join(', ');
    await queryInterface.sequelize.query(
      `ALTER TABLE users ADD CONSTRAINT users_role_check CHECK (role IN (${allowed}));`
    );

    await queryInterface.sequelize.query(
      `ALTER TABLE users ALTER COLUMN role SET DEFAULT 'USER';`
    );
  },

  down: async (queryInterface) => {
    await queryInterface.sequelize.query(
      'ALTER TABLE users DROP CONSTRAINT IF EXISTS users_role_check;'
    );

    await queryInterface.sequelize.query(`
      UPDATE users
      SET role = CASE role
        WHEN 'USER'     THEN 'user'
        WHEN 'SECURITY' THEN 'user'
        WHEN 'EDITOR'   THEN 'user'
        WHEN 'MOD'      THEN 'moderator'
        WHEN 'ADMIN'    THEN 'admin'
        ELSE role
      END;
    `);

    await queryInterface.sequelize.query(
      `ALTER TABLE users ALTER COLUMN role SET DEFAULT 'USER';`
    );
  },
};
