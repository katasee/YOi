import { Device } from './device';

export interface DeviceStore {
  save(uid: string, device: Device): Promise<void>;
  remove(uid: string, token: string): Promise<void>;
  list(uid: string): Promise<Device[]>;
  removeAll(uid: string): Promise<void>;
}

export const DEVICE_STORE = Symbol('DEVICE_STORE');
