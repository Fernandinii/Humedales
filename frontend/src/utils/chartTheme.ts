export interface ChartPalette {
  axis: string
  splitLine: string
  faint: string
  tooltipBackground: string
  tooltipBorder: string
  tooltipText: string
  label: string
  track: string
}

export function getChartPalette(isDark: boolean): ChartPalette {
  if (isDark) {
    return {
      axis: '#94a3b8',
      splitLine: 'rgba(30, 41, 59, 0.75)',
      faint: '#1e293b',
      tooltipBackground: '#0f172a',
      tooltipBorder: '#1e293b',
      tooltipText: '#f8fafc',
      label: '#cbd5e1',
      track: '#1e293b',
    }
  }

  return {
    axis: '#64748b',
    splitLine: 'rgba(203, 213, 225, 0.75)',
    faint: '#e2e8f0',
    tooltipBackground: '#ffffff',
    tooltipBorder: '#cbd5e1',
    tooltipText: '#0f172a',
    label: '#334155',
    track: '#e2e8f0',
  }
}

export const PARAM_COLORS = {
  ph: '#2563eb',
  temperatura: '#0ea5e9',
  turbidez: '#2563eb',
  tds: '#0ea5e9',
  conductividad: '#38bdf8',
} as const

export const STATE_COLORS = {
  optimal: '#10b981',
  warning: '#f59e0b',
  danger: '#ef4444',
  neutral: '#64748b',
} as const
