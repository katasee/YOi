import { adjacentMonth, windowMonths } from './calendar.js';
import { pickLanguage, STRINGS } from './strings.js';
import {
  header,
  languageMenu,
  serviceStep,
  statusCard,
  summaryCard,
  timeStep,
} from './view.js';

/**
 * @typedef {import('./view.js').Offer} Offer
 * @typedef {import('./view.js').Picks} Picks
 * @typedef {{ phase: 'loading' | 'notFound' | 'failed' } | { phase: 'ready', offer: Offer }} Load
 */

const LANGUAGE_KEY = 'yoi.book.language';

/** @type {import('./view.js').Locale} */
let locale = localeFor(
  pickLanguage([
    savedLanguage(),
    ...(navigator.languages ?? [navigator.language]),
  ]),
);
const slug = pageSlug(location.pathname);
const root = /** @type {HTMLElement} */ (document.getElementById('app'));

/** @type {Load} */
let load = { phase: 'loading' };
/** @type {Picks} */
let picks = {
  serviceId: null,
  isPickingService: false,
  month: null,
  date: null,
  windowId: null,
};

const actions = {
  /** @param {string} serviceId */
  pickService(serviceId) {
    picks = {
      ...picks,
      serviceId,
      isPickingService: false,
      month: picks.month ?? firstMonth(),
    };
    render();
  },
  changeService() {
    picks = { ...picks, isPickingService: true };
    render();
  },
  /** @param {string} date */
  pickDay(date) {
    picks = { ...picks, date, windowId: null };
    render();
  },
  /** @param {string} windowId */
  pickWindow(windowId) {
    picks = { ...picks, windowId };
    render();
  },
  /** @param {string} month */
  showMonth(month) {
    picks = { ...picks, month };
    render();
  },
};

/**
 * @param {import('./view.js').Language} lang
 * @returns {import('./view.js').Locale}
 */
function localeFor(lang) {
  document.documentElement.lang = lang;
  return { lang, strings: STRINGS[lang] };
}

/**
 * @param {string} path
 * @returns {string}
 */
function pageSlug(path) {
  const segment = path.split('/')[2] ?? '';
  try {
    return decodeURIComponent(segment);
  } catch {
    return segment;
  }
}

/** @returns {string} */
function savedLanguage() {
  try {
    return localStorage.getItem(LANGUAGE_KEY) ?? '';
  } catch {
    return '';
  }
}

/** @param {import('./view.js').Language} lang */
function setLanguage(lang) {
  saveLanguage(lang);
  locale = localeFor(lang);
  render();
}

/** @param {string} lang */
function saveLanguage(lang) {
  try {
    localStorage.setItem(LANGUAGE_KEY, lang);
  } catch {
    return;
  }
}

/** @returns {string[]} */
function months() {
  return load.phase === 'ready' && load.offer.status === 'open'
    ? windowMonths(load.offer.windows)
    : [];
}

/** @returns {string | null} */
function firstMonth() {
  return months()[0] ?? null;
}

async function fetchOffer() {
  load = { phase: 'loading' };
  render();
  try {
    const response = await fetch(`/book/${encodeURIComponent(slug)}/data`);
    if (response.status === 404) {
      load = { phase: 'notFound' };
    } else if (!response.ok) {
      load = { phase: 'failed' };
    } else {
      load = { phase: 'ready', offer: /** @type {Offer} */ (await response.json()) };
    }
  } catch {
    load = { phase: 'failed' };
  }
  render();
}

function render() {
  const reducesMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;

  if (document.startViewTransition === undefined || reducesMotion) {
    draw();
    return;
  }
  document.startViewTransition(draw);
}

function draw() {
  const page = document.createElement('div');
  page.className = 'page';
  page.append(languageMenu(locale, setLanguage), ...content());
  root.replaceChildren(page);
}

/** @returns {HTMLElement[]} */
function content() {
  const { strings } = locale;
  switch (load.phase) {
    case 'loading':
      return [];
    case 'notFound':
      return [statusCard(strings.notFound, strings.notFoundHint)];
    case 'failed':
      return [
        statusCard(strings.loadFailed, strings.loadFailedHint, {
          isFailure: true,
          retry: { label: strings.retry, action: () => void fetchOffer() },
        }),
      ];
    case 'ready':
      return offerContent(load.offer);
  }
}

/**
 * @param {Offer} offer
 * @returns {HTMLElement[]}
 */
function offerContent(offer) {
  const { strings } = locale;
  const top = header(offer.master, strings);
  if (offer.status === 'closed') {
    return [top, statusCard(strings.closed, strings.closedHint)];
  }
  const month = picks.month;
  const neighbours = {
    previous: month === null ? null : adjacentMonth(months(), month, -1),
    next: month === null ? null : adjacentMonth(months(), month, 1),
  };
  const steps = document.createElement('div');
  steps.className = 'steps';
  steps.append(
    serviceStep(offer.services, offer.currency, picks, locale, actions),
    timeStep(offer, picks, neighbours, locale, actions),
  );
  const layout = document.createElement('div');
  layout.className = 'layout';
  layout.append(steps, summaryCard(offer, picks, locale));
  return [top, layout];
}

void fetchOffer();
