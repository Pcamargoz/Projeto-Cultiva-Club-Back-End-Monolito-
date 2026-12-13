import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { EnergiaSolar } from '@/pages/EnergiaSolar';

describe('EnergiaSolar', () => {
  it('renderiza título e KPIs após carregar', async () => {
    render(
      <MemoryRouter>
        <EnergiaSolar />
      </MemoryRouter>,
    );

    // título da página (pode haver outra ocorrência em badges/legends)
    expect(screen.getAllByText('Energia Solar').length).toBeGreaterThan(0);
    const kpis = await screen.findAllByText('Gerando agora', {}, { timeout: 2000 });
    expect(kpis.length).toBeGreaterThan(0);
    expect(screen.getAllByText('Autonomia').length).toBeGreaterThan(0);
  });
});
