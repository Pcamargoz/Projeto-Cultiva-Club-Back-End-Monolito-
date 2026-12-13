import type { Config } from 'tailwindcss';

const config: Config = {
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  darkMode: ['class', '[data-theme="dark"]'],
  theme: {
    extend: {
      colors: {
        bg: {
          primary: 'var(--bg-primary)',
          surface: 'var(--bg-surface)',
          elevated: 'var(--bg-elevated)',
        },
        border: {
          DEFAULT: 'var(--border)',
          strong: 'var(--border-strong)',
        },
        accent: {
          DEFAULT: 'var(--accent)',
          hover: 'var(--accent-hover)',
          soft: 'var(--accent-soft)',
        },
        'accent-2': {
          DEFAULT: 'var(--accent-2)',
          hover: 'var(--accent-2-hover)',
          soft: 'var(--accent-2-soft)',
        },
        'on-accent': 'var(--on-accent)',
        text: {
          primary: 'var(--text-primary)',
          muted: 'var(--text-muted)',
          subtle: 'var(--text-subtle)',
        },
        success: 'var(--success)',
        warning: 'var(--warning)',
        danger: 'var(--danger)',
        info: 'var(--info)',
      },
      fontFamily: {
        sans: [
          'Inter',
          'system-ui',
          '-apple-system',
          'BlinkMacSystemFont',
          'Segoe UI',
          'Roboto',
          'sans-serif',
        ],
      },
      fontSize: {
        '2xs': ['0.6875rem', { lineHeight: '1rem' }],
        xs: ['0.75rem', { lineHeight: '1rem' }],
        sm: ['0.8125rem', { lineHeight: '1.125rem' }],
        base: ['0.875rem', { lineHeight: '1.25rem' }],
        md: ['1rem', { lineHeight: '1.5rem' }],
        lg: ['1.25rem', { lineHeight: '1.75rem' }],
        xl: ['1.75rem', { lineHeight: '2rem' }],
        '2xl': ['2.25rem', { lineHeight: '2.5rem' }],
        '3xl': ['3rem', { lineHeight: '1.1' }],
      },
      letterSpacing: {
        display: '-0.02em',
      },
      borderRadius: {
        xl: '12px',
        lg: '8px',
      },
      boxShadow: {
        'inset-sm': 'inset 0 1px 0 rgba(255,255,255,0.03)',
        glow: '0 0 0 1px var(--accent-soft), 0 8px 32px -8px var(--accent-soft)',
      },
      backgroundImage: {
        'hero-gradient':
          'radial-gradient(120% 80% at 70% 20%, rgba(0,212,255,0.18) 0%, rgba(0,212,255,0) 60%), radial-gradient(80% 60% at 20% 80%, rgba(255,216,76,0.10) 0%, rgba(0,0,0,0) 60%)',
      },
      keyframes: {
        'fade-up': {
          '0%': { opacity: '0', transform: 'translateY(8px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        },
      },
      animation: {
        'fade-up': 'fade-up 0.4s ease-out both',
      },
    },
  },
  plugins: [],
};

export default config;
