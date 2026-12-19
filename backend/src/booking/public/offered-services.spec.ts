import { offeredServices, StoredService } from './offered-services';

function service(
  name: string,
  extra: Partial<StoredService> = {},
): StoredService {
  return { id: name, name, price: 100, ...extra };
}

describe('offeredServices', () => {
  it('leaves out services the master switched off', () => {
    const services = [
      service('Манікюр'),
      service('Педикюр', { isActive: false }),
      service('Брови', { isActive: true }),
    ];

    expect(offeredServices(services).map((offered) => offered.name)).toEqual([
      'Брови',
      'Манікюр',
    ]);
  });

  it("keeps the master's order, services without a position first", () => {
    const services = [
      service('Педикюр', { position: 1 }),
      service('Брови', { position: 0 }),
      service('Манікюр 2'),
      service('манікюр 10'),
      service('Вії', { position: 1 }),
    ];

    expect(offeredServices(services).map((offered) => offered.name)).toEqual([
      'Манікюр 2',
      'манікюр 10',
      'Брови',
      'Вії',
      'Педикюр',
    ]);
  });

  it('shows only what the page needs', () => {
    const services = [
      service('Манікюр', {
        price: 450,
        emoji: '💅',
        isActive: true,
        position: 0,
      }),
      service('Брови'),
    ];

    expect(offeredServices(services)).toEqual([
      { id: 'Брови', name: 'Брови', price: 100 },
      { id: 'Манікюр', name: 'Манікюр', price: 450, emoji: '💅' },
    ]);
  });
});
