import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { Solo } from '@/pages/Solo';

describe('Solo', () => {
  it('renderiza título e KPIs após carregar', async () => {
    render(
      <MemoryRouter>
        <Solo />
      </MemoryRouter>,
    );

    expect(screen.getByText('Solo do Jardim')).toBeInTheDocument();
    expect(await screen.findByText('Umidade', {}, { timeout: 2000 })).toBeInTheDocument();
    expect(await screen.findByText('Temperatura')).toBeInTheDocument();
    expect(await screen.findByText('pH')).toBeInTheDocument();
  });
});
