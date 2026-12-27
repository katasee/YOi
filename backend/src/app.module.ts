import { Module } from '@nestjs/common';
import { AccountModule } from './account/account.module';
import { AuthModule } from './auth/auth.module';
import { BookingModule } from './booking/booking.module';
import { DevicesModule } from './devices/devices.module';
import { FirebaseModule } from './firebase/firebase.module';
import { HealthController } from './health/health.controller';
import { MeController } from './me/me.controller';

@Module({
  imports: [
    FirebaseModule,
    AuthModule,
    AccountModule,
    BookingModule,
    DevicesModule,
  ],
  controllers: [HealthController, MeController],
})
export class AppModule {}
