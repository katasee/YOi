import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { createTestApp } from './test-app';

describe('GET /me', () => {
  let app: INestApplication<App>;

  beforeEach(async () => {
    ({ app } = await createTestApp());
  });

  afterEach(async () => {
    await app.close();
  });

  it('answers with the caller for a valid token', () =>
    request(app.getHttpServer())
      .get('/me')
      .set('Authorization', 'Bearer good')
      .expect(200)
      .expect({ uid: 'u1', email: 'a@b.c' }));

  it('answers 401 without a token', () =>
    request(app.getHttpServer()).get('/me').expect(401));

  it('answers 401 for a rejected token', () =>
    request(app.getHttpServer())
      .get('/me')
      .set('Authorization', 'Bearer bad')
      .expect(401));

  it('answers 503 when Google cannot be reached', () =>
    request(app.getHttpServer())
      .get('/me')
      .set('Authorization', 'Bearer down')
      .expect(503));
});
