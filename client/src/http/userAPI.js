import { $authHost, $host } from './index';
import { jwtDecode } from 'jwt-decode';

export const registration = async (email, password, username) => {
  const body = { email, password };
  if (username) body.username = username;
  const { data } = await $host.post('api/user/registration', body);
  localStorage.setItem('token', data.token);
  return jwtDecode(data.token);
};

export const login = async (email, password) => {
  const { data } = await $host.post('api/user/login', { email, password });
  localStorage.setItem('token', data.token);
  return jwtDecode(data.token);
};

export const check = async () => {
  const { data } = await $authHost.get('api/user/auth');
  localStorage.setItem('token', data.token);
  return jwtDecode(data.token);
};

export const fetchProfile = async () => {
  const { data } = await $authHost.get('api/user/profile');
  return data;
};

export const updateProfile = async (updateData) => {
  const { data } = await $authHost.put('api/user/profile', updateData);
  return data;
};

