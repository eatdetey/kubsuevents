'use strict';


module.exports = {
  up: async (queryInterface, Sequelize) => {
    await queryInterface.addColumn('users', 'username', {
      type: Sequelize.STRING,
      allowNull: true,
    });

    await queryInterface.sequelize.query(
      `UPDATE users SET username = split_part(email, '@', 1) WHERE username IS NULL;`
    );
  },

  down: async (queryInterface) => {
    await queryInterface.removeColumn('users', 'username');
  },
};
