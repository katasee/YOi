import { adjacentMonth, windowMonths } from './calendar.js';
import { detailsStep, detailsTitle } from './details.js';
import { doneCard } from './done.js';
import {
  bookingBody,
  defaultCountry,
  emptyForm,
  readPhoneInput,
} from './form.js';
import { calendarFile } from './ics.js';
import { animateSteps } from './motion.js';
import { bookingOutcome } from './outcome.js';
import { pickLanguage, STRINGS } from './strings.js';
import { refreshedPicks } from './summary.js';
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
 * @typedef {import('./view.js').Sending} Sending
 * @typedef {import('./outcome.js').Booked} Booked
 * @typedef {import('./outcome.js').Outcome} Outcome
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
const NO_PICKS = {
  serviceId: null,
  isPickingService: false,
  month: null,
  date: null,
  windowId: null,
  isPickingTime: false,
};

let picks = NO_PICKS;
let form = emptyForm(locale.lang);
/** @type {Sending} */
let sending = { isSending: false, problem: null };
/** @type {Booked | null} */
let booked = null;

const actions = {
  /** @param {string} serviceId */
  pickService(serviceId) {
    clearProblem();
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
    clearProblem();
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
    editForm({ [field]: value });
    redrawProgress();
  },
  typePhone(country, phone) {
    editForm({ country, phone });
    redrawProgress();
  },
  setConsent(consent) {
    editForm({ consent });
    redrawProgress();
  },
  setNetwork(network) {
    editForm({ network });
    render();
  },
  setCountry(country) {
    editForm({ country, phone: readPhoneInput(form.phone, country).phone });
    render();
  },
  toggleMessenger(messenger) {
    const messengers = form.messengers.includes(messenger)
      ? form.messengers.filter((picked) => picked !== messenger)
      : [...form.messengers, messenger];
    editForm({ messengers });
    render();
  },
};

/** @param {Partial<import('./form.js').Form>} changes */
function editForm(changes) {
  form = { ...form, ...changes };
  clearProblem();
}

function clearProblem() {
  sending = { ...sending, problem: null };
}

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
  load = await loadOffer();
  render();
}

/** @returns {Promise<Load>} */
async function loadOffer() {
  try {
    const response = await fetch(`/book/${encodeURIComponent(slug)}/data`);
    if (response.status === 404) {
      return { phase: 'notFound' };
    }
    return response.ok
      ? { phase: 'ready', offer: /** @type {Offer} */ (await response.json()) }
      : { phase: 'failed' };
  } catch {
    return { phase: 'failed' };
  }
}

async function book() {
  if (sending.isSending) {
    return;
  }
  sending = { isSending: true, problem: null };
  render();
  const outcome = await sendBooking();
  await settle(outcome);
  sending = { ...sending, isSending: false };
  render();
  showOutcome(outcome);
}

/** @returns {Promise<Outcome>} */
async function sendBooking() {
  const { windowId, serviceId } = picks;
  if (windowId === null || serviceId === null) {
    return { kind: 'failed' };
  }
  try {
    const response = await fetch(
      `/book/${encodeURIComponent(slug)}/bookings`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(bookingBody(form, windowId, serviceId)),
      },
    );
    const body = await response.json().catch(() => null);
    return bookingOutcome(response.status, body);
  } catch {
    return { kind: 'failed' };
  }
}

/** @param {Outcome} outcome */
async function settle(outcome) {
  switch (outcome.kind) {
    case 'booked':
      booked = outcome.booked;
      return;
    case 'invalid':
      sending = { ...sending, problem: outcome.field };
      return;
    case 'notFound':
      load = { phase: 'notFound' };
      return;
    case 'closed':
      if (load.phase === 'ready') {
        load = {
          phase: 'ready',
          offer: { status: 'closed', master: load.offer.master },
        };
      }
      return;
    case 'taken':
      picks = { ...picks, windowId: null };
      break;
    case 'serviceGone':
      picks = { ...picks, serviceId: null };
      break;
  }
  sending = { ...sending, problem: outcome.kind };
  if (outcome.kind === 'taken' || outcome.kind === 'serviceGone') {
    await refreshOffer();
  }
}

async function refreshOffer() {
  const fresh = await loadOffer();
  if (fresh.phase === 'failed') {
    return;
  }
  load = fresh;
  if (fresh.phase === 'ready' && fresh.offer.status === 'open') {
    picks = refreshedPicks(picks, fresh.offer);
  }
}

/** @param {Outcome} outcome */
function showOutcome(outcome) {
  switch (outcome.kind) {
    case 'booked':
    case 'closed':
    case 'notFound':
      scrollTo(0, 0);
      return;
    case 'taken':
    case 'serviceGone':
    case 'invalid':
      root
        .querySelector('.problem')
        ?.scrollIntoView({ block: 'center', behavior: 'smooth' });
  }
}

/**
 * @param {Booked} booking
 * @param {import('./view.js').Master} master
 */
function downloadCalendar(booking, master) {
  const file = calendarFile({
    uid: `${booking.startsAt}-${slug}@getyoi.app`,
    startsAt: booking.startsAt,
    title: `${booking.serviceName} · ${master.displayName}`,
    location: master.address,
    now: new Date(),
  });
  const url = URL.createObjectURL(
    new Blob([file], { type: 'text/calendar;charset=utf-8' }),
  );
  const link = document.createElement('a');
  link.href = url;
  link.download = 'yoi-booking.ics';
  link.click();
  setTimeout(() => URL.revokeObjectURL(url), 10_000);
}

function bookAgain() {
  booked = null;
  picks = NO_PICKS;
  void fetchOffer();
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
  root.querySelector('.details-step .problem')?.remove();
  root.querySelector('.summary')?.replaceWith(summary(load.offer));
}

function draw() {
  const page = document.createElement('div');
  page.className = 'page';
  if (booked === null) {
    page.append(languageMenu(locale, setLanguage));
  }
  page.append(...content());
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
  if (booked !== null) {
    const booking = booked;
    return [
      doneCard(booking, offer.master, offer.currency, locale, {
        addToCalendar: () => downloadCalendar(booking, offer.master),
        bookAgain,
      }),
    ];
  }
  const month = picks.month;
  const neighbours = {
    previous: month === null ? null : adjacentMonth(months(), month, -1),
    next: month === null ? null : adjacentMonth(months(), month, 1),
  };
  const steps = document.createElement('div');
  steps.className = 'steps';
  steps.inert = sending.isSending;
  steps.append(
    serviceStep(
      offer.services,
      offer.currency,
      picks,
      sending.problem,
      locale,
      actions,
    ),
    timeStep(offer, picks, neighbours, sending.problem, locale, actions),
    detailsStep(form, picks, sending.problem, locale, formActions),
  );
  const layout = document.createElement('div');
  layout.className = 'layout';
  layout.append(steps, summary(offer));
  return [top, layout];
}

/**
 * @param {Extract<Offer, { status: 'open' }>} offer
 * @returns {HTMLElement}
 */
function summary(offer) {
  return summaryCard(offer, picks, form, sending, locale, () => void book());
}

void fetchOffer();
