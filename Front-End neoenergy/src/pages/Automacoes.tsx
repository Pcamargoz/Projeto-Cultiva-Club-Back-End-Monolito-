import { Zap } from 'lucide-react';
import { PageHeader } from '@/components/layout/PageHeader';
import { Card, CardContent } from '@/components/ui/Card';
import { Button } from '@/components/ui/Button';

export function Automacoes() {
  return (
    <>
      <PageHeader
        title="Automações"
        subtitle="Crie automações inteligentes para sua casa"
      />

      <Card>
        <CardContent className="py-16 flex flex-col items-center text-center">
          <div className="inline-flex h-16 w-16 items-center justify-center rounded-full bg-accent-soft text-accent">
            <Zap size={28} />
          </div>
          <h2 className="mt-4 text-xl font-semibold tracking-display text-text-primary">
            Em breve
          </h2>
          <p className="mt-2 max-w-md text-sm text-text-muted">
            Automações estarão disponíveis em breve. Fique de olho! Em breve você poderá
            criar regras como “se o solo estiver seco, ligar a irrigação” em poucos
            cliques.
          </p>
          <Button className="mt-6" variant="primary" disabled>
            Criar automação
          </Button>
        </CardContent>
      </Card>
    </>
  );
}
