// @vitest-environment jsdom
import { describe, expect, it } from 'vitest';
import { sidebarBrand } from '../console/rail/brand.ts';

describe('rail wordmark', () => {
  it('names the fork instead of showing the upstream Coopanion mark', () => {
    const brand = sidebarBrand(document, new AbortController().signal);
    expect(brand.getAttribute('aria-label')).toBe('Jingdianze Companion');
    expect(brand.textContent).toBe('Jingdianze');
    expect(brand.querySelector('svg')).toBeNull();
  });
});
