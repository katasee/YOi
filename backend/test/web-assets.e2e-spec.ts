import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { createTestApp } from './test-app';

describe('GET /book/_/', () => {
  let app: INestApplication<App>;

  beforeEach(async () => {
    ({ app } = await createTestApp());
  });

  afterEach(async () => {
    await app.close();
  });

  it('serves the page fonts without a token', () =>
    request(app.getHttpServer())
      .get('/book/_/fonts/ElmsSans-Regular.ttf')
      .expect(200)
      .expect('Content-Type', /font\/ttf/));

  it('answers 404 for a missing file', () =>
    request(app.getHttpServer()).get('/book/_/missing.js').expect(404));
});
