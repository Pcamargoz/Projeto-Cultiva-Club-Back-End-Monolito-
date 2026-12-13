import { Menu, MapPin, Sun, LogOut } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { ThemeToggle } from '@/components/ThemeToggle';
import { Button } from '@/components/ui/Button';
import { useUIStore } from '@/stores/uiStore';
import { useAuth } from '@/hooks/useAuth';

export function Topbar() {
  const toggleSidebar = useUIStore((s) => s.toggleSidebar);
  const { logout } = useAuth();
  const navigate = useNavigate();

  function handleLogout() {
    logout();
    navigate('/login', { replace: true });
  }

  return (
    <header className="h-16 border-b border-border bg-bg-primary/80 backdrop-blur-sm flex items-center justify-between px-4 sm:px-6 sticky top-0 z-30">
      <div className="flex items-center gap-3">
        <button
          type="button"
          onClick={toggleSidebar}
          aria-label="Abrir menu"
          className="lg:hidden inline-flex items-center justify-center h-9 w-9 rounded-lg border border-border text-text-muted hover:text-text-primary hover:border-border-strong transition-colors"
        >
          <Menu size={18} />
        </button>
      </div>

      <div className="flex items-center gap-2 sm:gap-4">
        <div className="hidden sm:inline-flex items-center gap-2 h-9 px-3 rounded-lg bg-bg-elevated border border-border text-xs">
          <Sun size={14} className="text-accent" />
          <span className="font-medium text-text-primary">20°C</span>
        </div>

        <div className="hidden md:inline-flex items-center gap-1.5 text-xs text-text-muted">
          <MapPin size={13} />
          <span>São Paulo, SP</span>
        </div>

        <div className="hidden md:inline-block h-4 w-px bg-border" aria-hidden />

        <div className="hidden md:block text-xs text-text-muted">
          20 de Maio, 2024 — 10:30
        </div>

        <ThemeToggle />

        <Button
          variant="secondary"
          size="sm"
          leftIcon={<LogOut size={14} />}
          onClick={handleLogout}
          className="hidden sm:inline-flex"
        >
          Sair
        </Button>
      </div>
    </header>
  );
}
