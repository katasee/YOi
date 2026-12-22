import { adjacentMonth, windowMonths } from './calendar.js';
import { detailsStep, detailsTitle } from './details.js';
import { defaultCountry, emptyForm, readPhoneInput } from './form.js';
import { animateSteps } from './motion.js';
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
  isPickingTime: false,
};

let form = emptyForm(locale.lang);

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
    picks = { ...picks, windowId, isPickingTime: false };
    render();
  },
  changeTime() {
    picks = { ...picks, isPickingTime: true };
    render();
  },
  /** @param {string} month */
  showMonth(month) {
    picks = { ...picks, month };
    render();
  },
};

/** @type {import('./details.js').FormActions} */
const formActions = {
  type(field, value) {
    form = { ...form, [field]: value };
    redrawProgress();
  },
  typePhone(country, phone) {
    form = { ...form, country, phone };
    redrawProgress();
  },
  setConsent(consent) {
    form = { ...form, consent };
    redrawProgress();
  },
  setNetwork(network) {
    form = { ...form, network };
    render();
  },
  setCountry(country) {
    const { phone } = readPhoneInput(form.phone, country);
    form = { ...form, country, phone };
    render();
  },
  toggleMessenger(messenger) {
    const messengers = form.messengers.includes(messenger)
      ? form.messengers.filter((picked) => picked !== messenger)
      : [...form.messengers, messenger];
    form = { ...form, messengers };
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
  if (form.phone === '') {
    form = { ...form, country: defaultCountry(lang) };
  }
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
  animateSteps(root, draw);
}

function redrawProgress() {
  if (load.phase !== 'ready' || load.offer.status !== 'open') {
    return;
  }
  root
    .querySelector('.details-step .step')
    ?.replaceWith(detailsTitle(form, locale.strings));
  root
    .querySelector('.summary')
    ?.replaceWith(summaryCard(load.offer, picks, form, locale));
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
    detailsStep(form, picks, locale, formActions),
  );
  const layout = document.createElement('div');
  layout.className = 'layout';
  layout.append(steps, summaryCard(offer, picks, form, locale));
  return [top, layout];
}

void fetchOffer();
