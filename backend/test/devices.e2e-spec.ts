import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { Device } from '../src/devices/device';
import { FakeDeviceStore } from './fake-device-store';
import { createTestApp } from './test-app';

const token = 'a1'.repeat(32);
const phone: Device = { token, environment: 'production', language: 'uk' };

describe('/devices/:token', () => {
  let app: INestApplication<App>;
  let deviceStore: FakeDeviceStore;

  beforeEach(async () => {
    ({ app, deviceStore } = await createTestApp());
  });

  afterEach(async () => {
    await app.close();
  });

  function save(body: object, path = token) {
    return request(app.getHttpServer())
      .put(`/devices/${path}`)
      .set('Authorization', 'Bearer good')
      .send(body);
  }

  function remove() {
    return request(app.getHttpServer())
      .delete(`/devices/${token}`)
      .set('Authorization', 'Bearer good');
  }

  it("saves the caller's phone, once however often it is sent", async () => {
    await save({ environment: 'production', language: 'pl' }).expect(204);
    await save({ environment: 'production', language: 'uk' }).expect(204);

    expect(await deviceStore.list('u1')).toEqual([phone]);
  });

  it('takes the phone over from the master who used it before', async () => {
    await deviceStore.save('u2', phone);

    await save({ environment: 'production', language: 'uk' }).expect(204);

    expect(await deviceStore.list('u2')).toEqual([]);
    expect(await deviceStore.list('u1')).toEqual([phone]);
  });

  it('refuses a malformed phone', async () => {
    await save({ environment: 'production', language: 'de' }).expect(400);
    await save({ environment: 'production', language: 'uk' }, 'abc').expect(
      400,
    );

    expect(await deviceStore.list('u1')).toEqual([]);
  });

  it("forgets the caller's phone", async () => {
    await deviceStore.save('u1', phone);

    await remove().expect(204);
    await remove().expect(204);

    expect(await deviceStore.list('u1')).toEqual([]);
  });

  it("keeps another master's phone", async () => {
    await deviceStore.save('u2', phone);

    await remove().expect(204);

    expect(await deviceStore.list('u2')).toEqual([phone]);
  });

  it('answers 401 without a token', async () => {
    const server = app.getHttpServer();

    await request(server).put(`/devices/${token}`).send(phone).expect(401);
    await request(server).delete(`/devices/${token}`).expect(401);
  });
});
