import { initials, mapsUrl, socialLinks } from '../assets/js/links.js';

describe('socialLinks', () => {
  it('links every network the master added, in a fixed order', () => {
    const links = socialLinks({
      viber: '+48600123456',
      instagram: 'anya.nails',
      whatsapp: '+380501234567',
      telegram: 'anya_nails',
      facebook: 'anya.page',
    });

    expect(links).toEqual([
      { network: 'instagram', href: 'https://instagram.com/anya.nails' },
      { network: 'telegram', href: 'https://t.me/anya_nails' },
      { network: 'facebook', href: 'https://facebook.com/anya.page' },
      { network: 'whatsapp', href: 'https://wa.me/380501234567' },
      { network: 'viber', href: 'viber://chat?number=%2B48600123456' },
    ]);
  });

  it('has no links without socials', () => {
    expect(socialLinks(undefined)).toEqual([]);
  });
});

describe('mapsUrl', () => {
  it('searches the address on Google Maps', () => {
    expect(mapsUrl('Warszawa, ul. Puławska 145')).toBe(
      'https://www.google.com/maps/search/?api=1&query=Warszawa%2C%20ul.%20Pu%C5%82awska%20145',
    );
  });
});

describe('initials', () => {
  it.each([
    ['Аня Коваль', 'АК'],
    ['аня', 'А'],
    ['  Olena  Maria Nowak ', 'OM'],
    ['💅 Аня', '💅А'],
  ])('reads %p as %p', (name, letters) => {
    expect(initials(name)).toBe(letters);
  });
});
