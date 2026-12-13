/**
 * Tipos da tela de Solo (tela 06).
 *
 * Corresponde ao mock `src/mock/soil.json` e aos endpoints:
 *   GET /soil/current
 *   GET /soil/humidity?period=dia|semana|mes|ano
 */

import type { Period } from './dashboard';

export interface SoilCurrent {
  humidityPct: number;
  tempC: number;
  ph: number;
  nutrients: 'Baixo' | 'Médio' | 'Alto';
}

export interface SoilHumidityPoint {
  label: string;
  humidity: number;
}

export interface SoilType {
  name: 'Arenoso' | 'Franco' | 'Argiloso';
  position: number; // 0–100 (posição num slider Arenoso ↔ Argiloso)
  description: string;
}

export type SoilRecommendationStatus = 'ideal' | 'warning' | 'critical';

export interface SoilRecommendation {
  status: SoilRecommendationStatus;
  title: string;
  text: string;
}

export type SoilHumidityByPeriod = Record<Period, SoilHumidityPoint[]>;

export interface SoilData {
  current: SoilCurrent;
  humidity: SoilHumidityByPeriod;
  soilType: SoilType;
  recommendation: SoilRecommendation;
}
