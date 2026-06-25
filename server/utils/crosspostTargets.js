function parseCrosspostTargets(raw) {
  if (raw === undefined || raw === null || raw === '') return [];
  let arr = raw;
  if (typeof raw === 'string') {
    try { arr = JSON.parse(raw); } catch (_) { return []; }
  }
  if (!Array.isArray(arr)) return [];
  const out = [];
  for (const item of arr) {
    if (!item || typeof item !== 'object') continue;
    const platform = item.platform;
    const targetId = item.target_id;
    if ((platform === 'vk' || platform === 'telegram') && targetId != null && targetId !== '') {
      out.push({ platform, target_id: String(targetId) });
    }
  }
  return out;
}

module.exports = { parseCrosspostTargets };
