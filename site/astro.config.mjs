import { defineConfig } from 'astro/config';

export default defineConfig({
  site: 'https://ccpocket.k9i.app',
  output: 'static',
  trailingSlash: 'ignore',
  markdown: {
    shikiConfig: {
      theme: 'github-dark-default',
      wrap: false,
    },
  },
});
