import {
  createServer,
  Http2Server,
  IncomingHttpHeaders,
  ServerHttp2Session,
  ServerHttp2Stream,
} from 'node:http2';
import type { AddressInfo } from 'node:net';
import { Device } from '../devices/device';
import { ApnsSender } from './apns-sender';
import { PushMessage } from './push-message';

const now = new Date('2026-12-28T10:00:00Z');
const phone: Device = {
  token: 'a1'.repeat(32),
  environment: 'production',
  language: 'uk',
};
const message: PushMessage = {
  title: 'Новий запис: Анна',
  body: 'Манікюр, 28 грудня о 14:00',
  booking: {
    notificationId: 'n1',
    clientId: 'c1',
    date: '2026-12-28',
    time: '14:00',
  },
};

type Answer = (stream: ServerHttp2Stream) => void;

function answer(status: number, reason?: string): Answer {
  return (stream) => {
    stream.respond({ ':status': status });
    stream.end(reason === undefined ? '' : JSON.stringify({ reason }));
  };
}

describe('ApnsSender', () => {
  let server: Http2Server;
  let url: string;
  let answers: Answer[];
  let received: { headers: IncomingHttpHeaders; body: string }[];
  let sessions: Set<ServerHttp2Session>;

  beforeEach(async () => {
    answers = [];
    received = [];
    sessions = new Set();
    server = createServer();
    server.on('session', (session) => {
      sessions.add(session);
      session.on('close', () => sessions.delete(session));
    });
    server.on('stream', (stream, headers) => {
      let body = '';
      stream.on('error', () => undefined);
      stream.setEncoding('utf8');
      stream.on('data', (chunk: string) => (body += chunk));
      stream.on('end', () => {
        received.push({ headers, body });
        answers.shift()?.(stream);
      });
    });
    await new Promise<void>((resolve) =>
      server.listen(0, '127.0.0.1', resolve),
    );
    url = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
  });

  afterEach(async () => {
    sessions.forEach((session) => session.destroy());
    await new Promise((resolve) => server.close(resolve));
  });

  function send(device = phone, timeoutMs = 5_000) {
    const hosts = { production: url, sandbox: 'http://127.0.0.1:1' };
    const token = { current: () => 'signed' };

    return new ApnsSender(token, { now: () => now }, hosts, timeoutMs).send(
      device,
      message,
    );
  }

  it('hands Apple the message', async () => {
    answers = [answer(200)];

    expect(await send()).toEqual({ status: 'sent' });
    expect(received[0].headers).toMatchObject({
      ':method': 'POST',
      ':path': `/3/device/${phone.token}`,
      authorization: 'bearer signed',
      'apns-topic': 'app.yoi.kate',
      'apns-push-type': 'alert',
      'apns-priority': '10',
      'apns-expiration': String(now.getTime() / 1000 + 24 * 60 * 60),
      'apns-collapse-id': 'n1',
    });
    expect(JSON.parse(received[0].body)).toEqual({
      aps: {
        alert: { title: message.title, body: message.body },
        sound: 'default',
      },
      booking: message.booking,
    });
  });

  it('uses the host of the phone, and reports one it cannot reach', async () => {
    expect(await send({ ...phone, environment: 'sandbox' })).toEqual({
      status: 'failed',
      reason: 'connection',
    });
    expect(received).toEqual([]);
  });

  it.each([
    [410, 'Unregistered'],
    [400, 'BadDeviceToken'],
  ])('knows a dead phone by %s %s', async (status, reason) => {
    answers = [answer(status, reason)];

    expect(await send()).toEqual({ status: 'gone' });
  });

  it('does not repeat a push Apple refused', async () => {
    answers = [answer(403, 'InvalidProviderToken'), answer(200)];

    expect(await send()).toEqual({
      status: 'failed',
      reason: 'InvalidProviderToken',
    });
    expect(received).toHaveLength(1);
  });

  it.each<[string, Answer]>([
    ['an outage', answer(503, 'ServiceUnavailable')],
    ['a dropped connection', (stream) => stream.session?.destroy()],
  ])('tries once more after %s', async (_, first) => {
    answers = [first, answer(200)];

    expect(await send()).toEqual({ status: 'sent' });
    expect(received).toHaveLength(2);
  });

  it('gives up after the second outage', async () => {
    answers = [answer(503), answer(503), answer(200)];

    expect(await send()).toEqual({ status: 'failed', reason: 'http-503' });
    expect(received).toHaveLength(2);
  });

  it('gives up on an answer that never comes, without repeating', async () => {
    expect(await send(phone, 100)).toEqual({
      status: 'failed',
      reason: 'timeout',
    });
    expect(received).toHaveLength(1);
  });

  it('closes its connection', async () => {
    answers = [answer(200)];
    await send();
    await new Promise((resolve) => setTimeout(resolve, 50));

    expect(sessions.size).toBe(0);
  });
});
