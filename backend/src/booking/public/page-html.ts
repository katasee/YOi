import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { ASSET_VERSION } from '../../asset-version';
import { WEB_ROOT } from '../../web-root';
import { BookingPage } from '../page/booking-page';

export type PageLanguage = 'uk' | 'pl' | 'en';

export interface PageMeta {
  lang: PageLanguage;
  title: string;
  description: string;
  url: string;
  image: string;
  assetsUrl: string;
}

export const PAGE_TEMPLATE = readFileSync(join(WEB_ROOT, 'page.html'), 'utf8');

const SITE = 'https://getyoi.app';

const DESCRIPTIONS: Record<PageLanguage, string> = {
  uk: 'Онлайн-запис без реєстрації',
  pl: 'Rezerwacja online bez rejestracji',
  en: 'Online booking, no sign-up',
};

const ESCAPES: Record<string, string> = {
  '&': '&amp;',
  '<': '&lt;',
  '>': '&gt;',
  '"': '&quot;',
  "'": '&#39;',
};

export function pageLanguage(acceptLanguage: string | undefined): PageLanguage {
  const supported = (acceptLanguage ?? '')
    .split(',')
    .map((tag) => tag.split(/[;-]/)[0].trim().toLowerCase())
    .find((primary) => primary === 'uk' || primary === 'pl');

  return supported ?? 'en';
}

export function pageMeta(
  page: BookingPage | null,
  lang: PageLanguage,
): PageMeta {
  return {
    lang,
    title: page === null ? 'YOi' : title(page),
    description: DESCRIPTIONS[lang],
    url: page === null ? `${SITE}/` : `${SITE}/book/${page.slug}`,
    image: `${SITE}/img/og-${lang === 'uk' ? 'uk' : 'en'}.png`,
    assetsUrl: `/book/_/${ASSET_VERSION}`,
  };
}

export function renderPage(template: string, meta: PageMeta): string {
  return template.replace(/\{\{(\w+)\}\}/g, (placeholder, key: string) =>
    key in meta ? escapeHtml(meta[key as keyof PageMeta]) : placeholder,
  );
}

function title({ displayName, specialty }: BookingPage): string {
  return specialty === undefined
    ? displayName
    : `${displayName} · ${specialty}`;
}

function escapeHtml(value: string): string {
  return value.replace(/[&<>"']/g, (character) => ESCAPES[character]);
}
