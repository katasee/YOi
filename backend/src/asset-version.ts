import { createHash } from 'node:crypto';
import { readdirSync, readFileSync } from 'node:fs';
import { join, relative } from 'node:path';
import { WEB_ROOT } from './web-root';

export const ASSETS_ROOT = join(WEB_ROOT, 'assets');

export function assetVersion(root: string): string {
  const hash = createHash('sha256');
  const files = readdirSync(root, { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile())
    .map((entry) => join(entry.parentPath, entry.name))
    .sort();

  for (const file of files) {
    hash.update(relative(root, file));
    hash.update(readFileSync(file));
  }
  return hash.digest('hex').slice(0, 10);
}

export const ASSET_VERSION = assetVersion(ASSETS_ROOT);

export const ASSETS_URL = `/book/_/${ASSET_VERSION}`;
