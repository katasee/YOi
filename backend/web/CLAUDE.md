# Booking page

The public page a client opens (`docs/adr/004-booking-page.md`). Plain ES modules, no build step, no
framework; it lives in `backend/` because the server serves it and Railway builds only that folder.

- Master data reaches the DOM only through `textContent`; the server escapes the Open Graph tags.
- Pure logic sits in its own modules with specs in `backend/web/spec/`, outside `backend/web/assets/` so
  specs are never served. `main.js` only holds state and draws.
- The page never reads the browser clock: "today" comes from the server, in the master's zone.
- Asset URLs carry a hash computed at start: restart the local server to see a change. An old version
  is served `no-store`, or an old instance fills the new URL's cache during a deploy.
- Typing never calls `render()`: it replaces the fields and loses the focus.

**Check in Safari 27 itself and in Chrome.** A `WKWebView` script on an older macOS and the iOS 26
simulator miss the scroll bugs.

- No `container-type`: Safari lays the container out empty first and the scroll position is lost.
- `overflow-anchor: none` on `body`: Safari 27 anchors to replaced content and threw the page to the
  bottom.
- Moving to the next step is one View Transition that holds the redraw and an instant scroll. Never
  animate card heights and the scroll separately: on iOS they fall out of step.
- What stays on its step is a plain `render()`: iOS does not paint under the status bar during a
  transition, and the card above blinks.
- Step 2 keeps one height until a time is picked, or the screen jumps on every date.
