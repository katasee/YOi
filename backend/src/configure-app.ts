import { NestExpressApplication } from '@nestjs/platform-express';
import type { Response } from 'express';
import { ASSETS_ROOT, ASSETS_URL } from './asset-version';

export function configureApp(app: NestExpressApplication): void {
  app.set('trust proxy', 1);
  app.useStaticAssets(ASSETS_ROOT, {
    prefix: '/book/_/:version',
    index: false,
    redirect: false,
    immutable: true,
    maxAge: '365d',
    setHeaders: (response: Response) => {
      if (response.req.baseUrl !== ASSETS_URL) {
        response.setHeader('Cache-Control', 'no-store');
      }
    },
  });
}
