export interface DocsNavItem {
  slug: string;
  titleEn: string;
  titleJa: string;
  descEn: string;
  descJa: string;
  group: 'start' | 'guides' | 'reference';
}

export const DOCS_GROUPS = [
  { id: 'start', labelEn: 'Get Started', labelJa: 'はじめに' },
  { id: 'guides', labelEn: 'Guides', labelJa: 'ガイド' },
  { id: 'reference', labelEn: 'Trust & Support', labelJa: 'セキュリティ・サポート' },
] as const;

export const DOCS_ITEMS: readonly DocsNavItem[] = [
  {
    slug: 'getting-started',
    titleEn: 'Quick Start',
    titleJa: 'クイックスタート',
    descEn: 'Install the Mac app or Bridge CLI and connect your phone in two minutes.',
    descJa: 'Mac アプリまたは Bridge CLI を導入し、2 分でスマホと接続する手順。',
    group: 'start',
  },
  {
    slug: 'agents',
    titleEn: 'Agents Setup',
    titleJa: 'エージェント別設定',
    descEn: 'Configure Codex, Claude (API key, Bedrock, Vertex, or opt-in OAuth), and Antigravity (agy).',
    descJa: 'Codex・Claude（API キー / Bedrock / Vertex / 明示的 OAuth）・Antigravity（agy）の設定。',
    group: 'start',
  },
  {
    slug: 'remote-access',
    titleEn: 'Remote Access & Always-On',
    titleJa: '外出先からの接続・常時稼働',
    descEn: 'Connect securely away from home with Tailscale, SSH management, and Mac sleep settings.',
    descJa: 'Tailscale による安全な外出先接続、SSH 管理、Mac のスリープ・常時起動設定。',
    group: 'guides',
  },
  {
    slug: 'features-guide',
    titleEn: 'Workflow & Features',
    titleJa: '使いこなしガイド',
    descEn: 'One-tap approvals, Git diff line comments, worktrees, GitHub Issues/PRs, and offline queueing.',
    descJa: 'ワンタップ承認、Git 差分レビュー・worktree、GitHub Issues/PRs、オフラインキューの活用法。',
    group: 'guides',
  },
  {
    slug: 'security',
    titleEn: 'Security & macOS Permissions',
    titleJa: '仕組み・セキュリティ・macOS 権限',
    descEn: 'How self-hosted Bridge works, API key auth, allowed directories, and why macOS asks for permissions.',
    descJa: 'セルフホスト構成、API キー認証、ディレクトリ制限、macOS の各権限が必要な理由。',
    group: 'reference',
  },
  {
    slug: 'troubleshooting',
    titleEn: 'Troubleshooting & FAQ',
    titleJa: 'トラブルシューティング',
    descEn: 'Resolve connection issues, Claude OAuth expiry, Node.js version errors, and Bridge updates.',
    descJa: '接続できないとき、Claude 認証エラー、Node.js バージョン不足、Bridge 更新の解決策。',
    group: 'reference',
  },
];
