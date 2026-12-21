import { NestExpressApplication } from '@nestjs/platform-express';
import { ASSETS_ROOT } from './asset-version';

export function configureApp(app: NestExpressApplication): void {
  app.set('trust proxy', 1);
  app.useStaticAssets(ASSETS_ROOT, {
    prefix: '/book/_/:version',
    index: false,
    redirect: false,
    immutable: true,
    maxAge: '365d',
  });
}
