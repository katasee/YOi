import { icon } from './icons.js';

/**
 * @param {string} tag
 * @param {string} [className]
 * @param {string} [text]
 * @returns {HTMLElement}
 */
export function el(tag, className, text) {
  const element = document.createElement(tag);

  if (className) {
    element.className = className;
  }
  if (text !== undefined) {
    element.textContent = text;
  }
  return element;
}

/**
 * @param {string} className
 * @param {() => void} onClick
 * @returns {HTMLButtonElement}
 */
export function button(className, onClick) {
  const element = /** @type {HTMLButtonElement} */ (el('button', className));
  element.type = 'button';
  element.addEventListener('click', onClick);

  return element;
}

/**
 * @param {number} number
 * @param {boolean} isDone
 * @param {string} title
 * @param {HTMLElement} [trailing]
 * @returns {HTMLElement}
 */
export function stepTitle(number, isDone, title, trailing) {
  const root = el('div', 'step');
  const badge = el('span', isDone ? 'num ok' : 'num');
  badge.append(isDone ? icon('check') : String(number));
  root.append(badge, el('h2', 'h2', title));
  if (trailing) {
    root.append(trailing);
  }
  return root;
}

/**
 * @param {string} className
 * @param {string} href
 * @param {string} [text]
 * @returns {HTMLAnchorElement}
 */
export function externalLink(className, href, text) {
  const link = /** @type {HTMLAnchorElement} */ (el('a', className, text));
  link.href = href;
  link.target = '_blank';
  link.rel = 'noopener';

  return link;
}

/**
 * @param {string} key
 * @param {string} value
 * @returns {HTMLElement}
 */
export function summaryLine(key, value) {
  const root = el('div', 'sum');
  root.append(el('span', 'k', key), el('span', 'v', value));

  return root;
}
