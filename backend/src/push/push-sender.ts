import { Device } from '../devices/device';
import { PushMessage } from './push-message';

export type PushResult =
  { status: 'sent' | 'gone' } | { status: 'failed'; reason: string };

export interface PushSender {
  send(device: Device, message: PushMessage): Promise<PushResult>;
}

export const PUSH_SENDER = Symbol('PUSH_SENDER');
