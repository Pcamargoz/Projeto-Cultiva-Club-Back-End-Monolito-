import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { Irrigacao } from '@/pages/Irrigacao';

describe('Irrigacao', () => {
  it('renderiza título e seções principais (dados inline)', () => {
    render(
      <MemoryRouter>
        <Irrigacao />
      </MemoryRouter>,
    );

    expect(screen.getAllByText('Irrigação').length).toBeGreaterThan(0);
    expect(screen.getAllByText('Próxima Rega').length).toBeGreaterThan(0);
    expect(screen.getByText('Status do Sistema')).toBeInTheDocument();
    expect(screen.getByText('Programação')).toBeInTheDocument();
    expect(screen.getByText('Economia de Água')).toBeInTheDocument();
  });
});
