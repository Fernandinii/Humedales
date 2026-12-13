import { useMemo } from 'react'
import ReactECharts from 'echarts-for-react'
import { BarChart3 } from 'lucide-react'
import { useTheme } from '../context/ThemeContext'
import { getChartPalette } from '../utils/chartTheme'
import { formatAxisDate, formatDateTimeEs } from '../utils/date'
import type { Lectura } from '../types'

interface QualityComparisonChartProps {
  data: Lectura[]
}

export function QualityComparisonChart({ data }: QualityComparisonChartProps) {
  const { isDark } = useTheme()
  const palette = getChartPalette(isDark)

  const recientes = useMemo(
    () =>
      data
        .filter(
          (lectura) =>
            (lectura.lec_turbidez !== null && lectura.lec_turbidez !== undefined) ||
            (lectura.lec_tds_ppm !== null && lectura.lec_tds_ppm !== undefined),
        )
        .sort((a, b) => {
          const fechaA = new Date(a.lec_fecha_hora || a.lec_recibido_at || 0).getTime()
          const fechaB = new Date(b.lec_fecha_hora || b.lec_recibido_at || 0).getTime()
          return fechaA - fechaB
        })
        .slice(-8),
    [data],
  )

  const etiquetas = recientes.map((lectura) =>
    formatAxisDate(lectura.lec_fecha_hora || lectura.lec_recibido_at || ''),
  )

  const option = {
    backgroundColor: 'transparent',
    legend: {
      top: 0,
      textStyle: { color: palette.label, fontSize: 11 },
    },
    tooltip: {
      trigger: 'axis',
      axisPointer: { type: 'shadow' },
      backgroundColor: palette.tooltipBackground,
      borderColor: palette.tooltipBorder,
      textStyle: { color: palette.tooltipText },
      formatter: (
        params: Array<{
          marker?: string
          seriesName?: string
          value?: number | null
          dataIndex?: number
        }>,
      ) => {
        if (!Array.isArray(params) || params.length === 0) return ''
        const index = params[0].dataIndex ?? 0
        const lectura = recientes[index]
        const fecha = lectura
          ? formatDateTimeEs(lectura.lec_fecha_hora || lectura.lec_recibido_at)
          : ''
        const rows = params
          .filter((item) => item.value !== null && item.value !== undefined)
          .map(
            (item) =>
              `<div>${item.marker ?? ''} ${item.seriesName}: <strong>${item.value}</strong></div>`,
          )
          .join('')
        return `<div style="font-weight:600;margin-bottom:4px">${fecha}</div>${rows}`
      },
    },
    grid: { top: 40, left: 12, right: 12, bottom: 10, containLabel: true },
    xAxis: {
      type: 'category',
      data: etiquetas,
      axisLine: { lineStyle: { color: palette.axis } },
      axisTick: { show: false },
      axisLabel: {
        color: palette.axis,
        fontSize: 10,
        interval: 0,
        rotate: recientes.length > 5 ? 32 : 0,
      },
    },
    yAxis: [
      {
        type: 'value',
        name: 'NTU',
        nameTextStyle: { color: palette.axis, fontSize: 10 },
        splitLine: { lineStyle: { color: palette.splitLine } },
        axisLabel: { color: palette.axis, fontSize: 10 },
      },
      {
        type: 'value',
        name: 'ppm',
        nameTextStyle: { color: palette.axis, fontSize: 10 },
        splitLine: { show: false },
        axisLabel: { color: palette.axis, fontSize: 10 },
      },
    ],
    series: [
      {
        name: 'Turbidez (NTU)',
        type: 'bar',
        yAxisIndex: 0,
        data: recientes.map((lectura) =>
          lectura.lec_turbidez != null ? Number(lectura.lec_turbidez) : null,
        ),
        itemStyle: { color: '#2563eb', borderRadius: [6, 6, 0, 0] },
        barMaxWidth: 16,
      },
      {
        name: 'TDS (ppm)',
        type: 'bar',
        yAxisIndex: 1,
        data: recientes.map((lectura) =>
          lectura.lec_tds_ppm != null ? Number(lectura.lec_tds_ppm) : null,
        ),
        itemStyle: { color: '#0ea5e9', borderRadius: [6, 6, 0, 0] },
        barMaxWidth: 16,
      },
    ],
  }

  return (
    <div className="flex h-full flex-col rounded-2xl border border-line bg-surface p-5">
      <div>
        <h3 className="flex items-center gap-2 text-base font-semibold text-white">
          <BarChart3 className="h-4 w-4 text-cyan-400" />
          Turbidez vs TDS
        </h3>
        <p className="text-[11px] text-slate-500">Últimos {recientes.length} registros comparables</p>
      </div>

      <div className="mt-2 min-h-[320px] flex-1">
        {recientes.length === 0 ? (
          <div className="flex h-full min-h-[300px] flex-col items-center justify-center rounded-xl border border-dashed border-line text-center">
            <BarChart3 className="mb-2 h-9 w-9 text-slate-600" />
            <p className="text-sm text-slate-400">Sin lecturas de turbidez o TDS.</p>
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
