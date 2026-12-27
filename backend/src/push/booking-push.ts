import { Inject, Injectable, Logger } from '@nestjs/common';
import { BookingEvent } from '../booking/booking-event';
import { Device } from '../devices/device';
import { DEVICE_STORE, type DeviceStore } from '../devices/device-store';
import { bookingMessage } from './push-message';
import { PUSH_SENDER, type PushSender } from './push-sender';

@Injectable()
export class BookingPush {
  private readonly logger = new Logger(BookingPush.name);

  constructor(
    @Inject(DEVICE_STORE) private readonly devices: DeviceStore,
    @Inject(PUSH_SENDER) private readonly sender: PushSender | null,
  ) {}

  async notify(uid: string, event: BookingEvent): Promise<void> {
    if (this.sender === null) {
      return;
    }
    const sender = this.sender;

    await this.attempt(uid, async () => {
      const devices = await this.devices.list(uid);

      await Promise.all(
        devices.map((device) =>
          this.attempt(uid, () => this.tell(sender, uid, device, event)),
        ),
      );
    });
  }

  private async tell(
    sender: PushSender,
    uid: string,
    device: Device,
    event: BookingEvent,
  ): Promise<void> {
    const message = bookingMessage(event, device.language);
    const result = await sender.send(device, message);

    switch (result.status) {
      case 'sent':
        this.logger.log(`Push sent: ${uid}`);
        break;
      case 'gone':
        await this.devices.remove(uid, device.token);
        break;
      case 'failed':
        this.warn(uid, result.reason);
    }
  }

  private async attempt(uid: string, work: () => Promise<void>): Promise<void> {
    try {
      await work();
    } catch (error) {
      this.warn(uid, error instanceof Error ? error.name : 'unknown');
    }
  }

  private warn(uid: string, reason: string): void {
    this.logger.warn(`Push failed: ${uid} ${reason}`);
  }
}
