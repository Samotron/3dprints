import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

const pages = process.env.DESKSHELF_PAGES === '1';

export default defineConfig({
  site: pages ? 'https://samotron.github.io' : undefined,
  base: pages ? '/3dprints' : '/',
  integrations: [
    starlight({
      title: 'DeskShelf Workshop',
      favicon: '/favicon.png',
      description: 'OpenSCAD models and assembly previews for the two-rail DeskShelf and IKEA ENHET.',
      customCss: ['./src/workshop.css'],
      sidebar: [{ label: 'Assembly', slug: 'assembly' }, { label: 'Build plate', slug: 'build-plate' }],
    }),
  ],
});
