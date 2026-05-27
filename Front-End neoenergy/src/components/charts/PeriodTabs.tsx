import { Tabs } from '@/components/ui/Tabs';
import type { Period } from '@/types';

const ITEMS: { id: Period; label: string }[] = [
  { id: 'dia', label: 'Dia' },
  { id: 'semana', label: 'Semana' },
  { id: 'mes', label: 'Mês' },
  { id: 'ano', label: 'Ano' },
];

export interface PeriodTabsProps {
  value: Period;
  onChange: (p: Period) => void;
  className?: string;
}

export function PeriodTabs({ value, onChange, className }: PeriodTabsProps) {
  return (
    <Tabs
      items={ITEMS}
      value={value}
      onChange={(id) => onChange(id as Period)}
      variant="pills"
      size="sm"
      className={className}
    />
  );
}
