import { useMemo, useState } from 'react'
import ReactECharts from 'echarts-for-react'
import { Activity, Filter } from 'lucide-react'
import { useTheme } from '../context/ThemeContext'
import { getChartPalette } from '../utils/chartTheme'
import { formatAxisDate, formatDateTimeEs } from '../utils/date'
import type { Lectura, Parametro } from '../types'

type ParameterKey =
  | 'lec_ph'
  | 'lec_temperatura'
  | 'lec_turbidez'
  | 'lec_tds_ppm'
  | 'lec_conductividad_us_cm'

interface TrendConfig {
  key: ParameterKey
  code: string
  label: string
  unit: string
  color: string
  defaultMin: number
  defaultMax: number
}

const TREND_PARAMS: TrendConfig[] = [
  { key: 'lec_ph', code: 'PH', label: 'pH', unit: 'pH', color: '#2563eb', defaultMin: 6.5, defaultMax: 8.5 },
  { key: 'lec_temperatura', code: 'TEMPERATURA', label: 'Temperatura', unit: '°C', color: '#0ea5e9', defaultMin: 18, defaultMax: 30 },
  { key: 'lec_turbidez', code: 'TURBIDEZ', label: 'Turbidez', unit: 'NTU', color: '#2563eb', defaultMin: 0, defaultMax: 50 },
  { key: 'lec_tds_ppm', code: 'TDS', label: 'Sólidos disueltos (TDS)', unit: 'ppm', color: '#0ea5e9', defaultMin: 0, defaultMax: 500 },
  { key: 'lec_conductividad_us_cm', code: 'CONDUCTIVIDAD', label: 'Conductividad', unit: 'µS/cm', color: '#38bdf8', defaultMin: 200, defaultMax: 1000 },
]

interface QualityTrendChartProps {
  data: Lectura[]
  parametros: Parametro[]
}

export function QualityTrendChart({ data, parametros }: QualityTrendChartProps) {
  const { isDark } = useTheme()
  const palette = getChartPalette(isDark)
  const [selectedKey, setSelectedKey] = useState<ParameterKey>('lec_ph')
  const config = TREND_PARAMS.find((item) => item.key === selectedKey) ?? TREND_PARAMS[0]

  const limite = parametros.find(
    (item) => item.par_codigo?.toUpperCase() === config.code,
  )
  const minimo = limite?.par_minimo != null ? Number(limite.par_minimo) : config.defaultMin
  const maximo = limite?.par_maximo != null ? Number(limite.par_maximo) : config.defaultMax

  const puntos = useMemo(() => {
    return data
      .map((lectura) => {
        const fecha = lectura.lec_fecha_hora || lectura.lec_recibido_at
        const valor = lectura[config.key]
        if (!fecha || valor === null || valor === undefined) return null
        return [fecha, Number(valor)] as [string, number]
      })
      .filter((punto): punto is [string, number] => punto !== null)
  }, [data, config.key])

  const lineasUmbral = useMemo(
    () => [
      {
        yAxis: minimo,
        name: 'Mín',
        label: {
          position: 'insideEndBottom',
          formatter: `Mín ${minimo}`,
        },
      },
      {
        yAxis: maximo,
        name: 'Máx',
        label: {
          position: 'insideEndTop',
          formatter: `Máx ${maximo}`,
        },
      },
    ],
    [minimo, maximo],
  )

  const option = {
    backgroundColor: 'transparent',
    grid: { top: 30, left: 12, right: 24, bottom: 28, containLabel: true },
    tooltip: {
      trigger: 'axis',
      backgroundColor: palette.tooltipBackground,
      borderColor: palette.tooltipBorder,
      textStyle: { color: palette.tooltipText },
      formatter: (
        params: Array<{
          marker?: string
          value?: [string | number, number]
        }>,
      ) => {
        if (!Array.isArray(params) || params.length === 0) return ''
        const first = params[0]
        if (!Array.isArray(first.value)) return ''
        const [fecha, valor] = first.value as [string | number, number]
        return `<div style="font-weight:600;margin-bottom:4px">${formatDateTimeEs(String(fecha))}</div>
          <div>${first.marker ?? ''} ${config.label}: <strong>${valor} ${config.unit}</strong></div>
          <div style="color:${palette.axis};font-size:11px">Rango: ${minimo} – ${maximo} ${config.unit}</div>`
      },
    },
    xAxis: {
      type: 'time',
      axisLine: { lineStyle: { color: palette.axis } },
      axisLabel: {
        color: palette.axis,
        formatter: (value: number) => formatAxisDate(value),
      },
      splitLine: { show: false },
    },
    yAxis: {
      type: 'value',
      name: config.unit ? `(${config.unit})` : '',
      nameTextStyle: { color: palette.axis },
      splitLine: { lineStyle: { color: palette.splitLine } },
      axisLine: { lineStyle: { color: palette.axis } },
      axisLabel: { color: palette.axis },
    },
    dataZoom: [{ type: 'inside', throttle: 80 }],
    series: [
      {
        name: config.label,
        type: 'line',
        data: puntos,
        smooth: true,
        symbol: 'circle',
        symbolSize: 5,
        showSymbol: puntos.length <= 40,
        itemStyle: { color: config.color },
        lineStyle: { width: 3, color: config.color },
        areaStyle: {
          color: {
            type: 'linear',
            x: 0,
            y: 0,
            x2: 0,
            y2: 1,
            colorStops: [
              { offset: 0, color: `${config.color}55` },
              { offset: 1, color: `${config.color}00` },
            ],
          },
        },
        markLine: {
          silent: true,
          symbol: 'none',
          lineStyle: { color: '#f59e0b', type: 'dashed', width: 1 },
          label: {
            color: isDark ? '#fcd34d' : '#b45309',
            fontSize: 10,
            backgroundColor: isDark ? 'rgba(15,23,42,0.75)' : 'rgba(255,255,255,0.85)',
            padding: [2, 4],
            borderRadius: 3,
          },
          data: lineasUmbral,
        },
      },
    ],
  }

  return (
    <div className="flex h-full flex-col rounded-2xl border border-line bg-surface p-5">
      <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h3 className="flex items-center gap-2 text-base font-semibold text-white">
            <Activity className="h-4 w-4 text-cyan-400" />
            Tendencia del parámetro
          </h3>
          <p className="text-[11px] text-slate-500">
            Serie histórica suavizada con umbrales mínimo y máximo
          </p>
        </div>

        <div className="flex items-center gap-2 rounded-xl border border-line bg-slate-800/60 px-3 py-1.5">
          <Filter className="h-4 w-4 text-slate-400" />
          <select
            value={selectedKey}
            onChange={(event) => setSelectedKey(event.target.value as ParameterKey)}
            className="bg-transparent text-sm text-slate-200 outline-none cursor-pointer"
          >
            {TREND_PARAMS.map((item) => (
              <option key={item.key} value={item.key} className="bg-slate-800 text-white">
                {item.label}
              </option>
            ))}
          </select>
        </div>
      </div>

      <div className="flex flex-wrap items-center gap-4 text-[11px] text-slate-400">
        <span className="flex items-center gap-1.5">
          <span className="h-0.5 w-4 rounded-full bg-[#2563eb]" /> {config.label}
        </span>
        <span className="flex items-center gap-1.5">
          <span className="h-0.5 w-4 rounded-full border-t border-dashed border-amber-400" />
          Umbrales: {minimo} / {maximo} {config.unit}
        </span>
      </div>

      <div className="mt-2 min-h-[320px] flex-1">
        {puntos.length === 0 ? (
          <div className="flex h-full min-h-[300px] flex-col items-center justify-center rounded-xl border border-dashed border-line text-center">
            <Activity className="mb-2 h-9 w-9 text-slate-600" />
            <p className="text-sm text-slate-400">Sin lecturas para este parámetro.</p>
          </div>
        ) : (
          <ReactECharts
            option={option}
            style={{ height: '100%', width: '100%', minHeight: 320 }}
            notMerge
          />
        )}
      </div>
    </div>
  )
}
