import { Module } from '@nestjs/common';
import { DEVICE_STORE } from './device-store';
import { DevicesController } from './devices.controller';
import { FirestoreDeviceStore } from './firestore-device-store';

@Module({
  controllers: [DevicesController],
  providers: [{ provide: DEVICE_STORE, useClass: FirestoreDeviceStore }],
  exports: [DEVICE_STORE],
})
export class DevicesModule {}
