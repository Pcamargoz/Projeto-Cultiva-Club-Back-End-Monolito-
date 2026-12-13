/**
 * Tipos do Dashboard (tela 03 — Visão Geral).
 *
 * Corresponde ao mock `src/mock/dashboard.json` e ao endpoint
 * esperado `GET /dashboard/summary`.
 */

export type Period = 'dia' | 'semana' | 'mes' | 'ano';

export interface DashboardSolar {
  generatingKw: number;
  todayKwh: number;
  autonomyPct: number;
  sparkline: number[];
}

export interface DashboardConsumption {
  currentKw: number;
  todayKwh: number;
  efficiencyPct: number;
  sparkline: number[];
}

export interface DashboardSoil {
  status: string;
  humidityPct: number;
  tempC: number;
}

export interface DashboardIrrigation {
  status: string;
  nextLabel: string;
}

export interface DashboardWeekPoint {
  day: string;
  generation: number;
  consumption: number;
  economy: number;
}

export interface DashboardDeviceSummary {
  id: string;
  name: string;
  status: 'online' | 'offline' | 'alert';
  detail: string;
}

export interface DashboardEconomy {
  valueBRL: number;
  changePct: number;
}

export interface DashboardData {
  solar: DashboardSolar;
  consumption: DashboardConsumption;
  soil: DashboardSoil;
  irrigation: DashboardIrrigation;
  weekSummary: DashboardWeekPoint[];
  devices: DashboardDeviceSummary[];
  economy: DashboardEconomy;
}
