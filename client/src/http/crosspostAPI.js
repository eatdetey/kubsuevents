import { $authHost } from './index';

export const fetchVkStatus = async () => {
  const { data } = await $authHost.get('api/crosspost/vk/status');
  return data;
};

export const fetchVkGroups = async () => {
  const { data } = await $authHost.get('api/crosspost/vk/groups');
  return data;
};

export const disconnectVk = async () => {
  const { data } = await $authHost.get('api/auth/vk/disconnect');
  return data;
};


export const fetchTelegramStatus = async () => {
  const { data } = await $authHost.get('api/crosspost/telegram/status');
  return data;
};

export const fetchTelegramChannels = async () => {
  const { data } = await $authHost.get('api/crosspost/telegram/channels');
  return data;
};

export const addTelegramChannel = async (channelId) => {
  const { data } = await $authHost.post('api/crosspost/telegram/channels', { channelId });
  return data;
};

export const removeTelegramChannel = async (id) => {
  const { data } = await $authHost.delete(`api/crosspost/telegram/channels/${id}`);
  return data;
};

export const fetchCrosspostLogs = async (postType, postId) => {
  const { data } = await $authHost.get(`api/crosspost/logs/${postType}/${postId}`);
  return data;
};

export const buildVkConnectUrl = () => {
  const base = process.env.REACT_APP_API_URL || '';
  const token = localStorage.getItem('token') || '';
  return `${base}/api/auth/vk?token=${encodeURIComponent(token)}`;
};
