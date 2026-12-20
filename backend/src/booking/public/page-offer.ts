import { StoredOffer } from '../booking-store';
import { BookingPage, Socials } from '../page/booking-page';
import { OfferedService, offeredServices } from './offered-services';
import { offeredWindows } from './offered-windows';

export interface Master {
  displayName: string;
  specialty?: string;
  about?: string;
  address?: string;
  socials?: Socials;
}

export interface OfferedWindow {
  id: string;
  date: string;
  time: string;
}

export type PageOffer =
  | { status: 'closed'; master: Master }
  | {
      status: 'open';
      master: Master;
      currency: string;
      services: OfferedService[];
      windows: OfferedWindow[];
      today: string;
    };

export function closedOffer(page: BookingPage): PageOffer {
  return { status: 'closed', master: master(page) };
}

export function openOffer(
  page: BookingPage,
  offer: StoredOffer,
  now: Date,
  today: string,
): PageOffer {
  const services = offeredServices(offer.services);

  if (services.length === 0) {
    return closedOffer(page);
  }
  return {
    status: 'open',
    master: master(page),
    currency: offer.currency,
    services,
    windows: offeredWindows(offer.slots, now, page.timeZone).map(
      ({ id, date, time }) => ({ id, date, time }),
    ),
    today,
  };
}

function master(page: BookingPage): Master {
  const { displayName, specialty, about, address, socials } = page;

  return { displayName, specialty, about, address, socials };
}
