import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { Automacoes } from '@/pages/Automacoes';

describe('Automações', () => {
  it('mostra placeholder "Em breve"', () => {
    render(
      <MemoryRouter>
        <Automacoes />
      </MemoryRouter>,
    );

    expect(screen.getByText('Automações')).toBeInTheDocument();
    expect(screen.getByText('Em breve')).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /criar automação/i })).toBeDisabled();
  });
});
