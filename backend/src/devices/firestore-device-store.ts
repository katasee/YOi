import { Inject, Injectable } from '@nestjs/common';
import type { App } from 'firebase-admin/app';
import {
  CollectionReference,
  getFirestore,
  Query,
} from 'firebase-admin/firestore';
import { FIREBASE_APP } from '../firebase/firebase-app';
import { Device } from './device';
import { DeviceStore } from './device-store';

const PHONES_PER_MASTER = 10;

@Injectable()
export class FirestoreDeviceStore implements DeviceStore {
  constructor(@Inject(FIREBASE_APP) private readonly app: App) {}

  private get devices(): CollectionReference {
    return getFirestore(this.app).collection('devices');
  }

  async save(uid: string, device: Device): Promise<void> {
    const { token, environment, language } = device;

    await this.devices.doc(token).set({ uid, environment, language });
  }

  async remove(uid: string, token: string): Promise<void> {
    const device = this.devices.doc(token);

    await device.firestore.runTransaction(async (transaction) => {
      const owner: unknown = (await transaction.get(device)).get('uid');

      if (owner === uid) {
        transaction.delete(device);
      }
    });
  }

  async list(uid: string): Promise<Device[]> {
    const devices = await this.ownedBy(uid).limit(PHONES_PER_MASTER).get();

    return devices.docs.map(
      (device) => ({ ...device.data(), token: device.id }) as Device,
    );
  }

  async removeAll(uid: string): Promise<void> {
    const devices = await this.ownedBy(uid).get();

    await Promise.all(
      devices.docs.map((device) => this.remove(uid, device.id)),
    );
  }

  private ownedBy(uid: string): Query {
    return this.devices.where('uid', '==', uid);
  }
}
