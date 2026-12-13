import { useEffect } from 'react';
import { Outlet, useLocation } from 'react-router-dom';
import { Sidebar } from './Sidebar';
import { Topbar } from './Topbar';
import { useUIStore } from '@/stores/uiStore';
import { cn } from '@/lib/cn';

/**
 * Shell autenticado: Sidebar fixa (240px em desktop, drawer em mobile)
 * + coluna principal com Topbar + Outlet da rota.
 *
 * O estado `sidebarOpen` controla o drawer mobile via `uiStore`.
 */
export function AppShell() {
  const sidebarOpen = useUIStore((s) => s.sidebarOpen);
  const setSidebarOpen = useUIStore((s) => s.setSidebarOpen);
  const { pathname } = useLocation();

  // Fecha o drawer mobile ao trocar de rota
  useEffect(() => {
    setSidebarOpen(false);
  }, [pathname, setSidebarOpen]);

  return (
    <div className="min-h-screen bg-bg-primary text-text-primary">
      {/* Backdrop mobile */}
      <div
        onClick={() => setSidebarOpen(false)}
        className={cn(
          'fixed inset-0 z-40 bg-black/50 lg:hidden transition-opacity',
          sidebarOpen ? 'opacity-100 pointer-events-auto' : 'opacity-0 pointer-events-none',
        )}
        aria-hidden
      />

      {/* Sidebar */}
      <aside
        className={cn(
          'fixed inset-y-0 left-0 z-50 w-[260px] bg-bg-surface border-r border-border',
          'flex flex-col transition-transform duration-200',
          'lg:translate-x-0 lg:w-[240px]',
          sidebarOpen ? 'translate-x-0' : '-translate-x-full lg:translate-x-0',
        )}
      >
        <Sidebar />
      </aside>

      {/* Main column */}
      <div className="lg:pl-[240px] flex flex-col min-h-screen">
        <Topbar />
        <main className="flex-1 px-4 sm:px-6 lg:px-8 py-6 lg:py-8 max-w-[1400px] w-full mx-auto">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
