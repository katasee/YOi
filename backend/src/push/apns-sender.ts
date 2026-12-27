import { connect, OutgoingHttpHeaders } from 'node:http2';
import { Clock } from '../booking/public/clock';
import { Device, PushEnvironment } from '../devices/device';
import { ApnsToken } from './apns-token';
import { PushMessage } from './push-message';
import { PushResult, PushSender } from './push-sender';

export type ApnsHosts = Record<PushEnvironment, string>;

interface ApnsRequest {
  host: string;
  headers: OutgoingHttpHeaders;
  body: string;
}

interface Reply {
  status: number;
  reason: string;
}

const APPLE: ApnsHosts = {
  production: 'https://api.push.apple.com',
  sandbox: 'https://api.sandbox.push.apple.com',
};
const TOPIC = 'app.yoi.kate';
const EXPIRES_AFTER_SECONDS = 24 * 60 * 60;
const NO_ANSWER = 0;

export class ApnsSender implements PushSender {
  constructor(
    private readonly token: Pick<ApnsToken, 'current'>,
    private readonly clock: Clock,
    private readonly hosts: ApnsHosts = APPLE,
    private readonly timeoutMs = 10_000,
  ) {}

  async send(device: Device, message: PushMessage): Promise<PushResult> {
    const request = this.request(device, message);
    const first = await post(request, this.timeoutMs);

    return result(
      isWorthRepeating(first) ? await post(request, this.timeoutMs) : first,
    );
  }

  private request(device: Device, message: PushMessage): ApnsRequest {
    const { title, body, booking } = message;
    const now = Math.floor(this.clock.now().getTime() / 1000);

    return {
      host: this.hosts[device.environment],
      headers: {
        ':method': 'POST',
        ':path': `/3/device/${device.token}`,
        authorization: `bearer ${this.token.current()}`,
        'apns-topic': TOPIC,
        'apns-push-type': 'alert',
        'apns-priority': '10',
        'apns-expiration': String(now + EXPIRES_AFTER_SECONDS),
        'apns-collapse-id': booking.notificationId,
      },
      body: JSON.stringify({
        aps: { alert: { title, body }, sound: 'default' },
        booking,
      }),
    };
  }
}

function post(request: ApnsRequest, timeoutMs: number): Promise<Reply> {
  return new Promise((resolve) => {
    const session = connect(request.host);
    const finish = (reply: Reply) => {
      clearTimeout(timer);
      session.destroy();
      resolve(reply);
    };
    const lost = () => finish({ status: NO_ANSWER, reason: 'connection' });
    const timer = setTimeout(
      () => finish({ status: NO_ANSWER, reason: 'timeout' }),
      timeoutMs,
    );
    session.on('error', lost);

    const stream = session.request(request.headers);
    let status = NO_ANSWER;
    let body = '';
    stream.setEncoding('utf8');
    stream.on('response', (headers) => {
      status = headers[':status'] ?? NO_ANSWER;
    });
    stream.on('data', (chunk: string) => (body += chunk));
    stream.on('error', lost);
    stream.on('close', () =>
      status === NO_ANSWER
        ? lost()
        : finish({ status, reason: reasonIn(body) ?? `http-${status}` }),
    );
    stream.end(request.body);
  });
}

function isWorthRepeating({ status, reason }: Reply): boolean {
  return status >= 500 || reason === 'connection';
}

function result({ status, reason }: Reply): PushResult {
  if (status === 200) {
    return { status: 'sent' };
  }
  return status === 410 || reason === 'BadDeviceToken'
    ? { status: 'gone' }
    : { status: 'failed', reason };
}

function reasonIn(body: string): string | null {
  try {
    const { reason } = JSON.parse(body) as { reason?: unknown };
    return typeof reason === 'string' ? reason : null;
  } catch {
    return null;
  }
}
