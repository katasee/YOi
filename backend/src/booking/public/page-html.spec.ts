import { ASSET_VERSION } from '../../asset-version';
import { BookingPage } from '../page/booking-page';
import {
  PAGE_TEMPLATE,
  PageMeta,
  pageLanguage,
  pageMeta,
  renderPage,
} from './page-html';

const page: BookingPage = {
  isEnabled: true,
  slug: 'anya',
  displayName: 'Аня',
  specialty: 'Манікюр',
  timeZone: 'Europe/Warsaw',
};

const meta: PageMeta = {
  lang: 'uk',
  title: 'Аня',
  description: 'Онлайн-запис без реєстрації',
  url: 'https://getyoi.app/book/anya',
  image: 'https://getyoi.app/img/og-uk.png',
  assetsUrl: '/book/_/0123456789',
};

describe('pageLanguage', () => {
  it.each([
    ['uk-UA,uk;q=0.9,en;q=0.8', 'uk'],
    ['pl', 'pl'],
    ['PL-pl', 'pl'],
    ['ru-RU,uk;q=0.9', 'uk'],
    ['de-DE, pl;q=0.5', 'pl'],
    ['de-DE,fr', 'en'],
    ['', 'en'],
    [undefined, 'en'],
  ])('reads %p as %p', (header, language) => {
    expect(pageLanguage(header)).toBe(language);
  });
});

describe('pageMeta', () => {
  it('names the master and her specialty', () => {
    expect(pageMeta(page, 'uk')).toEqual({
      lang: 'uk',
      title: 'Аня · Манікюр',
      description: 'Онлайн-запис без реєстрації',
      url: 'https://getyoi.app/book/anya',
      image: 'https://getyoi.app/img/og-uk.png',
      assetsUrl: `/book/_/${ASSET_VERSION}`,
    });
  });

  it('names the master alone without a specialty', () => {
    const plain = { ...page, specialty: undefined };

    expect(pageMeta(plain, 'en').title).toBe('Аня');
  });

  it('describes the page in Polish with the English image', () => {
    expect(pageMeta(page, 'pl')).toMatchObject({
      description: 'Rezerwacja online bez rejestracji',
      image: 'https://getyoi.app/img/og-en.png',
    });
  });

  it('falls back to YOi for a page that does not exist', () => {
    expect(pageMeta(null, 'en')).toEqual({
      lang: 'en',
      title: 'YOi',
      description: 'Online booking, no sign-up',
      url: 'https://getyoi.app/',
      image: 'https://getyoi.app/img/og-en.png',
      assetsUrl: `/book/_/${ASSET_VERSION}`,
    });
  });
});

describe('renderPage', () => {
  it('escapes every value', () => {
    const title = `Аня <b>"x"</b> & 'y'`;

    expect(renderPage('<title>{{title}}</title>', { ...meta, title })).toBe(
      '<title>Аня &lt;b&gt;&quot;x&quot;&lt;/b&gt; &amp; &#39;y&#39;</title>',
    );
  });

  it('fills every placeholder of the template', () => {
    const html = renderPage(PAGE_TEMPLATE, meta);

    expect(html).not.toContain('{{');
    expect(html).toContain('<html lang="uk">');
    expect(html).toContain('<meta property="og:title" content="Аня">');
    expect(html).toContain('href="/book/_/0123456789/page.css"');
    expect(html).toContain('src="/book/_/0123456789/js/main.js"');
  });
});
