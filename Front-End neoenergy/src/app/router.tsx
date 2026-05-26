import { createBrowserRouter, Navigate } from 'react-router-dom';
import { Landing } from '@/pages/Landing';
import { Login } from '@/pages/Login';
import { Cadastro } from '@/pages/Cadastro';
import { Kitchensink } from '@/pages/_Kitchensink';
import { DashboardPlaceholder } from '@/pages/DashboardPlaceholder';
import { RequireAuth } from './RequireAuth';

/**
 * Router principal.
 *
 * TODO (Agent 2 + Agent 3) — rotas autenticadas adicionais dentro de `/app/*`,
 * todas envolvidas pelo `<AppShell>` (a ser criado pelo Agent 2):
 *
 *   /app/dashboard      Dashboard (tela 03)      [Agent 2]
 *   /app/solar          Energia Solar (tela 04)  [Agent 2]
 *   /app/irrigacao      Irrigação (tela 05)      [Agent 2]
 *   /app/solo           Solo (tela 06)           [Agent 2]
 *   /app/dispositivos   Dispositivos (tela 07)   [Agent 3]
 *   /app/historico      Histórico (tela 08)      [Agent 3]
 *   /app/automacoes     Automações (placeholder) [Agent 3]
 *   /app/configuracoes  Configurações (tela 09)  [Agent 3]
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
      { index: true, element: <Navigate to="/app/dashboard" replace /> },
      { path: 'dashboard', element: <DashboardPlaceholder /> },
    ],
  },
  { path: '*', element: <Navigate to="/" replace /> },
]);
