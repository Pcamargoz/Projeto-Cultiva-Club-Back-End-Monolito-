import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { Historico } from '@/pages/Historico';

describe('Histórico', () => {
  it('renderiza título, tabs e ao menos um evento', () => {
    render(
      <MemoryRouter>
        <Historico />
      </MemoryRouter>,
    );

    expect(screen.getByText('Histórico')).toBeInTheDocument();
    expect(screen.getByRole('tab', { name: 'Resumo' })).toBeInTheDocument();
    expect(screen.getByRole('tab', { name: 'Eventos' })).toBeInTheDocument();
    expect(screen.getByRole('tab', { name: 'Alertas' })).toBeInTheDocument();
    expect(screen.getByText('Energia Solar')).toBeInTheDocument();
  });
});
