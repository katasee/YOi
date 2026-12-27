import { Logger, Module } from '@nestjs/common';
import { CLOCK, type Clock, systemClock } from '../booking/public/clock';
import { DevicesModule } from '../devices/devices.module';
import { apnsKey } from './apns-key';
import { ApnsSender } from './apns-sender';
import { ApnsToken } from './apns-token';
import { BookingPush } from './booking-push';
import { PUSH_SENDER, type PushSender } from './push-sender';

@Module({
  imports: [DevicesModule],
  providers: [
    { provide: CLOCK, useValue: systemClock },
    {
      provide: PUSH_SENDER,
      useFactory: (clock: Clock) => createPushSender(process.env, clock),
      inject: [CLOCK],
    },
    BookingPush,
  ],
  exports: [BookingPush],
})
export class PushModule {}

function createPushSender(
  env: NodeJS.ProcessEnv,
  clock: Clock,
): PushSender | null {
  const key = apnsKey(env);

  if (key === null) {
    new Logger(PushModule.name).warn('No APNS_KEY: pushes are off');
    return null;
  }
  return new ApnsSender(new ApnsToken(key, clock), clock);
}
