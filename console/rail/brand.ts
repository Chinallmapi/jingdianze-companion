/** Text wordmark for the settings window's left rail. */
export function sidebarBrand(doc: Document, _signal: AbortSignal): HTMLDivElement {
  const lockup = doc.createElement('div');
  lockup.className = 'companion-lockup';
  lockup.setAttribute('role', 'img');
  lockup.setAttribute('aria-label', 'Jingdianze Companion');
  const lettering = doc.createElement('span');
  lettering.className = 'companion-brand-text';
  lettering.textContent = 'Jingdianze';
  lockup.append(lettering);
  return lockup;
}
