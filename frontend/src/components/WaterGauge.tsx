import type { ReactNode } from 'react'
import ReactECharts from 'echarts-for-react'
import { AlertCircle, CheckCircle2, MinusCircle } from 'lucide-react'
import { useTheme } from '../context/ThemeContext'
import { getChartPalette, STATE_COLORS } from '../utils/chartTheme'

interface WaterGaugeProps {
  title: string
  subtitle?: string
  value: number | null
  unit: string
  min: number
  max: number
  optimalMin: number
  optimalMax: number
  decimals?: number
  icon?: ReactNode
}

export function WaterGauge({
  title,
  subtitle,
  value,
  unit,
  min,
  max,
  optimalMin,
  optimalMax,
  decimals = 2,
  icon,
}: WaterGaugeProps) {
  const { isDark } = useTheme()
  const palette = getChartPalette(isDark)
  const hasValue = value !== null && Number.isFinite(value)
  const inRange = hasValue && value >= optimalMin && value <= optimalMax

  const valueColor = !hasValue
    ? STATE_COLORS.neutral
    : inRange
      ? STATE_COLORS.optimal
      : STATE_COLORS.danger

  const span = max - min || 1
  const optimalStart = Math.min(1, Math.max(0, (optimalMin - min) / span))
  const optimalEnd = Math.min(1, Math.max(optimalStart, (optimalMax - min) / span))

  const option = {
    backgroundColor: 'transparent',
    series: [
      {
        type: 'gauge',
        min,
        max,
        startAngle: 215,
        endAngle: -35,
        radius: '92%',
        center: ['50%', '60%'],
        splitNumber: 5,
        axisLine: {
          roundCap: true,
          lineStyle: {
            width: 12,
            color: [
              [optimalStart, palette.track],
              [optimalEnd, STATE_COLORS.optimal],
              [1, palette.track],
            ],
          },
        },
        progress: {
          show: hasValue,
          width: 6,
          roundCap: true,
          itemStyle: { color: valueColor },
        },
        pointer: {
          show: hasValue,
          width: 4,
          length: '58%',
          itemStyle: { color: valueColor },
        },
        anchor: {
          show: hasValue,
          size: 8,
          showAbove: true,
          itemStyle: { color: valueColor, borderColor: palette.faint, borderWidth: 2 },
        },
        axisTick: {
          distance: -12,
          length: 4,
          lineStyle: { color: palette.axis, width: 1 },
        },
        splitLine: {
          distance: -12,
          length: 10,
          lineStyle: { color: palette.axis, width: 2 },
        },
        axisLabel: {
          distance: 15,
          color: palette.axis,
          fontSize: 10,
        },
        title: { show: false },
        detail: {
          valueAnimation: true,
          offsetCenter: [0, '32%'],
          color: valueColor,
          fontSize: 24,
          fontWeight: 700,
          formatter: (current: number) => `${current.toFixed(decimals)}`,
        },
        data: [{ value: hasValue ? value : min }],
      },
    ],
  }

  const status = !hasValue ? (
    <span className="inline-flex items-center gap-1 rounded-full border border-slate-600/50 bg-slate-700/30 px-2 py-0.5 text-[10px] font-medium text-slate-400">
      <MinusCircle className="h-3 w-3" />
      Sin datos
    </span>
  ) : inRange ? (
    <span className="inline-flex items-center gap-1 rounded-full border border-emerald-500/30 bg-emerald-500/10 px-2 py-0.5 text-[10px] font-medium text-emerald-400">
      <CheckCircle2 className="h-3 w-3" />
      Óptimo
    </span>
  ) : (
    <span className="inline-flex items-center gap-1 rounded-full border border-rose-500/30 bg-rose-500/10 px-2 py-0.5 text-[10px] font-medium text-rose-400">
      <AlertCircle className="h-3 w-3" />
      Fuera de rango
    </span>
  )

  return (
    <div className="rounded-2xl border border-line bg-surface p-4">
      <div className="flex items-start justify-between gap-2">
        <div className="flex items-start gap-2">
          {icon && <div className="mt-0.5 text-cyan-400">{icon}</div>}
          <div>
            <h3 className="text-sm font-semibold text-white">{title}</h3>
            {subtitle && <p className="text-[11px] text-slate-500">{subtitle}</p>}
          </div>
        </div>
        {status}
      </div>

      <div className="mt-2 h-[170px] w-full">
        {hasValue ? (
          <ReactECharts
            option={option}
            style={{ height: '100%', width: '100%' }}
            notMerge
          />
        ) : (
          <div className="flex h-full flex-col items-center justify-center rounded-xl border border-dashed border-line text-center">
            <MinusCircle className="mb-1 h-6 w-6 text-slate-600" />
            <p className="text-xs text-slate-500">Sin lecturas recientes</p>
          </div>
        )}
      </div>

      <div className="flex items-center justify-between text-[10px] text-slate-500">
        <span>{min}</span>
        <span className="text-emerald-400">
          Óptimo {optimalMin}–{optimalMax} {unit}
        </span>
        <span>{max}</span>
      </div>
    </div>
  )
}
