import { useCallback, useEffect } from 'react';
import { useThemeStore } from '@/stores/themeStore';

export function useTheme() {
  const theme = useThemeStore((s) => s.theme);
  const toggle = useThemeStore((s) => s.toggle);
  const setTheme = useThemeStore((s) => s.setTheme);

  const applyTheme = useCallback(() => {
    if (typeof document === 'undefined') return;
    document.documentElement.setAttribute('data-theme', theme);
  }, [theme]);

  useEffect(() => {
    applyTheme();
  }, [applyTheme]);

  return { theme, toggle, setTheme, applyTheme };
}
