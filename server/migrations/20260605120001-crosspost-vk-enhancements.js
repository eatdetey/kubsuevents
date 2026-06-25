'use strict';


module.exports = {
  up: async (queryInterface, Sequelize) => {
    await queryInterface.addColumn('vk_groups', 'photo_url', {
      type: Sequelize.STRING(512),
      allowNull: true,
    });

    await queryInterface.sequelize.query(
      `ALTER TYPE "enum_crosspost_logs_status" ADD VALUE IF NOT EXISTS 'pending';`
    );
    await queryInterface.sequelize.query(
      `ALTER TABLE "crosspost_logs" ALTER COLUMN "status" SET DEFAULT 'pending';`
    );

    await queryInterface.sequelize.query(
      `ALTER TABLE "vk_groups" DROP CONSTRAINT IF EXISTS "vk_groups_social_account_id_fkey";`
    );
    await queryInterface.addConstraint('vk_groups', {
      fields: ['social_account_id'],
      type: 'foreign key',
      name: 'vk_groups_social_account_id_fkey',
      references: { table: 'social_accounts', field: 'id' },
      onUpdate: 'CASCADE',
      onDelete: 'CASCADE',
    });
  },

  down: async (queryInterface) => {
    await queryInterface.sequelize.query(
      `ALTER TABLE "vk_groups" DROP CONSTRAINT IF EXISTS "vk_groups_social_account_id_fkey";`
    );
    await queryInterface.addConstraint('vk_groups', {
      fields: ['social_account_id'],
      type: 'foreign key',
      name: 'vk_groups_social_account_id_fkey',
      references: { table: 'social_accounts', field: 'id' },
      onUpdate: 'CASCADE',
    });

    await queryInterface.sequelize.query(
      `ALTER TABLE "crosspost_logs" ALTER COLUMN "status" DROP DEFAULT;`
    );

    await queryInterface.removeColumn('vk_groups', 'photo_url');
  },
};
