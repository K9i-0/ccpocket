import fs from 'node:fs';
import path from 'node:path';

export interface ChangelogSection {
  kind: 'Added' | 'Changed' | 'Fixed' | 'Security' | 'Removed' | 'Other';
  heading: string;
  items: string[];
}

export interface ChangelogRelease {
  version: string;
  date: string;
  sections: ChangelogSection[];
}

const KNOWN_KINDS = new Set([
  'Added',
  'Changed',
  'Fixed',
  'Security',
  'Removed',
]);

export function parseChangelog(
  markdown: string,
  limit = 35,
): ChangelogRelease[] {
  const releases: ChangelogRelease[] = [];
  let currentRelease: ChangelogRelease | null = null;
  let currentSection: ChangelogSection | null = null;

  for (const rawLine of markdown.split(/\r?\n/)) {
    const line = rawLine.trim();

    const releaseMatch = line.match(
      /^## \[([^\]]+)\](?:\s*-\s*(\d{4}-\d{2}-\d{2}))?/,
    );
    if (releaseMatch) {
      const version = releaseMatch[1].trim();
      if (version.toLowerCase() === 'unreleased') {
        currentRelease = null;
        currentSection = null;
        continue;
      }
      if (releases.length >= limit) {
        break;
      }
      currentRelease = {
        version,
        date: releaseMatch[2] ?? '',
        sections: [],
      };
      releases.push(currentRelease);
      currentSection = null;
      continue;
    }

    if (!currentRelease) continue;

    const sectionMatch = line.match(/^###\s+(.+)/);
    if (sectionMatch) {
      const heading = sectionMatch[1].trim();
      const kind = KNOWN_KINDS.has(heading)
        ? (heading as ChangelogSection['kind'])
        : 'Other';
      currentSection = { kind, heading, items: [] };
      currentRelease.sections.push(currentSection);
      continue;
    }

    const bulletMatch = line.match(/^-\s+(.+)/);
    if (bulletMatch) {
      if (!currentSection) {
        currentSection = { kind: 'Other', heading: 'Notes', items: [] };
        currentRelease.sections.push(currentSection);
      }
      currentSection.items.push(bulletMatch[1].trim());
    }
  }

  return releases.filter((r) => r.sections.some((s) => s.items.length > 0));
}

function escapeHtml(text: string): string {
  return text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');
}

export function renderInlineMarkdown(text: string): string {
  // Split around inline code spans first so code content is never altered.
  const parts = text.split(/(`[^`]+`)/g);
  return parts
    .map((part) => {
      if (part.startsWith('`') && part.endsWith('`') && part.length >= 2) {
        return `<code>${escapeHtml(part.slice(1, -1))}</code>`;
      }
      let safe = escapeHtml(part);
      safe = safe.replace(
        /\[([^\]]+)\]\((https?:\/\/[^\s)]+)\)/g,
        '<a href="$2" target="_blank" rel="noopener noreferrer">$1</a>',
      );
      safe = safe.replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>');
      return safe;
    })
    .join('');
}

export function loadRepoChangelog(limit = 35): ChangelogRelease[] {
  const candidates = [
    path.resolve(process.cwd(), '../CHANGELOG.md'),
    path.resolve(process.cwd(), 'CHANGELOG.md'),
  ];
  for (const candidate of candidates) {
    if (fs.existsSync(candidate)) {
      return parseChangelog(fs.readFileSync(candidate, 'utf8'), limit);
    }
  }
  return [];
}
