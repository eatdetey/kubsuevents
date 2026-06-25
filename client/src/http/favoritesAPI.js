import { $authHost } from './index';


export const fetchFavorites = async () => {
  const { data } = await $authHost.get('api/favorites');
  return data;
};

export const addFavorite = async (eventPostId) => {
  const { data } = await $authHost.post(`api/favorites/${eventPostId}`);
  return data;
};

export const removeFavorite = async (eventPostId) => {
  const { data } = await $authHost.delete(`api/favorites/${eventPostId}`);
  return data;
};
