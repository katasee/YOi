/**
 * @typedef {'instagram' | 'telegram' | 'facebook' | 'whatsapp' | 'viber'} Network
 * @typedef {Partial<Record<Network, string>>} Socials
 */

/** @type {Record<Network, string>} */
export const NETWORK_NAMES = {
  instagram: 'Instagram',
  telegram: 'Telegram',
  facebook: 'Facebook',
  whatsapp: 'WhatsApp',
  viber: 'Viber',
};

/** @type {Record<Network, (contact: string) => string>} */
const LINKS = {
  instagram: (handle) => `https://instagram.com/${handle}`,
  telegram: (handle) => `https://t.me/${handle}`,
  facebook: (handle) => `https://facebook.com/${handle}`,
  whatsapp: (phone) => `https://wa.me/${phone.replace('+', '')}`,
  viber: (phone) => `viber://chat?number=${encodeURIComponent(phone)}`,
};

/**
 * @param {Socials | undefined} socials
 * @returns {{ network: Network, href: string }[]}
 */
export function socialLinks(socials) {
  const networks = /** @type {Network[]} */ (Object.keys(LINKS));

  return networks.flatMap((network) => {
    const contact = socials?.[network];

    return contact === undefined
      ? []
      : [{ network, href: LINKS[network](contact) }];
  });
}

/**
 * @param {string} address
 * @returns {string}
 */
export function mapsUrl(address) {
  return `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(address)}`;
}

/**
 * @param {string} name
 * @returns {string}
 */
export function initials(name) {
  return name
    .trim()
    .split(/\s+/)
    .slice(0, 2)
    .map((word) => (Array.from(word)[0] ?? '').toLocaleUpperCase())
    .join('');
}
