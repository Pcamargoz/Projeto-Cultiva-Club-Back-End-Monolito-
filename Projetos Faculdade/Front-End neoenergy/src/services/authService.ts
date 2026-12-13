/**
 * authService — mock atual, contrato esperado do backend documentado abaixo.
 *
 * Endpoints reais (a serem expostos pelo backend):
 *   POST /auth/login    body { email, password }              -> { token, user }
 *   POST /auth/register body { name, email, password }        -> { token, user }
 *   POST /auth/logout                                          -> 204
 *
 * `token` é um JWT; `user` segue o tipo `AuthUser`.
 */

import type { AuthUser } from '@/stores/authStore';

export interface AuthResponse {
  token: string;
  user: AuthUser;
}

export interface RegisterPayload {
  name: string;
  email: string;
  password: string;
}

const MOCK_DELAY_MS = 300;

const delay = (ms: number) => new Promise<void>((r) => setTimeout(r, ms));

export const authService = {
  async login(email: string, password: string): Promise<AuthResponse> {
    await delay(MOCK_DELAY_MS);
    if (!email.trim() || !password.trim()) {
      throw new Error('Email e senha são obrigatórios.');
    }
    return {
      token: `mock-jwt-${Date.now()}`,
      user: {
        id: 'mock-user-1',
        email,
        name: email.split('@')[0] ?? 'Usuário',
      },
    };
  },

  async register({ name, email, password }: RegisterPayload): Promise<AuthResponse> {
    await delay(MOCK_DELAY_MS);
    if (!name.trim() || !email.trim() || !password.trim()) {
      throw new Error('Nome, email e senha são obrigatórios.');
    }
    return {
      token: `mock-jwt-${Date.now()}`,
      user: { id: 'mock-user-1', email, name },
    };
  },

  async logout(): Promise<void> {
    await delay(MOCK_DELAY_MS);
  },
};
