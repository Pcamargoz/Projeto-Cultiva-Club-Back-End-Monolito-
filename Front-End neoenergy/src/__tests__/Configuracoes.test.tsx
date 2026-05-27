import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { Configuracoes } from '@/pages/Configuracoes';

describe('Configurações', () => {
  it('renderiza título, tabs e formulário de perfil', () => {
    render(
      <MemoryRouter>
        <Configuracoes />
      </MemoryRouter>,
    );

    expect(screen.getByText('Configurações')).toBeInTheDocument();
    expect(screen.getByRole('tab', { name: 'Perfil' })).toBeInTheDocument();
    expect(screen.getByText('Informações Pessoais')).toBeInTheDocument();
    expect(screen.getByDisplayValue('Carlos Silva')).toBeInTheDocument();
    expect(
      screen.getByRole('button', { name: /salvar alterações/i }),
    ).toBeInTheDocument();
  });
});
