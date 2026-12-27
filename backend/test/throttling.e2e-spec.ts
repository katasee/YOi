import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { createTestApp } from './test-app';

describe('Throttling the public booking routes', () => {
  let app: INestApplication<App>;

  beforeEach(async () => {
    process.env.PROXY_SECRET = 'test-secret';
    ({ app } = await createTestApp());
  });

  afterEach(async () => {
    delete process.env.PROXY_SECRET;
    await app.close();
  });

  function post(headers: Record<string, string> = {}) {
    return request(app.getHttpServer())
      .post('/book/anya/bookings')
      .set(headers)
      .send({});
  }

  const client = (ip: string) => ({
    'x-proxy-secret': 'test-secret',
    'x-client-ip': ip,
  });

  async function postTimes(count: number, headers = () => ({})) {
    for (let index = 0; index < count; index += 1) {
      await post(headers()).expect(404);
    }
  }

  it('refuses the 31st booking from one address in ten minutes', async () => {
    await postTimes(30);

    await post().expect(429);
  });

  it('counts each client behind the Worker on its own', async () => {
    await postTimes(30, () => client('198.51.100.1'));

    await post(client('198.51.100.2')).expect(404);
    await post(client('198.51.100.1')).expect(429);
  });

  it('counts every IPv6 address of one /64 network as one client', async () => {
    let next = 0;
    await postTimes(30, () => client(`2001:db8:1:1::${(next += 1)}`));

    await post(client('2001:db8:1:1:ffff::1')).expect(429);
    await post(client('2001:db8:1:2::1')).expect(404);
  });

  it('keeps IPv4 clients apart when written as IPv6', async () => {
    await postTimes(30, () => client('::ffff:198.51.100.1'));

    await post(client('::ffff:198.51.100.2')).expect(404);
    await post(client('198.51.100.1')).expect(429);
  });

  it('ignores a client address sent without the secret', async () => {
    let next = 0;
    await postTimes(30, () => ({ 'x-client-ip': `198.51.100.${(next += 1)}` }));

    await post({ 'x-client-ip': '198.51.100.99' }).expect(429);
  });

  it('refuses the 61st page request from one address in a minute', async () => {
    for (let index = 0; index < 60; index += 1) {
      await request(app.getHttpServer()).get('/book/anya/data').expect(404);
    }

    await request(app.getHttpServer()).get('/book/anya/data').expect(429);
  });

  it('leaves the master routes alone', async () => {
    for (let index = 0; index < 61; index += 1) {
      await request(app.getHttpServer()).get('/health').expect(200);
    }
  });
});
