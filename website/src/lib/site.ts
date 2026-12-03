/**
 * Facts about the site that more than one page needs.
 *
 * Words live in `src/i18n/messages/`. Decisions the maintainer has not made yet are in
 * `pending` there, so they are visible in one place instead of being implied by omission.
 */
export const SITE = {
  name: "Quota",
  origin: "https://enegalan.github.io",
  repoUrl: "https://github.com/enegalan/quota",
  releasesUrl: "https://github.com/enegalan/quota/releases",
  latestReleaseUrl: "https://github.com/enegalan/quota/releases/latest",
  issuesUrl: "https://github.com/enegalan/quota/issues",
  contributingUrl: "https://github.com/enegalan/quota/blob/main/DEVELOPMENT.md",
} as const;

/** Absolute URL path under the configured base (`/quota`). */
export function href(path = "/"): string {
  const base = import.meta.env.BASE_URL.replace(/\/+$/, "");
  return `${base}${path.startsWith("/") ? path : `/${path}`}`;
}

/** Absolute canonical URL for a site path. */
export function canonical(path = "/"): string {
  return `${SITE.origin}${href(path)}`;
}

/** Name of the release asset for an architecture, as release.yml names it. */
export function assetName(version: string, arch: "arm64" | "x86_64"): string {
  return `Quota-${version}-${arch}.zip`;
}

/** Direct download URL of a given release asset. */
export function assetUrl(version: string, arch: "arm64" | "x86_64"): string {
  return `${SITE.releasesUrl}/download/v${version}/${assetName(version, arch)}`;
}
