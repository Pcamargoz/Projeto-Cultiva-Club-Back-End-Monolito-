import { createBrowserRouter, Navigate } from 'react-router-dom';
import { Landing } from '@/pages/Landing';
import { Login } from '@/pages/Login';
import { Cadastro } from '@/pages/Cadastro';
import { Kitchensink } from '@/pages/_Kitchensink';
import { Dashboard } from '@/pages/Dashboard';
import { EnergiaSolar } from '@/pages/EnergiaSolar';
import { Irrigacao } from '@/pages/Irrigacao';
import { Solo } from '@/pages/Solo';
import { Dispositivos } from '@/pages/Dispositivos';
import { Historico } from '@/pages/Historico';
import { Automacoes } from '@/pages/Automacoes';
import { Configuracoes } from '@/pages/Configuracoes';
import { RequireAuth } from './RequireAuth';
import { AppShell } from '@/components/layout/AppShell';

/**
 * Router principal.
 *
 * Rotas autenticadas em `/app/*` ficam dentro do `<AppShell>` (Sidebar + Topbar).
 */
export const router = createBrowserRouter([
  { path: '/', element: <Landing /> },
  { path: '/login', element: <Login /> },
  { path: '/cadastro', element: <Cadastro /> },
  { path: '/_kitchensink', element: <Kitchensink /> },
  {
    path: '/app',
    element: <RequireAuth />,
    children: [
      {
        element: <AppShell />,
        children: [
          { index: true, element: <Navigate to="/app/dashboard" replace /> },
          { path: 'dashboard', element: <Dashboard /> },
          { path: 'solar', element: <EnergiaSolar /> },
          { path: 'irrigacao', element: <Irrigacao /> },
          { path: 'solo', element: <Solo /> },
          { path: 'dispositivos', element: <Dispositivos /> },
          { path: 'historico', element: <Historico /> },
          { path: 'automacoes', element: <Automacoes /> },
          { path: 'configuracoes', element: <Configuracoes /> },
        ],
      },
    ],
  },
  { path: '*', element: <Navigate to="/" replace /> },
]);
