import { useEffect } from 'react';
import { RouterProvider } from 'react-router-dom';
import { router } from './router';
import { useTheme } from '@/hooks/useTheme';

export function App() {
  const { applyTheme } = useTheme();

  useEffect(() => {
    applyTheme();
  }, [applyTheme]);

  return <RouterProvider router={router} />;
}
