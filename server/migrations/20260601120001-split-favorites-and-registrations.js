'use strict';


module.exports = {
  up: async (queryInterface, Sequelize) => {
    await queryInterface.sequelize.query('CREATE EXTENSION IF NOT EXISTS pgcrypto;');

    await queryInterface.createTable('event_registrations', {
      id: {
        type: Sequelize.INTEGER,
        autoIncrement: true,
        primaryKey: true,
        allowNull: false,
      },
      user_id: {
        type: Sequelize.INTEGER,
        allowNull: false,
        references: { model: 'users', key: 'id' },
        onUpdate: 'CASCADE',
        onDelete: 'CASCADE',
      },
      event_post_id: {
        type: Sequelize.INTEGER,
        allowNull: false,
        references: { model: 'eventposts', key: 'id' },
        onUpdate: 'CASCADE',
        onDelete: 'CASCADE',
      },
      ticket_uuid: {
        type: Sequelize.UUID,
        allowNull: false,
        unique: true,
        defaultValue: Sequelize.literal('gen_random_uuid()'),
      },
      is_attended: {
        type: Sequelize.BOOLEAN,
        allowNull: false,
        defaultValue: false,
      },
      registered_at: {
        type: Sequelize.DATE,
        allowNull: false,
        defaultValue: Sequelize.literal('NOW()'),
      },
    });

    await queryInterface.addIndex('event_registrations', ['user_id', 'event_post_id'], {
      unique: true,
      name: 'event_registrations_user_event_unique',
    });

    await queryInterface.sequelize.query(`
      INSERT INTO event_registrations
        (user_id, event_post_id, ticket_uuid, is_attended, registered_at)
      SELECT
        "userId", "eventpostId", ticket_uuid, is_attended, registered_at
      FROM watchlists
      WHERE registered_at IS NOT NULL;
    `);

    await queryInterface.sequelize.query(`
      DELETE FROM watchlists WHERE registered_at IS NOT NULL;
    `);

    await queryInterface.removeColumn('watchlists', 'registered_at');
    await queryInterface.removeColumn('watchlists', 'is_attended');
    await queryInterface.removeColumn('watchlists', 'ticket_uuid');
  },

  down: async (queryInterface, Sequelize) => {
    await queryInterface.addColumn('watchlists', 'ticket_uuid', {
      type: Sequelize.UUID,
      allowNull: false,
      defaultValue: Sequelize.literal('gen_random_uuid()'),
      unique: true,
    });
    await queryInterface.addColumn('watchlists', 'is_attended', {
      type: Sequelize.BOOLEAN,
      allowNull: false,
      defaultValue: false,
    });
    await queryInterface.addColumn('watchlists', 'registered_at', {
      type: Sequelize.DATE,
      allowNull: true,
    });

    await queryInterface.sequelize.query(`
      INSERT INTO watchlists
        ("userId", "eventpostId", ticket_uuid, is_attended, registered_at, "createdAt", "updatedAt")
      SELECT user_id, event_post_id, ticket_uuid, is_attended, registered_at, registered_at, NOW()
      FROM event_registrations
      ON CONFLICT ("userId", "eventpostId") DO UPDATE SET
        ticket_uuid   = EXCLUDED.ticket_uuid,
        is_attended   = EXCLUDED.is_attended,
        registered_at = EXCLUDED.registered_at;
    `);

    await queryInterface.dropTable('event_registrations');
  },
};
