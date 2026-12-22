/** @type {KeyframeAnimationOptions} */
const RESIZE = { duration: 360, easing: 'cubic-bezier(0.4, 0, 0.1, 1)' };

/** @type {KeyframeAnimationOptions} */
const FADE_OUT = { duration: 160, fill: 'forwards' };

/** @type {KeyframeAnimationOptions} */
const FADE_IN = { duration: 220, delay: 120, fill: 'backwards' };

/**
 * @param {HTMLElement} root
 * @param {() => void} draw
 */
export function animateSteps(root, draw) {
  const before = steps(root).map((card) => ({ card, state: snapshot(card) }));
  draw();
  if (matchMedia('(prefers-reduced-motion: reduce)').matches) {
    return;
  }
  steps(root).forEach((card, index) => {
    const previous = before[index];
    if (previous !== undefined) {
      resize(card, previous.card, previous.state);
    }
  });
}

/**
 * @param {HTMLElement} root
 * @returns {HTMLElement[]}
 */
function steps(root) {
  return [...root.querySelectorAll('.steps > .card')].map(
    (card) => /** @type {HTMLElement} */ (card),
  );
}

/**
 * @param {HTMLElement} card
 * @returns {{ height: number, bodyTop: number }}
 */
function snapshot(card) {
  const { top, height } = card.getBoundingClientRect();
  const first = body(card)[0];

  return {
    height,
    bodyTop: first === undefined ? 0 : first.getBoundingClientRect().top - top,
  };
}

/**
 * @param {HTMLElement} card
 * @returns {Element[]}
 */
function body(card) {
  return [...card.children].filter(
    (child) => !child.matches('.step, .leaving'),
  );
}

/**
 * @param {HTMLElement} card
 * @param {HTMLElement} previous
 * @param {{ height: number, bodyTop: number }} state
 */
function resize(card, previous, { height, bodyTop }) {
  const target = card.getBoundingClientRect().height;
  if (Math.abs(target - height) < 1) {
    return;
  }
  const arriving = body(card);
  const leaving = document.createElement('div');
  leaving.className = 'leaving';
  leaving.inert = true;
  leaving.style.top = `${bodyTop}px`;
  leaving.append(...body(previous));
  card.append(leaving);

  leaving
    .animate({ opacity: [1, 0] }, FADE_OUT)
    .finished.then(() => leaving.remove(), () => leaving.remove());
  for (const child of arriving) {
    child.animate({ opacity: [0, 1] }, FADE_IN);
  }
  card.animate(
    { height: [`${height}px`, `${target}px`], overflow: ['clip', 'clip'] },
    RESIZE,
  );
}
