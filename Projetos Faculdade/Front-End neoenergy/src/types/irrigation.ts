/**
 * Tipos da tela de Irrigação (tela 05).
 *
 * Corresponde ao mock `src/mock/irrigation.json` e aos endpoints:
 *   GET /irrigation/summary
 *   POST /irrigation/zones/{id}/toggle
 */

export interface IrrigationNext {
  label: string;
  durationMin: number;
}

export interface IrrigationSystem {
  valvesActive: string;
  pressureBar: number;
}

export interface IrrigationZone {
  id: string;
  name: string;
  time: string;
  days: string;
  active: boolean;
}

export interface IrrigationHistoryPoint {
  day: string;
  liters: number;
}

export interface IrrigationSaving {
  litersSaved: number;
  changePct: number;
}

export interface IrrigationData {
  next: IrrigationNext;
  system: IrrigationSystem;
  zones: IrrigationZone[];
  history: IrrigationHistoryPoint[];
  saving: IrrigationSaving;
}
