// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import tailwindcss from '@tailwindcss/vite';

// GitHub Pages project site: https://enegalan.github.io/quota/
// If a custom domain is configured later, set `site` to it and `base` to '/'.
export default defineConfig({
  site: 'https://enegalan.github.io',
  base: '/quota',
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
