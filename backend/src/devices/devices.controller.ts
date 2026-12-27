import {
  Body,
  Controller,
  Delete,
  HttpCode,
  Inject,
  Param,
  Put,
} from '@nestjs/common';
import { CurrentUser } from '../auth/current-user.decorator';
import type { VerifiedUser } from '../auth/token-verifier';
import { parseDevice, parseToken } from './device';
import { DEVICE_STORE, type DeviceStore } from './device-store';

@Controller('devices')
export class DevicesController {
  constructor(@Inject(DEVICE_STORE) private readonly store: DeviceStore) {}

  @Put(':token')
  @HttpCode(204)
  async save(
    @CurrentUser() user: VerifiedUser,
    @Param('token') token: string,
    @Body() body: unknown,
  ): Promise<void> {
    await this.store.save(user.uid, parseDevice(token, body));
  }

  @Delete(':token')
  @HttpCode(204)
  async remove(
    @CurrentUser() user: VerifiedUser,
    @Param('token') token: string,
  ): Promise<void> {
    await this.store.remove(user.uid, parseToken(token));
  }
}
