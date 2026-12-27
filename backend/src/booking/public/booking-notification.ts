import { BookingEvent } from '../../push/push-message';
import { BookedSlot } from '../booking-store';

export interface BookingNotification {
  date: string;
  time: string;
  clientId: string;
  clientName: string;
  serviceName: string;
  createdAt: Date;
  expiresAt: Date;
}

const KEPT_MS = 30 * 24 * 60 * 60 * 1000;

export interface NotifiedClient {
  id: string;
  name: unknown;
}

export function bookingNotification(
  booked: BookedSlot,
  client: NotifiedClient,
  typedName: string,
  now: Date,
): BookingNotification {
  const { id, name } = client;

  return {
    date: booked.date,
    time: booked.time,
    clientId: id,
    clientName: typeof name === 'string' && name !== '' ? name : typedName,
    serviceName: booked.serviceName,
    createdAt: now,
    expiresAt: new Date(now.getTime() + KEPT_MS),
  };
}

export function bookingEvent(
  notificationId: string,
  notification: BookingNotification,
): BookingEvent {
  const { date, time, clientId, clientName, serviceName } = notification;

  return { notificationId, date, time, clientId, clientName, serviceName };
}
