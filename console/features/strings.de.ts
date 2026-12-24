import type { en } from './strings.ts';

export const S: Partial<typeof en> = {
  // advanced/features/prompts/index.ts
  button: "Gespräch löschen und neu starten",
  title: "Aktuelles Gespräch löschen und neu starten?",
  body: "Speichert Änderungen dieser Seite, löscht dann Coos aktuellen Gesprächskontext und startet mit dem aktualisierten Systemprompt neu. Das Löschen lässt sich nicht rückgängig machen. Memory und Persona bleiben erhalten.",
  clearing: "Neues Gespräch wird gestartet…",
  cleared: "Neues Gespräch gestartet",
  // release.ts
  updateShort: (version: string) => `v${version} verfügbar`,
  updateDownloadingShort: (version: string) => `v${version} wird geladen`,
  updateReadyShort: (version: string) => `v${version} bereit`,
  updateFailedShort: (version: string) => `v${version} herunterladen`,
  repoHint: 'Das Jingdianze Companion-Projekt auf GitHub öffnen',
  update: (latest: string) => `Jingdianze Companion ${latest} ist da: Update herunterladen`,
  updateDownloading: (version: string) => `Jingdianze Companion ${version} wird im Hintergrund heruntergeladen`,
  updateReady: (version: string) => `Jingdianze Companion ${version} ist heruntergeladen und wird beim Beenden installiert`,
  updateFailed: (version: string) => `Jingdianze Companion ${version} wurde nicht heruntergeladen: manuell herunterladen`,
};
