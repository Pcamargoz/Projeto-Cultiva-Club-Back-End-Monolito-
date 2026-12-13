import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { Dashboard } from '@/pages/Dashboard';

describe('Dashboard', () => {
  it('renderiza título e KPIs (dados inline, sem loading)', () => {
    render(
      <MemoryRouter>
        <Dashboard />
      </MemoryRouter>,
    );

    expect(screen.getByText('Visão Geral')).toBeInTheDocument();
    expect(screen.getByText('Energia Solar')).toBeInTheDocument();
    expect(screen.getByText('Consumo da Casa')).toBeInTheDocument();
    expect(screen.getByText('Solo do Jardim')).toBeInTheDocument();
  });
});
