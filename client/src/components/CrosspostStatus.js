import React, { useEffect, useState } from 'react';
import { Spinner, Badge } from 'react-bootstrap';
import { fetchCrosspostLogs } from '../http/crosspostAPI';

const STATUS_LABEL = {
  pending: { text: 'Публикуется…', bg: 'secondary' },
  success: { text: 'Опубликовано', bg: 'success' },
  failed: { text: 'Ошибка', bg: 'danger' },
};

const PLATFORM_LABEL = { vk: 'ВКонтакте', telegram: 'Telegram' };

const CrosspostStatus = ({ postType, postId }) => {
  const [logs, setLogs] = useState(null);
  const [checked, setChecked] = useState(false);

  useEffect(() => {
    let alive = true;
    const timer = setTimeout(async () => {
      try {
        const data = await fetchCrosspostLogs(postType, postId);
        if (alive) setLogs(data);
      } catch (e) {
        if (alive) setLogs([]);
      } finally {
        if (alive) setChecked(true);
      }
    }, 3000);
    return () => { alive = false; clearTimeout(timer); };
  }, [postType, postId]);

  return (
    <div className="text-center" style={{ padding: 8 }}>
      <h5 style={{ fontWeight: 600, marginBottom: 12 }}>
        Публикация в социальных сетях
      </h5>

      {!checked ? (
        <div className="d-flex align-items-center justify-content-center" style={{ gap: 8, color: 'var(--color-text-muted)' }}>
          <Spinner size="sm" animation="border" /> В очереди…
        </div>
      ) : logs && logs.length > 0 ? (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
          {logs.map((l, i) => {
            const label = STATUS_LABEL[l.status] || STATUS_LABEL.pending;
            return (
              <div key={i} className="d-flex align-items-center justify-content-between"
                   style={{ padding: '8px 12px', border: '1px solid var(--color-border)', borderRadius: 10 }}>
                <span>{PLATFORM_LABEL[l.platform] || l.platform}</span>
                <span className="d-flex align-items-center" style={{ gap: 8 }}>
                  <Badge bg={label.bg}>{label.text}</Badge>
                </span>
              </div>
            );
          })}
          {logs.some((l) => l.status === 'failed' && l.errorMessage) && (
            <div style={{ fontSize: 12, color: 'var(--color-danger)', textAlign: 'left' }}>
              {logs.filter((l) => l.status === 'failed' && l.errorMessage)
                   .map((l, i) => <div key={i}>{l.errorMessage}</div>)}
            </div>
          )}
        </div>
      ) : (
        <div style={{ color: 'var(--color-text-muted)' }}>
          Задание поставлено в очередь. Статус появится после обработки воркером.
        </div>
      )}
    </div>
  );
};

export default CrosspostStatus;
