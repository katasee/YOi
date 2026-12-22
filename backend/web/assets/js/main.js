import { loadOffer, sendBooking } from './api.js';
import { adjacentMonth, windowMonths } from './calendar.js';
import { detailsStep, detailsTitle } from './details.js';
import { el } from './dom.js';
import { doneCard } from './done.js';
import { downloadFile } from './download.js';
import {
  bookingBody,
  defaultCountry,
  emptyForm,
  readPhoneInput,
} from './form.js';
import { calendarFile } from './ics.js';
import { transition } from './motion.js';
import { savedLanguage, saveLanguage } from './saved-language.js';
import {
  IDLE,
  needsFreshOffer,
  NO_PICKS,
  settled,
  withoutFormProblem,
} from './session.js';
import { pickLanguage, STRINGS } from './strings.js';
import {
  footer,
  header,
  languageMenu,
  serviceStep,
  statusCard,
  summaryCard,
  timeStep,
  topBar,
} from './view.js';

/**
 * @typedef {import('./view.js').Offer} Offer
 * @typedef {import('./session.js').Session} Session
 */

const STEP_MARGIN = 16;

/** @type {import('./view.js').Locale} */
let locale = localeFor(
  pickLanguage([
    savedLanguage(),
    ...(navigator.languages ?? [navigator.language]),
  ]),
);
const slug = pageSlug(location.pathname);
const root = /** @type {HTMLElement} */ (document.getElementById('app'));

/** @type {Session['load']} */
let load = { phase: 'loading' };
let picks = NO_PICKS;
let form = emptyForm(locale.lang);
let sending = IDLE;
/** @type {Session['booked']} */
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
    moveTo('.time-step');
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
    moveTo('.details-step');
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
  sending = withoutFormProblem(sending);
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

/** @param {import('./view.js').Language} lang */
function setLanguage(lang) {
  saveLanguage(lang);
  locale = localeFor(lang);
  if (form.phone === '') {
    form = { ...form, country: defaultCountry(lang) };
  }
  render();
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
  load = await loadOffer(slug);
  render();
}

async function book() {
  const { windowId, serviceId } = picks;
  if (sending.isSending || windowId === null || serviceId === null) {
    return;
  }
  sending = { ...sending, isSending: true, problem: null };
  render();
  const body = bookingBody(form, windowId, serviceId);
  const outcome = await sendBooking(slug, body);
  const fresh = needsFreshOffer(outcome) ? await loadOffer(slug) : null;
  ({ load, picks, sending, booked } = settled(
    { load, picks, sending, booked },
    outcome,
    fresh,
  ));
  render();
  showOutcome();
}

function showOutcome() {
  const problem = root.querySelector('.problem');
  if (problem === null) {
    scrollTo(0, 0);
    return;
  }
  problem.scrollIntoView({ block: 'center', behavior: 'smooth' });
}

/**
 * @param {import('./outcome.js').Booked} booking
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
  downloadFile('yoi-booking.ics', 'text/calendar;charset=utf-8', file);
}

function bookAgain() {
  booked = null;
  picks = NO_PICKS;
  form = { ...form, consent: false };
  void fetchOffer();
}

function render() {
  const focusedId = document.activeElement?.id ?? '';
  draw();
  if (focusedId !== '') {
    document.getElementById(focusedId)?.focus({ preventScroll: true });
  }
}

/** @param {string} selector */
function moveTo(selector) {
  transition(() => {
    render();
    const top = root.querySelector(selector)?.getBoundingClientRect().top;
    scrollBy(0, (top ?? STEP_MARGIN) - STEP_MARGIN);
  });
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
  page.append(
    booked === null ? topBar(languageMenu(locale, setLanguage)) : topBar(),
    ...content(),
  );
  if (load.phase !== 'loading') {
    page.append(footer());
  }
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
    const card = statusCard(strings.closed, strings.closedHint);
    if (sending.problem === 'maybeBooked') {
      card.append(el('p', 'problem', strings.maybeBooked));
    }
    return [top, card];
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
