import { NestExpressApplication } from '@nestjs/platform-express';
import { join } from 'node:path';
import { WEB_ROOT } from './web-root';

export function configureApp(app: NestExpressApplication): void {
  app.set('trust proxy', 1);
  app.useStaticAssets(join(WEB_ROOT, 'assets'), {
    prefix: '/book/_/',
    index: false,
    redirect: false,
  });
}
