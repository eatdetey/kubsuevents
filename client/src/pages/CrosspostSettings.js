import React, { useContext, useEffect, useState } from 'react';
import { Container, Spinner, Button, Alert, Form, InputGroup } from 'react-bootstrap';
import { observer } from 'mobx-react-lite';
import { useSearchParams } from 'react-router-dom';
import { toast } from 'react-toastify';
import { Context } from '../index';
import {
  fetchVkStatus,
  fetchVkGroups,
  disconnectVk,
  buildVkConnectUrl,
  fetchTelegramChannels,
  addTelegramChannel,
  removeTelegramChannel,
} from '../http/crosspostAPI';

const CrosspostSettings = observer(() => {
  const { crosspost } = useContext(Context);
  const [searchParams, setSearchParams] = useSearchParams();

  const [status, setStatus] = useState(null);
  const [groups, setGroups] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [disconnecting, setDisconnecting] = useState(false);

  const [tgChannels, setTgChannels] = useState([]);
  const [tgLoading, setTgLoading] = useState(true);
  const [tgInput, setTgInput] = useState('');
  const [tgAdding, setTgAdding] = useState(false);
  const [tgRemovingId, setTgRemovingId] = useState(null);

  const load = async () => {
    setLoading(true);
    setError(null);
    try {
      const st = await fetchVkStatus();
      setStatus(st);
      if (st.connected) {
        try {
          setGroups(await fetchVkGroups());
        } catch (e) {
          if (e.response?.status === 401) {
            setError('Токен ВКонтакте истёк. Переподключите аккаунт.');
          }
          setGroups([]);
        }
      } else {
        setGroups([]);
      }
    } catch (e) {
      setError('Не удалось загрузить статус ВКонтакте');
    } finally {
      setLoading(false);
    }
  };

  const loadTelegram = async () => {
    setTgLoading(true);
    try {
      setTgChannels(await fetchTelegramChannels());
    } catch (e) {
      setTgChannels([]);
    } finally {
      setTgLoading(false);
    }
  };

  const handleAddTelegram = async (e) => {
    e.preventDefault();
    const channelId = tgInput.trim();
    if (!channelId) return;
    setTgAdding(true);
    try {
      await addTelegramChannel(channelId);
      setTgInput('');
      await loadTelegram();
      crosspost.invalidate();
      toast.success('Канал Telegram добавлен');
    } catch (err) {
      toast.error(err.response?.data?.message || 'Не удалось добавить канал');
    } finally {
      setTgAdding(false);
    }
  };

  const handleRemoveTelegram = async (id) => {
    setTgRemovingId(id);
    try {
      await removeTelegramChannel(id);
      await loadTelegram();
      crosspost.invalidate();
      toast.success('Канал Telegram удалён');
    } catch (err) {
      toast.error('Не удалось удалить канал');
    } finally {
      setTgRemovingId(null);
    }
  };

  useEffect(() => {
    load();
    loadTelegram();
    if (searchParams.get('connected') === 'vk') {
      toast.success('ВКонтакте подключён');
      crosspost.invalidate();
      setSearchParams({}, { replace: true });
    } else if (searchParams.get('error') === 'vk_oauth') {
      toast.error('Не удалось подключить ВКонтакте');
      setSearchParams({}, { replace: true });
    }
  }, []);

  const handleConnect = () => {
    window.location.href = buildVkConnectUrl();
  };

  const handleRefreshGroups = () => {
    window.location.href = buildVkConnectUrl();
  };

  const handleDisconnect = async () => {
    setDisconnecting(true);
    try {
      await disconnectVk();
      crosspost.invalidate();
      setStatus({ connected: false, groupsCount: 0, tokenExpiresAt: null });
      setGroups([]);
      toast.success('ВКонтакте отключён');
    } catch (e) {
      toast.error('Не удалось отключить ВКонтакте');
    } finally {
      setDisconnecting(false);
    }
  };

  return (
    <Container className="mt-4" style={{ maxWidth: 720 }}>
      <h2 style={{ fontWeight: 700, marginBottom: 24 }}>Кросс-постинг</h2>

      <div className="app-card" style={{ padding: 24, borderRadius: 20, marginBottom: 24 }}>
        <div className="d-flex align-items-center" style={{ gap: 10, marginBottom: 16 }}>
          <span style={{
            width: 32, height: 32, borderRadius: 8, background: '#0077FF',
            color: '#fff', display: 'inline-flex', alignItems: 'center',
            justifyContent: 'center', fontWeight: 700, fontSize: 14,
          }}>VK</span>
          <h3 style={{ fontSize: 20, fontWeight: 600, margin: 0 }}>ВКонтакте</h3>
        </div>

        {loading ? (
          <div className="d-flex justify-content-center py-3">
            <Spinner animation="border" />
          </div>
        ) : error ? (
          <>
            <Alert variant="warning">{error}</Alert>
            <Button variant="primary" className="btn-rounded-md" onClick={handleConnect}>
              Переподключить ВКонтакте
            </Button>
          </>
        ) : !status?.connected ? (
          <>
            <p style={{ color: 'var(--color-text-muted)', marginBottom: 16 }}>
              ВКонтакте не подключён
            </p>
            <Button variant="primary" className="btn-rounded-md" onClick={handleConnect}>
              Подключить ВКонтакте
            </Button>
          </>
        ) : (
          <>
            <p style={{ color: 'var(--color-success)', marginBottom: 16 }}>
              ВКонтакте подключён
            </p>

            {groups.length === 0 ? (
              <Alert variant="light" style={{ border: '1px solid var(--color-border)' }}>
                Нет доступных групп. Убедитесь, что вы являетесь редактором или
                администратором хотя бы одной группы ВКонтакте, и обновите список.
              </Alert>
            ) : (
              <div style={{ display: 'flex', flexDirection: 'column', gap: 10, marginBottom: 16 }}>
                {groups.map((g) => (
                  <div key={g.id} className="d-flex align-items-center"
                       style={{ gap: 12, padding: 8, border: '1px solid var(--color-border)', borderRadius: 12 }}>
                    {g.photoUrl ? (
                      <img src={g.photoUrl} alt="" width={40} height={40}
                           style={{ borderRadius: '50%' }} />
                    ) : (
                      <span style={{ width: 40, height: 40, borderRadius: '50%',
                        background: 'var(--color-surface-muted)', display: 'inline-block' }} />
                    )}
                    <div style={{ minWidth: 0 }}>
                      <div style={{ fontWeight: 600 }}>{g.name}</div>
                      {g.screenName && (
                        <div style={{ fontSize: 13, color: 'var(--color-text-muted)' }}>
                          @{g.screenName}
                        </div>
                      )}
                    </div>
                  </div>
                ))}
              </div>
            )}

            <div className="d-flex flex-wrap" style={{ gap: 8 }}>
              <Button variant="outline-primary" className="btn-rounded-md" onClick={handleRefreshGroups}>
                Обновить список групп
              </Button>
              <Button
                variant="outline-danger"
                className="btn-rounded-md"
                onClick={handleDisconnect}
                disabled={disconnecting}
              >
                {disconnecting ? 'Отключение…' : 'Отключить'}
              </Button>
            </div>
          </>
        )}
      </div>

      <div className="app-card" style={{ padding: 24, borderRadius: 20 }}>
        <div className="d-flex align-items-center" style={{ gap: 10, marginBottom: 16 }}>
          <span style={{
            width: 32, height: 32, borderRadius: 8, background: '#229ED9',
            color: '#fff', display: 'inline-flex', alignItems: 'center',
            justifyContent: 'center', fontWeight: 700, fontSize: 12,
          }}>TG</span>
          <h3 style={{ fontSize: 20, fontWeight: 600, margin: 0 }}>Telegram</h3>
        </div>

        <p style={{ color: 'var(--color-text-muted)', marginBottom: 16 }}>
          Добавьте бота <strong>@kubgu_news_bot</strong> администратором в канал или
          группу, затем укажите его идентификатор (например,{' '}
          <code>@kubgu_official</code> или <code>-1001234567890</code>).
        </p>

        <Form onSubmit={handleAddTelegram} className="mb-3">
          <InputGroup>
            <Form.Control
              placeholder="@channel или -100..."
              value={tgInput}
              onChange={(e) => setTgInput(e.target.value)}
              disabled={tgAdding}
            />
            <Button
              type="submit"
              variant="primary"
              className="btn-rounded-md"
              disabled={tgAdding || !tgInput.trim()}
            >
              {tgAdding ? 'Добавление…' : 'Добавить'}
            </Button>
          </InputGroup>
        </Form>

        {tgLoading ? (
          <div className="d-flex justify-content-center py-3">
            <Spinner animation="border" />
          </div>
        ) : tgChannels.length === 0 ? (
          <Alert variant="light" style={{ border: '1px solid var(--color-border)', margin: 0 }}>
            Каналы Telegram пока не добавлены.
          </Alert>
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
            {tgChannels.map((c) => (
              <div key={c.id} className="d-flex align-items-center justify-content-between"
                   style={{ gap: 12, padding: 8, border: '1px solid var(--color-border)', borderRadius: 12 }}>
                <div style={{ minWidth: 0 }}>
                  <div style={{ fontWeight: 600 }}>{c.title || c.channelId}</div>
                  {c.title && (
                    <div style={{ fontSize: 13, color: 'var(--color-text-muted)' }}>
                      {c.channelId}
                    </div>
                  )}
                </div>
                <Button
                  variant="outline-danger"
                  size="sm"
                  className="btn-rounded-md"
                  onClick={() => handleRemoveTelegram(c.id)}
                  disabled={tgRemovingId === c.id}
                >
                  {tgRemovingId === c.id ? 'Удаление…' : 'Удалить'}
                </Button>
              </div>
            ))}
          </div>
        )}
      </div>
    </Container>
  );
});

export default CrosspostSettings;
