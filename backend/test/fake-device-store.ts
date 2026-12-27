import { Device } from '../src/devices/device';
import { DeviceStore } from '../src/devices/device-store';

export class FakeDeviceStore implements DeviceStore {
  private readonly owned = new Map<string, { uid: string; device: Device }>();

  save(uid: string, device: Device): Promise<void> {
    this.owned.set(device.token, { uid, device });
    return Promise.resolve();
  }

  remove(uid: string, token: string): Promise<void> {
    if (this.owned.get(token)?.uid === uid) {
      this.owned.delete(token);
    }
    return Promise.resolve();
  }

  list(uid: string): Promise<Device[]> {
    return Promise.resolve(
      [...this.owned.values()]
        .filter((entry) => entry.uid === uid)
        .map((entry) => entry.device),
    );
  }

  async removeAll(uid: string): Promise<void> {
    for (const device of await this.list(uid)) {
      this.owned.delete(device.token);
    }
  }
}
