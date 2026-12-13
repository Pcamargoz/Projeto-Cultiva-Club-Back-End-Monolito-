import { useNavigate } from 'react-router-dom';
import { Construction, LogOut } from 'lucide-react';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';
import { Logo } from '@/components/Logo';
import { ThemeToggle } from '@/components/ThemeToggle';
import { useAuth } from '@/hooks/useAuth';

/**
 * Placeholder do Dashboard usado pelo Agent 1 para validar o fluxo de auth.
 * Será substituído pelo `<Dashboard>` real (tela 03) que o Agent 2 vai entregar,
 * dentro do `<AppShell>` (Sidebar + Topbar).
 */
export function DashboardPlaceholder() {
  const navigate = useNavigate();
  const { user, logout } = useAuth();

  function handleLogout() {
    logout();
    navigate('/login', { replace: true });
  }

  return (
    <div className="min-h-screen flex flex-col bg-bg-primary">
      <header className="h-16 border-b border-border flex items-center justify-between px-6">
        <Logo />
        <div className="flex items-center gap-3">
          <span className="text-xs text-text-muted hidden sm:inline">
            Olá, <span className="text-text-primary">{user?.name ?? 'visitante'}</span>!
          </span>
          <ThemeToggle />
          <Button variant="secondary" size="sm" leftIcon={<LogOut size={14} />} onClick={handleLogout}>
            Sair
          </Button>
        </div>
      </header>

      <main className="flex-1 flex items-center justify-center px-6 py-12">
        <Card className="max-w-md w-full text-center">
          <CardContent className="p-8 flex flex-col items-center gap-4">
            <span className="inline-flex h-14 w-14 items-center justify-center rounded-full bg-accent-soft text-accent">
              <Construction size={26} />
            </span>
            <h1 className="text-xl font-semibold tracking-display">Em construção</h1>
            <p className="text-sm text-text-muted">
              O Dashboard real ainda está sendo construído pelos próximos agentes. Você está
              autenticado — o fluxo de auth está funcionando.
            </p>
            <p className="text-xs text-text-subtle">
              Em breve: visão geral, energia solar, irrigação, solo, dispositivos, histórico,
              automações e configurações.
            </p>
          </CardContent>
        </Card>
      </main>
    </div>
  );
}
