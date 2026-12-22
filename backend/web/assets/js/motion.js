/** @param {() => void} update */
export function transition(update) {
  if (
    document.startViewTransition === undefined ||
    matchMedia('(prefers-reduced-motion: reduce)').matches
  ) {
    update();
    return;
  }
  document.startViewTransition(update).ready.catch(() => {});
}
