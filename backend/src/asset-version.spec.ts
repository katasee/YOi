import { mkdirSync, mkdtempSync, renameSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { assetVersion } from './asset-version';

describe('assetVersion', () => {
  function assets(): string {
    const root = mkdtempSync(join(tmpdir(), 'assets-'));
    mkdirSync(join(root, 'js'));
    writeFileSync(join(root, 'page.css'), 'body {}');
    writeFileSync(join(root, 'js', 'main.js'), 'export {};');

    return root;
  }

  it('is the same for the same files', () => {
    expect(assetVersion(assets())).toBe(assetVersion(assets()));
  });

  it('changes when a file changes', () => {
    const root = assets();
    const before = assetVersion(root);
    writeFileSync(join(root, 'page.css'), 'body { margin: 0 }');

    expect(assetVersion(root)).not.toBe(before);
  });

  it('changes when a file is renamed', () => {
    const root = assets();
    const before = assetVersion(root);
    renameSync(join(root, 'page.css'), join(root, 'site.css'));

    expect(assetVersion(root)).not.toBe(before);
  });

  it('is 10 hex characters', () => {
    expect(assetVersion(assets())).toMatch(/^[0-9a-f]{10}$/);
  });
});
