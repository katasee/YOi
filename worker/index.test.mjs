import assert from 'node:assert/strict';
import { afterEach, beforeEach, test } from 'node:test';
import worker from './index.js';

const realFetch = globalThis.fetch;
let sent;

beforeEach(() => {
  sent = undefined;
  globalThis.fetch = async (url, init) => {
    sent = { url, init };
    return new Response('ok', { status: 201 });
  };
});

afterEach(() => {
  globalThis.fetch = realFetch;
});

function booking(headers = {}) {
  return new Request('https://getyoi.app/book/anya/bookings?a=1', {
    method: 'POST',
    body: '{"x":1}',
    headers: { 'cf-connecting-ip': '1.2.3.4', ...headers },
  });
}

test('forwards the request to the server', async () => {
  const response = await worker.fetch(booking(), { PROXY_SECRET: 'secret' });

  assert.equal(response.status, 201);
  assert.equal(sent.url, 'https://api.getyoi.app/book/anya/bookings?a=1');
  assert.equal(sent.init.method, 'POST');
  assert.equal(sent.init.redirect, 'manual');
  assert.equal(await new Response(sent.init.body).text(), '{"x":1}');
});

test('overwrites forged headers', async () => {
  const forged = { 'x-client-ip': '9.9.9.9', 'x-proxy-secret': 'forged' };
  await worker.fetch(booking(forged), { PROXY_SECRET: 'secret' });

  assert.equal(sent.init.headers.get('x-client-ip'), '1.2.3.4');
  assert.equal(sent.init.headers.get('x-proxy-secret'), 'secret');
});

test('answers 503 without the secret', async (context) => {
  context.mock.method(console, 'error', () => {});
  const response = await worker.fetch(booking(), {});

  assert.equal(response.status, 503);
  assert.equal(sent, undefined);
});
