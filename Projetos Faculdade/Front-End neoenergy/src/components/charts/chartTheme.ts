/**
 * Tokens compartilhados pelos wrappers do Recharts. Mantém todos os charts
 * sob o mesmo padrão visual e facilita o tweak entre dark/light (basta editar
 * `tokens.css` — as cores aqui são `var(--…)`).
 */

export const CHART_COLORS = {
  accent: 'var(--accent)',
  accentHover: 'var(--accent-hover)',
  accentSoft: 'var(--accent-soft)',
  info: 'var(--info)',
  warning: 'var(--warning)',
  success: 'var(--success)',
  danger: 'var(--danger)',
  textMuted: 'var(--text-muted)',
  textSubtle: 'var(--text-subtle)',
  textPrimary: 'var(--text-primary)',
  border: 'var(--border)',
  bgSurface: 'var(--bg-surface)',
  bgElevated: 'var(--bg-elevated)',
} as const;

export const AXIS_PROPS = {
  stroke: CHART_COLORS.textSubtle,
  tick: { fill: 'var(--text-muted)', fontSize: 11 },
  tickLine: false,
  axisLine: false,
} as const;

export const TOOLTIP_STYLE = {
  contentStyle: {
    background: 'var(--bg-surface)',
    border: '1px solid var(--border-strong)',
    borderRadius: 8,
    fontSize: 12,
    color: 'var(--text-primary)',
    boxShadow: '0 8px 24px -12px rgba(0,0,0,0.4)',
  },
  cursor: { fill: 'var(--accent-soft)' },
  labelStyle: { color: 'var(--text-muted)', marginBottom: 4 },
  itemStyle: { color: 'var(--text-primary)' },
} as const;
