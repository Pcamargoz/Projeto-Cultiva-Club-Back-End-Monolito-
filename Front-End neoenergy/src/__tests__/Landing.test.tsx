import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { Landing } from '@/pages/Landing';

describe('Landing', () => {
  it('renderiza o headline principal', () => {
    render(
      <MemoryRouter>
        <Landing />
      </MemoryRouter>,
    );
    expect(screen.getByText(/Sua casa\./i)).toBeInTheDocument();
    expect(screen.getByText(/Seu controle\./i)).toBeInTheDocument();
    expect(screen.getByRole('link', { name: /criar sua conta grátis/i })).toBeInTheDocument();
  });
});
