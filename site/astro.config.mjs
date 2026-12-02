import fs from 'node:fs';
import { defineConfig } from 'astro/config';

// The Homebrew cask name lives in one place: src/data/install.json.
// Pages read it through APP_LINKS.brewCommand; Markdown docs write
// `{{homebrewCask}}` and this Vite plugin fills it in before Astro renders
// the Markdown.
const { homebrewCask } = JSON.parse(
  fs.readFileSync(new URL('./src/data/install.json', import.meta.url), 'utf8'),
);

function installPlaceholders() {
  return {
    name: 'site-install-placeholders',
    enforce: 'pre',
    transform(code, id) {
      if (!id.split('?')[0].endsWith('.md') || !code.includes('{{homebrewCask}}')) {
        return null;
      }
      return { code: code.replaceAll('{{homebrewCask}}', homebrewCask), map: null };
    },
  };
}

export default defineConfig({
  site: 'https://sozoro.k9i.app',
  output: 'static',
  trailingSlash: 'ignore',
  vite: {
    plugins: [installPlaceholders()],
  },
  markdown: {
    shikiConfig: {
      theme: 'github-dark-default',
      wrap: false,
    },
  },
});
