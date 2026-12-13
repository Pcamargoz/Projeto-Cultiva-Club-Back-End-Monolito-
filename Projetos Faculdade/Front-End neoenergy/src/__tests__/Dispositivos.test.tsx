import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { Dispositivos } from '@/pages/Dispositivos';

describe('Dispositivos', () => {
  it('renderiza título e ao menos um dispositivo', () => {
    render(
      <MemoryRouter>
        <Dispositivos />
      </MemoryRouter>,
    );

    expect(screen.getByText('Dispositivos')).toBeInTheDocument();
    expect(
      screen.getByText('Gerencie todos os dispositivos da sua casa'),
    ).toBeInTheDocument();
    expect(screen.getByText('Inversor Solar')).toBeInTheDocument();
    expect(screen.getByText('SunGrow 5kW')).toBeInTheDocument();
  });
});
