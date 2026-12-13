/**
 * Tipos da tela de Energia Solar (tela 04).
 *
 * Corresponde ao mock `src/mock/solar.json` e aos endpoints:
 *   GET /solar/metrics       -> SolarKpis
 *   GET /solar/generation    -> SolarGenerationPoint[]
 *   GET /solar/distribution  -> SolarDistribution
 *   GET /solar/history       -> SolarHistoryPoint[]
 */

import type { Period } from './dashboard';

export interface SolarKpis {
  generatingNowKw: number;
  todayKwh: number;
  monthKwh: number;
  autonomyPct: number;
}

export interface SolarGenerationPoint {
  label: string;
  geracao: number;
  consumo: number;
}

export interface SolarDistribution {
  selfConsumptionPct: number;
  exportedPct: number;
}

export interface SolarHistoryPoint {
  day: string;
  kwh: number;
}

export interface SolarEconomy {
  valueBRL: number;
  changePct: number;
}

export type SolarSeriesByPeriod = Record<Period, SolarGenerationPoint[]>;

export interface SolarData {
  kpis: SolarKpis;
  generation: SolarSeriesByPeriod;
  distribution: SolarDistribution;
  history: SolarHistoryPoint[];
  economy: SolarEconomy;
}
