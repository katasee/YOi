import { PushLanguage } from '../devices/device';

export interface BookingEvent {
  notificationId: string;
  clientId: string;
  clientName: string;
  serviceName: string;
  date: string;
  time: string;
}

export interface PushMessage {
  title: string;
  body: string;
  booking: Pick<BookingEvent, 'notificationId' | 'clientId' | 'date' | 'time'>;
}

interface Wording {
  title: string;
  at: string;
}

const WORDING: Record<PushLanguage, Wording> = {
  uk: { title: 'Новий запис', at: 'о' },
  pl: { title: 'Nowa rezerwacja', at: 'o' },
  en: { title: 'New booking', at: 'at' },
};

export function bookingMessage(
  event: BookingEvent,
  language: PushLanguage,
): PushMessage {
  const { notificationId, clientId, clientName, serviceName, date, time } =
    event;
  const { title, at } = WORDING[language];

  return {
    title: `${title}: ${clientName}`,
    body: `${serviceName}, ${dayAndMonth(date, language)} ${at} ${time}`,
    booking: { notificationId, clientId, date, time },
  };
}

function dayAndMonth(date: string, language: PushLanguage): string {
  return new Intl.DateTimeFormat(language, {
    day: 'numeric',
    month: 'long',
    timeZone: 'UTC',
  }).format(new Date(`${date}T00:00:00Z`));
}
