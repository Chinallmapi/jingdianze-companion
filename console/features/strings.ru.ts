import type { en } from './strings.ts';

export const S: Partial<typeof en> = {
  // advanced/features/prompts/index.ts
  button: "Очистить разговор и начать заново",
  title: "Очистить текущий разговор и начать заново?",
  body: "Сохраняет правки на этой странице, очищает контекст текущего разговора 经典泽 и начинает заново с обновлённым системным промптом. Очистку нельзя отменить. Memory и личность сохраняются.",
  clearing: "Начинается новый разговор…",
  cleared: "Новый разговор начат",
  // release.ts
  updateShort: (version: string) => `Доступна v${version}`,
  updateDownloadingShort: (version: string) => `Загрузка v${version}`,
  updateReadyShort: (version: string) => `v${version} готова`,
  updateFailedShort: (version: string) => `Скачать v${version}`,
  repoHint: 'Открыть проект Jingdianze Companion на GitHub',
  update: (latest: string) => `Вышел Jingdianze Companion ${latest}: скачайте обновление`,
  updateDownloading: (version: string) => `Jingdianze Companion ${version} загружается в фоне`,
  updateReady: (version: string) => `Jingdianze Companion ${version} загружен и установится при выходе`,
  updateFailed: (version: string) => `Jingdianze Companion ${version} не загрузился: скачать вручную`,
};
