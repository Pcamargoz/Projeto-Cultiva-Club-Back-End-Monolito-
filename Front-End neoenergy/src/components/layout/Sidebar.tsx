import { Fragment, type ReactNode } from 'react';
import { NavLink } from 'react-router-dom';
import {
  LayoutDashboard,
  SunMedium,
  Droplets,
  Sprout,
  Cpu,
  History,
  Workflow,
  Settings,
  ChevronRight,
} from 'lucide-react';
import { Logo } from '@/components/Logo';
import { Avatar } from '@/components/ui/Avatar';
import { useAuth } from '@/hooks/useAuth';
import { useUIStore } from '@/stores/uiStore';
import { cn } from '@/lib/cn';

interface NavItem {
  to: string;
  label: string;
  icon: ReactNode;
}

const NAV: NavItem[] = [
  { to: '/app/dashboard', label: 'Visão Geral', icon: <LayoutDashboard size={18} /> },
  { to: '/app/solar', label: 'Energia Solar', icon: <SunMedium size={18} /> },
  { to: '/app/irrigacao', label: 'Irrigação', icon: <Droplets size={18} /> },
  { to: '/app/solo', label: 'Solo', icon: <Sprout size={18} /> },
  { to: '/app/dispositivos', label: 'Dispositivos', icon: <Cpu size={18} /> },
  { to: '/app/historico', label: 'Histórico', icon: <History size={18} /> },
  { to: '/app/automacoes', label: 'Automações', icon: <Workflow size={18} /> },
  { to: '/app/configuracoes', label: 'Configurações', icon: <Settings size={18} /> },
];

export function Sidebar() {
  const { user } = useAuth();
  const setSidebarOpen = useUIStore((s) => s.setSidebarOpen);

  return (
    <Fragment>
      <div className="h-16 flex items-center px-5 border-b border-border">
        <Logo />
      </div>

      <nav className="flex-1 overflow-y-auto px-3 py-4 space-y-0.5">
        {NAV.map((item) => (
          <NavLink
            key={item.to}
            to={item.to}
            onClick={() => setSidebarOpen(false)}
            className={({ isActive }) =>
              cn(
                'group flex items-center gap-3 h-10 px-3 rounded-lg text-sm font-medium',
                'border-l-[3px] transition-colors',
                isActive
                  ? 'bg-accent-soft text-text-primary border-accent'
                  : 'border-transparent text-text-muted hover:text-text-primary hover:bg-bg-elevated',
              )
            }
          >
            {({ isActive }) => (
              <>
                <span
                  className={cn(
                    'inline-flex shrink-0',
                    isActive ? 'text-accent' : 'text-text-muted group-hover:text-text-primary',
                  )}
                >
                  {item.icon}
                </span>
                <span className="truncate">{item.label}</span>
              </>
            )}
          </NavLink>
        ))}
      </nav>

      <div className="border-t border-border p-3">
        <NavLink
          to="/app/configuracoes"
          onClick={() => setSidebarOpen(false)}
          className="flex items-center gap-3 p-2 rounded-lg hover:bg-bg-elevated transition-colors"
        >
          <Avatar fallback={user?.name ?? 'NE'} />
          <div className="min-w-0 flex-1">
            <div className="text-xs text-text-muted">Olá,</div>
            <div className="text-sm font-medium text-text-primary truncate">
              {user?.name ?? 'Visitante'}!
            </div>
          </div>
          <ChevronRight size={14} className="text-text-subtle" />
        </NavLink>
      </div>
    </Fragment>
  );
}
