import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { Cadastro } from '@/pages/Cadastro';

describe('Cadastro', () => {
  it('mostra os dois planos (Normal e Pro)', () => {
    render(
      <MemoryRouter>
        <Cadastro />
      </MemoryRouter>,
    );
    expect(screen.getByText(/crie sua conta/i)).toBeInTheDocument();
    expect(screen.getByText('Normal')).toBeInTheDocument();
    expect(screen.getByText('Pro')).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /começar grátis/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /experimentar 7 dias grátis/i })).toBeInTheDocument();
  });
});
