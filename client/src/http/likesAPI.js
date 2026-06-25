import { $host, $authHost } from './index';

export const likeNewsPost = async (newsPostId) => {
  const { data } = await $authHost.post(`api/news/${newsPostId}/like`);
  return data;
};

export const unlikeNewsPost = async (newsPostId) => {
  const { data } = await $authHost.delete(`api/news/${newsPostId}/like`);
  return data;
};

export const fetchLikesCount = async (newsPostId) => {
  const instance = localStorage.getItem('token') ? $authHost : $host;
  const { data } = await instance.get(`api/news/${newsPostId}/likes/count`);
  return data;
};
