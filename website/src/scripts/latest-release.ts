// Upgrades download links to the latest GitHub release at runtime.
// The static HTML already points at the version the site was built with,
// so this only matters when a release ships between site deploys.

interface ReleaseAsset {
  name: string;
  browser_download_url: string;
}
interface Release {
  tag_name: string;
  assets: ReleaseAsset[];
}

const CACHE_KEY = 'quota:latest-release';
const CACHE_TTL = 60 * 60 * 1000;

async function fetchLatest(repo: string): Promise<Release | null> {
  try {
    const cached = sessionStorage.getItem(CACHE_KEY);
    if (cached) {
      const { at, data } = JSON.parse(cached) as { at: number; data: Release };
      if (Date.now() - at < CACHE_TTL) return data;
    }
  } catch {
    // ignore
  }
  try {
    const res = await fetch(`https://api.github.com/repos/${repo}/releases/latest`, {
      headers: { Accept: 'application/vnd.github+json' },
    });
    if (!res.ok) return null;
    const data = (await res.json()) as Release;
    try {
      sessionStorage.setItem(CACHE_KEY, JSON.stringify({ at: Date.now(), data }));
    } catch {
      // ignore
    }
    return data;
  } catch {
    return null;
  }
}

export async function upgradeDownloadLinks(repo: string): Promise<void> {
  const release = await fetchLatest(repo);
  if (!release) return;
  const version = release.tag_name.replace(/^v/, '');
  for (const el of document.querySelectorAll<HTMLAnchorElement>('a[data-arch]')) {
    const arch = el.dataset.arch;
    const asset = release.assets.find((a) => a.name.endsWith(`-${arch}.zip`));
    if (asset) el.href = asset.browser_download_url;
  }
  for (const el of document.querySelectorAll<HTMLElement>('[data-version]')) {
    el.textContent = version;
  }
}
