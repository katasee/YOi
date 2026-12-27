import {
  Inject,
  Injectable,
  Logger,
  ServiceUnavailableException,
} from '@nestjs/common';
import { CLOCK, type Clock } from './clock';
import { localNow } from './local-time';

export const DAILY_READS = 20_000;

const QUOTA_TIME_ZONE = 'America/Los_Angeles';

@Injectable()
export class ReadBudget {
  private readonly logger = new Logger(ReadBudget.name);
  private day = '';
  private spent = 0;

  constructor(@Inject(CLOCK) private readonly clock: Clock) {}

  check(): void {
    this.startDay();

    if (this.spent >= DAILY_READS) {
      throw new ServiceUnavailableException();
    }
  }

  spend(reads: number): void {
    this.startDay();
    const wasLeft = this.spent < DAILY_READS;
    this.spent += reads;

    if (wasLeft && this.spent >= DAILY_READS) {
      this.logger.warn(`Public pages spent the ${DAILY_READS} reads of a day`);
    }
  }

  private startDay(): void {
    const today = localNow(this.clock.now(), QUOTA_TIME_ZONE).date;

    if (today !== this.day) {
      this.day = today;
      this.spent = 0;
    }
  }
}
