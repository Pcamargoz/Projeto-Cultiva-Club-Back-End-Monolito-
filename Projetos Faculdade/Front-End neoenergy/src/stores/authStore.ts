import { create } from 'zustand';
import { persist } from 'zustand/middleware';

export interface AuthUser {
  id: string;
  email: string;
  name: string;
}

interface AuthState {
  user: AuthUser | null;
  token: string | null;
  login: (email: string, password: string) => Promise<void>;
  register: (name: string, email: string, password: string) => Promise<void>;
  logout: () => void;
}

/**
 * Store de autenticação.
 *
 * Implementação atual é MOCK: aceita qualquer email/senha não-vazios,
 * gera token `mock-jwt-<timestamp>` e persiste em localStorage.
 *
 * Para trocar pelo backend real, basta substituir o corpo de `login`/`register`
 * por chamadas ao `authService` (que por sua vez chamará o http real).
 */
export const useAuthStore = create<AuthState>()(
  persist(
    (set) => ({
      user: null,
      token: null,
      login: async (email, password) => {
        if (!email.trim() || !password.trim()) {
          throw new Error('Email e senha são obrigatórios.');
        }
        await new Promise((r) => setTimeout(r, 300));
        const token = `mock-jwt-${Date.now()}`;
        const user: AuthUser = {
          id: 'mock-user-1',
          email,
          name: email.split('@')[0] ?? 'Usuário',
        };
        set({ user, token });
      },
      register: async (name, email, password) => {
        if (!name.trim() || !email.trim() || !password.trim()) {
          throw new Error('Nome, email e senha são obrigatórios.');
        }
        await new Promise((r) => setTimeout(r, 300));
        const token = `mock-jwt-${Date.now()}`;
        const user: AuthUser = { id: 'mock-user-1', email, name };
        set({ user, token });
      },
      logout: () => set({ user: null, token: null }),
    }),
    {
      name: 'neoenergy.auth',
      partialize: (state) => ({ user: state.user, token: state.token }),
    },
  ),
);
