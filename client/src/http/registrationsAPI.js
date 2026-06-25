import { $authHost } from './index';

export const registerForEvent = async (eventId) => {
  const { data } = await $authHost.post(`api/events/${eventId}/register`);
  return data;
};

export const fetchMyTicket = async (eventId) => {
  const { data } = await $authHost.get(`api/events/${eventId}/ticket`);
  return data;
};

export const cancelRegistration = async (eventId) => {
  const { data } = await $authHost.delete(`api/events/${eventId}/register`);
  return data;
};

export const fetchEventRegistrations = async (eventId, page = 1, limit = 20) => {
  const { data } = await $authHost.get(
    `api/events/${eventId}/registrations?page=${page}&limit=${limit}`
  );
  return data;
};

export const checkInTicket = async (ticketUuid) => {
  const { data } = await $authHost.post('api/events/check-in', { ticketUuid });
  return data;
};

export const fetchMyRegistrations = async () => {
  const { data } = await $authHost.get('api/users/me/registrations');
  return data;
};
