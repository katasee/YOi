import { Device } from '../src/devices/device';
import { PushMessage } from '../src/push/push-message';
import { PushResult, PushSender } from '../src/push/push-sender';

export class FakePushSender implements PushSender {
  readonly sent: { token: string; message: PushMessage }[] = [];
  readonly answers = new Map<string, () => Promise<PushResult>>();

  send(device: Device, message: PushMessage): Promise<PushResult> {
    this.sent.push({ token: device.token, message });
    return (
      this.answers.get(device.token)?.() ?? Promise.resolve({ status: 'sent' })
    );
  }
}
