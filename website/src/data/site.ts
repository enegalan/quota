import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

export { REPO } from './site-client';
import { REPO } from './site-client';
export const REPO_URL = `https://github.com/${REPO}`;
export const RELEASES_URL = `${REPO_URL}/releases`;
export const LATEST_RELEASE_URL = `${RELEASES_URL}/latest`;
export const CHANGELOG_URL = `${REPO_URL}/blob/main/CHANGELOG.md`;
export const ISSUES_URL = `${REPO_URL}/issues`;
export const LICENSE_URL = `${REPO_URL}/blob/main/LICENSE`;

/** App version read at build time from the app's Info.plist, so the site never drifts. */
function readAppVersion(): string {
  try {
    const plist = readFileSync(resolve(process.cwd(), '../App/Info.plist'), 'utf8');
    const match = plist.match(/<key>CFBundleShortVersionString<\/key>\s*<string>([^<]+)<\/string>/);
    if (match) return match[1];
  } catch {
    // fall through
  }
  return '1.5.0';
}

export const APP_VERSION = readAppVersion();

export function assetZip(version: string, arch: 'arm64' | 'x86_64'): string {
  return `${RELEASES_URL}/download/v${version}/Quota-${version}-${arch}.zip`;
}
