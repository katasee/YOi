import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { ASSET_VERSION } from '../src/asset-version';
import { createTestApp } from './test-app';

describe('GET /book/_/', () => {
  let app: INestApplication<App>;

  beforeEach(async () => {
    ({ app } = await createTestApp());
  });

  afterEach(async () => {
    await app.close();
  });

  it('serves the page fonts without a token, cached for a year', () =>
    request(app.getHttpServer())
      .get(`/book/_/${ASSET_VERSION}/fonts/ElmsSans-Regular.ttf`)
      .expect(200)
      .expect('Content-Type', /font\/ttf/)
      .expect('Cache-Control', /max-age=31536000/)
      .expect('Cache-Control', /immutable/));

  it('serves the logo as an image', () =>
    request(app.getHttpServer())
      .get(`/book/_/${ASSET_VERSION}/img/logo.png`)
      .expect(200)
      .expect('Content-Type', /image\/png/));

  it('serves a file under another version without caching it', () =>
    request(app.getHttpServer())
      .get('/book/_/0000000000/js/main.js')
      .expect(200)
      .expect('Cache-Control', 'no-store'));

  it('answers 404 for a missing file', () =>
    request(app.getHttpServer())
      .get(`/book/_/${ASSET_VERSION}/missing.js`)
      .expect(404));
});
