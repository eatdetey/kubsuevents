import React, { useContext, useEffect, useState } from 'react';
import { Form, Spinner } from 'react-bootstrap';
import { Link } from 'react-router-dom';
import { observer } from 'mobx-react-lite';
import { Context } from '../index';
import { CROSSPOST_SETTINGS_ROUTE } from '../utils/consts';

const CrosspostSelector = observer(({ onChange }) => {
  const { crosspost } = useContext(Context);

  const [vkEnabled, setVkEnabled] = useState(false);
  const [selectedGroupId, setSelectedGroupId] = useState('');

  const [tgEnabled, setTgEnabled] = useState(false);
  const [selectedChannelId, setSelectedChannelId] = useState('');

  useEffect(() => {
    crosspost.ensureLoaded();
  }, [crosspost]);

  const groups = crosspost.vkGroups;
  const channels = crosspost.telegramChannels;

  useEffect(() => {
    if (groups.length > 0 && !selectedGroupId) {
      setSelectedGroupId(String(groups[0].vkGroupId));
    }
  }, [groups, selectedGroupId]);

  useEffect(() => {
    if (channels.length > 0 && !selectedChannelId) {
      setSelectedChannelId(String(channels[0].channelId));
    }
  }, [channels, selectedChannelId]);

  useEffect(() => {
    const targets = [];
    if (vkEnabled && selectedGroupId) {
      targets.push({ platform: 'vk', target_id: String(selectedGroupId) });
    }
    if (tgEnabled && selectedChannelId) {
      targets.push({ platform: 'telegram', target_id: String(selectedChannelId) });
    }
    onChange(targets);
  }, [vkEnabled, selectedGroupId, tgEnabled, selectedChannelId]);

  const wrapStyle = {
    marginTop: 16,
    borderTop: '1px solid var(--color-border)',
    paddingTop: 12,
  };

  const renderVkSection = () => {
    if (crosspost.loading && !crosspost.loaded) {
      return (
        <div className="d-flex align-items-center" style={{ gap: 8, color: 'var(--color-text-muted)' }}>
          <Spinner size="sm" animation="border" /> Загрузка ВКонтакте…
        </div>
      );
    }

    if (!crosspost.vkConnected) {
      return (
        <div style={{ color: 'var(--color-text-muted)' }}>
          <Form.Check type="checkbox" id="cp-vk-disabled" disabled
            label={<>Опубликовать во ВКонтакте</>} />
          <Form.Text className="d-block mt-1">
            Подключите ВКонтакте в{' '}
            <Link to={CROSSPOST_SETTINGS_ROUTE}>настройках</Link>.
          </Form.Text>
        </div>
      );
    }

    if (groups.length === 0) {
      return (
        <div style={{ color: 'var(--color-text-muted)' }}>
          <Form.Check type="checkbox" id="cp-vk-nogroups" disabled
            label="Опубликовать во ВКонтакте" />
          <Form.Text className="d-block mt-1">
            Нет доступных групп. Убедитесь, что вы являетесь редактором или
            администратором хотя бы одной группы ВКонтакте.
          </Form.Text>
        </div>
      );
    }

    const single = groups.length === 1;
    const selected = groups.find((g) => String(g.vkGroupId) === String(selectedGroupId)) || groups[0];

    return (
      <div>
        <Form.Check
          type="checkbox"
          id="cp-vk"
          label="Опубликовать во ВКонтакте"
          checked={vkEnabled}
          onChange={(e) => setVkEnabled(e.target.checked)}
        />

        {vkEnabled && (
          <div style={{ marginTop: 8, marginLeft: 24 }}>
            {single ? (
              <div className="d-flex align-items-center" style={{ gap: 8 }}>
                {selected.photoUrl && (
                  <img src={selected.photoUrl} alt="" width={24} height={24}
                       style={{ borderRadius: '50%' }} />
                )}
                <span style={{ fontWeight: 500 }}>{selected.name}</span>
                {selected.screenName && (
                  <span style={{ color: 'var(--color-text-muted)', fontSize: 13 }}>
                    @{selected.screenName}
                  </span>
                )}
              </div>
            ) : (
              <Form.Select
                size="sm"
                value={selectedGroupId}
                onChange={(e) => setSelectedGroupId(e.target.value)}
                style={{ maxWidth: 360, borderRadius: 10 }}
              >
                {groups.map((g) => (
                  <option key={g.id} value={g.vkGroupId}>
                    {g.name}{g.screenName ? ` (@${g.screenName})` : ''}
                  </option>
                ))}
              </Form.Select>
            )}
          </div>
        )}
      </div>
    );
  };

  const renderTelegramSection = () => {
    if (crosspost.loading && !crosspost.loaded) {
      return (
        <div className="d-flex align-items-center" style={{ gap: 8, color: 'var(--color-text-muted)' }}>
          <Spinner size="sm" animation="border" /> Загрузка Telegram…
        </div>
      );
    }

    if (channels.length === 0) {
      return (
        <div style={{ color: 'var(--color-text-muted)' }}>
          <Form.Check type="checkbox" id="cp-tg-empty" disabled
            label="Опубликовать в Telegram" />
          <Form.Text className="d-block mt-1">
            Добавьте канал Telegram в{' '}
            <Link to={CROSSPOST_SETTINGS_ROUTE}>настройках</Link>.
          </Form.Text>
        </div>
      );
    }

    const single = channels.length === 1;
    const selected = channels.find((c) => String(c.channelId) === String(selectedChannelId)) || channels[0];

    return (
      <div>
        <Form.Check
          type="checkbox"
          id="cp-tg"
          label="Опубликовать в Telegram"
          checked={tgEnabled}
          onChange={(e) => setTgEnabled(e.target.checked)}
        />

        {tgEnabled && (
          <div style={{ marginTop: 8, marginLeft: 24 }}>
            {single ? (
              <span style={{ fontWeight: 500 }}>
                {selected.title || selected.channelId}
              </span>
            ) : (
              <Form.Select
                size="sm"
                value={selectedChannelId}
                onChange={(e) => setSelectedChannelId(e.target.value)}
                style={{ maxWidth: 360, borderRadius: 10 }}
              >
                {channels.map((c) => (
                  <option key={c.id} value={c.channelId}>
                    {c.title ? `${c.title} (${c.channelId})` : c.channelId}
                  </option>
                ))}
              </Form.Select>
            )}
          </div>
        )}
      </div>
    );
  };

  return (
    <div style={wrapStyle}>
      <div className="d-flex align-items-center mb-2" style={{ gap: 8 }}>
        <strong style={{ color: 'var(--color-text-primary)' }}>
          Публикация в социальных сетях
        </strong>
      </div>

      {renderVkSection()}

      <div className="mt-2">
        {renderTelegramSection()}
      </div>
    </div>
  );
});

export default CrosspostSelector;
