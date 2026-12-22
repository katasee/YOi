import { button, el, externalLink, stepTitle } from './dom.js';
import {
  caretPosition,
  COUNTRIES,
  missingDetail,
  readPhoneInput,
} from './form.js';
import { icon } from './icons.js';
import { NETWORK_NAMES } from './links.js';

/**
 * @typedef {import('./form.js').Form} Form
 * @typedef {import('./form.js').ContactWay} ContactWay
 * @typedef {import('./form.js').Country} Country
 * @typedef {import('./form.js').Messenger} Messenger
 * @typedef {import('./view.js').Locale} Locale
 * @typedef {import('./view.js').Picks} Picks
 * @typedef {import('./view.js').Problem} Problem
 * @typedef {import('./view.js').Strings} Strings
 * @typedef {{ type: (field: 'name' | 'handle' | 'website', value: string) => void, typePhone: (country: Country, phone: string) => void, setConsent: (consent: boolean) => void, setNetwork: (network: ContactWay) => void, setCountry: (country: Country) => void, toggleMessenger: (messenger: Messenger) => void }} FormActions
 */

const PRIVACY_POLICY = 'https://getyoi.app/privacy/';

/** @type {ContactWay[]} */
const CONTACT_WAYS = ['instagram', 'telegram', 'phone'];

/** @type {Messenger[]} */
const MESSENGERS = ['whatsapp', 'viber', 'telegram'];

/**
 * @param {Form} form
 * @param {Picks} picks
 * @param {Problem | null} problem
 * @param {Locale} locale
 * @param {FormActions} actions
 * @returns {HTMLElement}
 */
export function detailsStep(form, picks, problem, locale, actions) {
  const { strings } = locale;
  const root = el('section', 'card details-step');
  root.append(detailsTitle(form, strings));

  if (picks.windowId === null) {
    root.append(el('p', 'hint', strings.pickTimeFirst));
    return root;
  }
  root.append(
    requiredNote(strings),
    nameField(form, strings, actions),
    ...problemLine(problem === 'name', strings.invalidName),
    contactWay(form, strings, actions),
    ...(form.network === 'phone'
      ? [phoneField(form, strings, actions), messengers(form, strings, actions)]
      : [handleField(form, form.network, strings, actions)]),
    ...problemLine(problem === 'contact', strings.invalidContact),
    consent(form, strings, actions),
    ...problemLine(problem === 'consent', strings.missingConsent),
    trap(form, actions),
  );
  return root;
}

/**
 * @param {Form} form
 * @param {Strings} strings
 * @returns {HTMLElement}
 */
export function detailsTitle(form, strings) {
  return stepTitle(3, missingDetail(form) === null, strings.details);
}

/**
 * @param {boolean} isShown
 * @param {string} text
 * @returns {HTMLElement[]}
 */
function problemLine(isShown, text) {
  return isShown ? [el('p', 'problem', text)] : [];
}

/**
 * @param {Strings} strings
 * @returns {HTMLElement}
 */
function requiredNote(strings) {
  const root = el('p', 'required-note');
  root.append(
    `${strings.requiredBefore} `,
    el('span', 'req', '*'),
    ` ${strings.requiredFields}`,
  );

  return root;
}

/**
 * @param {Form} form
 * @param {Strings} strings
 * @param {FormActions} actions
 * @returns {HTMLElement}
 */
function nameField(form, strings, actions) {
  const input = textInput('guest-name', form.name, (value) =>
    actions.type('name', value),
  );
  input.className = 'field raised';
  input.placeholder = strings.namePlaceholder;
  input.autocomplete = 'name';

  return labelled(strings.name, input.id, input);
}

/**
 * @param {Form} form
 * @param {Strings} strings
 * @param {FormActions} actions
 * @returns {HTMLElement}
 */
function contactWay(form, strings, actions) {
  const track = el('div', 'track raised');
  for (const way of CONTACT_WAYS) {
    const isPicked = way === form.network;
    const segment = button(isPicked ? 'seg on' : 'seg', () =>
      actions.setNetwork(way),
    );
    segment.id = `contact-${way}`;
    segment.setAttribute('aria-pressed', String(isPicked));
    segment.append(
      icon(way),
      way === 'phone' ? strings.phone : NETWORK_NAMES[way],
    );
    track.append(segment);
  }
  return labelled(strings.contactWay, null, track);
}

/**
 * @param {Form} form
 * @param {'instagram' | 'telegram'} network
 * @param {Strings} strings
 * @param {FormActions} actions
 * @returns {HTMLElement}
 */
function handleField(form, network, strings, actions) {
  const input = textInput('guest-handle', form.handle, (value) =>
    actions.type('handle', value),
  );
  input.placeholder = 'username';
  input.autocapitalize = 'off';
  input.autocomplete = 'off';
  input.spellcheck = false;
  input.setAttribute('autocorrect', 'off');
  const box = el('div', 'field raised prefix');
  box.append(el('span', undefined, '@'), input);

  return labelled(
    network === 'instagram' ? strings.handleInstagram : strings.handleTelegram,
    input.id,
    box,
  );
}

/**
 * @param {Form} form
 * @param {Strings} strings
 * @param {FormActions} actions
 * @returns {HTMLElement}
 */
function phoneField(form, strings, actions) {
  const menu = countryMenu(form, strings, actions);
  const input = textInput('guest-phone', form.phone, (text) => {
    const picked = /** @type {Country} */ (menu.value);
    const { country, phone } = readPhoneInput(text, picked);
    menu.value = country;
    input.placeholder = COUNTRIES[country].placeholder;
    replaceText(input, phone);
    actions.typePhone(country, phone);
  });
  input.className = 'field raised';
  input.type = 'tel';
  input.placeholder = COUNTRIES[form.country].placeholder;
  input.autocomplete = 'tel-national';
  const line = el('div', 'phone-line');
  const country = el('div', 'country');
  country.append(menu, icon('chevron'));
  line.append(country, input);

  return labelled(strings.phone, input.id, line);
}

/**
 * @param {HTMLInputElement} input
 * @param {string} text
 */
function replaceText(input, text) {
  if (text === input.value) {
    return;
  }
  const caret = input.selectionStart ?? input.value.length;
  const digitsAfter = input.value.slice(caret).replace(/\D/g, '').length;
  const position = caretPosition(text, digitsAfter);
  input.value = text;
  input.setSelectionRange(position, position);
}

/**
 * @param {Form} form
 * @param {Strings} strings
 * @param {FormActions} actions
 * @returns {HTMLSelectElement}
 */
function countryMenu(form, strings, actions) {
  const select = /** @type {HTMLSelectElement} */ (
    el('select', 'field raised')
  );
  select.id = 'guest-country';
  select.setAttribute('aria-label', strings.countryCode);
  for (const country of Object.keys(COUNTRIES)) {
    const option = /** @type {HTMLOptionElement} */ (
      el('option', undefined, country)
    );
    option.selected = country === form.country;
    select.append(option);
  }
  select.addEventListener('change', () =>
    actions.setCountry(/** @type {Country} */ (select.value)),
  );

  return select;
}

/**
 * @param {Form} form
 * @param {Strings} strings
 * @param {FormActions} actions
 * @returns {HTMLElement}
 */
function messengers(form, strings, actions) {
  const chips = el('div', 'chips');
  for (const messenger of MESSENGERS) {
    const isPicked = form.messengers.includes(messenger);
    const chip = button(`chip messenger ${isPicked ? 'sel' : 'raised'}`, () =>
      actions.toggleMessenger(messenger),
    );
    chip.id = `messenger-${messenger}`;
    chip.setAttribute('aria-pressed', String(isPicked));
    chip.append(icon(messenger), NETWORK_NAMES[messenger]);
    chips.append(chip);
  }
  return labelled(strings.whereToWrite, null, chips);
}

/**
 * @param {Form} form
 * @param {Strings} strings
 * @param {FormActions} actions
 * @returns {HTMLElement}
 */
function consent(form, strings, actions) {
  const root = el('label', 'consent');
  const input = /** @type {HTMLInputElement} */ (el('input'));
  input.type = 'checkbox';
  input.checked = form.consent;
  input.addEventListener('change', () => actions.setConsent(input.checked));

  const link = externalLink('', PRIVACY_POLICY, strings.privacyPolicy);
  const text = el('span', undefined, `${strings.consent} `);
  text.append(link, ' ', el('span', 'req', '*'));
  root.append(input, text);

  return root;
}

/**
 * @param {Form} form
 * @param {FormActions} actions
 * @returns {HTMLElement}
 */
function trap(form, actions) {
  const root = el('div', 'trap');
  const input = textInput('guest-extra', form.website, (value) =>
    actions.type('website', value),
  );
  input.name = 'extra';
  input.setAttribute('data-1p-ignore', '');
  input.setAttribute('data-lpignore', 'true');
  input.setAttribute('data-bwignore', '');
  input.tabIndex = -1;
  input.autocomplete = 'off';
  root.setAttribute('aria-hidden', 'true');
  root.append(input);

  return root;
}

/**
 * @param {string} id
 * @param {string} value
 * @param {(value: string) => void} onInput
 * @returns {HTMLInputElement}
 */
function textInput(id, value, onInput) {
  const input = /** @type {HTMLInputElement} */ (el('input'));
  input.id = id;
  input.type = 'text';
  input.value = value;
  input.addEventListener('input', () => onInput(input.value));

  return input;
}

/**
 * @param {string} title
 * @param {string | null} inputId
 * @param {HTMLElement} control
 * @returns {HTMLElement}
 */
function labelled(title, inputId, control) {
  const root = el('div', 'form-field');
  const label = el(inputId === null ? 'p' : 'label', 'lbl', `${title} `);
  if (inputId !== null) {
    label.setAttribute('for', inputId);
  }
  label.append(el('span', 'req', '*'));
  root.append(label, control);

  return root;
}
