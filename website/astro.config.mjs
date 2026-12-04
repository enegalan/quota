// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import tailwindcss from '@tailwindcss/vite';

// Where the site is served. Defaults to the domain root (Cloudflare).
// GitHub Pages serves it under /quota: its workflow sets BASE_PATH=/quota.
//   SITE_URL   public origin, used for canonical and Open Graph URLs
//   BASE_PATH  path prefix, '/' unless the site lives in a subfolder
const site = process.env.SITE_URL || 'https://enegalan.github.io';
const base = process.env.BASE_PATH || '/';
export default defineConfig({
  site,
  base,
  trailingSlash: 'ignore',
  integrations: [
    starlight({
      title: 'Quota Docs',
      description: 'Documentation for Quota, the macOS menu bar app that paces your AI quota to the day.',
      logo: { src: './src/assets/hourglass.png', alt: 'Quota' },
      favicon: '/favicon.png',
      customCss: ['./src/styles/docs.css'],
      // Same header, palette and dark-only look as the landing page.
      components: {
        Header: './src/components/docs/Header.astro',
        ThemeProvider: './src/components/docs/ThemeProvider.astro',
        ThemeSelect: './src/components/docs/ThemeSelect.astro',
      },
      // English only for now. To add a language, add it here and translate
      // src/content/docs/docs/** into src/content/docs/<lang>/docs/**.
      defaultLocale: 'root',
      locales: { root: { label: 'English', lang: 'en' } },
      editLink: { baseUrl: 'https://github.com/enegalan/quota/edit/main/website/' },
      lastUpdated: false,
      sidebar: [
        {
          label: 'Start here',
          items: [
            { label: 'Introduction', slug: 'docs' },
            { slug: 'docs/getting-started/installation' },
            { slug: 'docs/getting-started/first-quota' },
          ],
        },
        { label: 'Concepts', items: [{ autogenerate: { directory: 'docs/concepts' } }] },
        { label: 'Using Quota', items: [{ autogenerate: { directory: 'docs/guides' } }] },
        { label: 'Integrations', items: [{ autogenerate: { directory: 'docs/integrations' } }] },
        { label: 'Help', items: [{ autogenerate: { directory: 'docs/help' } }] },
        { label: 'Developers', items: [{ autogenerate: { directory: 'docs/developers' } }] },
      ],
    }),
  ],
  vite: { plugins: [tailwindcss()] },
});
