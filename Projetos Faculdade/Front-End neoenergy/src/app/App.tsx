import { useEffect } from 'react';
import { RouterProvider } from 'react-router-dom';
import { Toaster } from 'sonner';
import { router } from './router';
import { useTheme } from '@/hooks/useTheme';

export function App() {
  const { theme, applyTheme } = useTheme();

  useEffect(() => {
    applyTheme();
  }, [applyTheme]);

  return (
    <>
      <RouterProvider router={router} />
      <Toaster
        position="bottom-right"
        theme={theme === 'dark' ? 'dark' : 'light'}
        richColors
        closeButton
      />
    </>
  );
}
