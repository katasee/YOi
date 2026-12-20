import { BadRequestException } from '@nestjs/common';
import { parseBookingPage } from './booking-page';

function body(changes: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    isEnabled: true,
    slug: ' Anya.Nails ',
    displayName: ' Аня ',
    specialty: 'Манікюр',
    about: 'Працюю з 2019 року',
    address: 'Warszawa, Marszałkowska 1',
    socials: {
      instagram: '@Olena',
      telegram: 't.me/olena_k',
      facebook: 'https://www.facebook.com/Olena.K/',
      whatsapp: '+48 600 123 456',
      viber: '+49 1512 3456789',
    },
    timeZone: 'Europe/Warsaw',
    ...changes,
  };
}

function refusedField(input: unknown): unknown {
  try {
    parseBookingPage(input);
  } catch (error) {
    if (error instanceof BadRequestException) {
      return (error.getResponse() as { field: string }).field;
    }
    throw error;
  }
  return undefined;
}

describe('parseBookingPage', () => {
  it('reads a full page with every value normalized', () => {
    expect(parseBookingPage(body())).toEqual({
      isEnabled: true,
      slug: 'anya.nails',
      displayName: 'Аня',
      specialty: 'Манікюр',
      about: 'Працюю з 2019 року',
      address: 'Warszawa, Marszałkowska 1',
      socials: {
        instagram: 'olena',
        telegram: 'olena_k',
        facebook: 'olena.k',
        whatsapp: '+48600123456',
        viber: '+4915123456789',
      },
      timeZone: 'Europe/Warsaw',
    });
  });

  it('drops empty optional values', () => {
    const page = parseBookingPage(
      body({ specialty: ' ', about: '', socials: { instagram: '' } }),
    );

    expect(page).not.toHaveProperty('specialty');
    expect(page).not.toHaveProperty('about');
    expect(page).not.toHaveProperty('socials');
  });

  it('reads a page without socials', () => {
    expect(parseBookingPage(body({ socials: undefined }))).not.toHaveProperty(
      'socials',
    );
  });

  it.each([
    ['a body that is not an object', 'nope', 'body'],
    ['a missing switch', body({ isEnabled: 'yes' }), 'isEnabled'],
    ['a short slug', body({ slug: 'ab' }), 'slug'],
    ['an empty name', body({ displayName: ' ' }), 'displayName'],
    ['a long name', body({ displayName: 'a'.repeat(201) }), 'displayName'],
    ['a long about', body({ about: 'a'.repeat(501) }), 'about'],
    [
      'a handle with no letters',
      body({ socials: { instagram: '@@' } }),
      'instagram',
    ],
    ['a short phone', body({ socials: { whatsapp: '123' } }), 'whatsapp'],
    [
      'a Russian phone',
      body({ socials: { viber: '+7 912 345 67 89' } }),
      'viber',
    ],
    ['socials that are not an object', body({ socials: 'x' }), 'socials'],
    ['an unknown zone', body({ timeZone: 'Mars/Base' }), 'timeZone'],
    ['a fixed offset', body({ timeZone: '+01:00' }), 'timeZone'],
    ['an Etc zone', body({ timeZone: 'Etc/GMT-1' }), 'timeZone'],
    [
      'a facebook link with no name',
      body({ socials: { facebook: 'facebook.com/' } }),
      'facebook',
    ],
  ])('refuses %s', (_name, input, field) => {
    expect(refusedField(input)).toBe(field);
  });
});
