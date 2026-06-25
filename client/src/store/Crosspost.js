import { makeAutoObservable, runInAction } from 'mobx';
import {
  fetchVkStatus,
  fetchVkGroups,
  fetchTelegramChannels,
} from '../http/crosspostAPI';

export default class Crosspost {
  constructor() {
    this._vkConnected = false;
    this._vkGroups = [];
    this._telegramChannels = [];
    this._loaded = false;
    this._loading = false;
    this._error = null;
    makeAutoObservable(this);
  }

  get vkConnected() { return this._vkConnected; }
  get vkGroups() { return this._vkGroups; }
  get telegramChannels() { return this._telegramChannels; }
  get loaded() { return this._loaded; }
  get loading() { return this._loading; }
  get error() { return this._error; }

  async ensureLoaded(force = false) {
    if (this._loaded && !force) return;
    if (this._loading) return;
    runInAction(() => { this._loading = true; this._error = null; });
    try {
      const status = await fetchVkStatus();
      let groups = [];
      if (status.connected) {
        try {
          groups = await fetchVkGroups();
        } catch (e) {
          groups = [];
          if (e.response?.status === 401) {
            runInAction(() => { this._error = 'Токен ВКонтакте истёк, переподключите аккаунт'; });
          }
        }
      }

      let channels = [];
      try {
        channels = await fetchTelegramChannels();
      } catch (e) {
        channels = [];
      }

      runInAction(() => {
        this._vkConnected = Boolean(status.connected);
        this._vkGroups = groups;
        this._telegramChannels = channels;
        this._loaded = true;
      });
    } catch (e) {
      runInAction(() => { this._error = 'Не удалось загрузить данные кросс-постинга'; });
    } finally {
      runInAction(() => { this._loading = false; });
    }
  }

  invalidate() {
    this._loaded = false;
    this._vkConnected = false;
    this._vkGroups = [];
    this._telegramChannels = [];
    this._error = null;
  }
}
