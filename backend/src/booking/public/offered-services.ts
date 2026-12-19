export interface StoredService {
  id: string;
  name: string;
  price: number;
  isActive?: boolean;
  position?: number;
  emoji?: string;
}

export interface OfferedService {
  id: string;
  name: string;
  price: number;
  emoji?: string;
}

const NAME_ORDER = new Intl.Collator(undefined, {
  numeric: true,
  sensitivity: 'base',
});

export function offeredServices(services: StoredService[]): OfferedService[] {
  return services
    .filter((service) => service.isActive !== false)
    .sort(byOrder)
    .map(({ id, name, price, emoji }) =>
      emoji === undefined ? { id, name, price } : { id, name, price, emoji },
    );
}

function byOrder(left: StoredService, right: StoredService): number {
  if (left.position === right.position) {
    return NAME_ORDER.compare(left.name, right.name);
  }
  if (left.position === undefined) {
    return -1;
  }
  if (right.position === undefined) {
    return 1;
  }
  return left.position - right.position;
}
