import { useMemo } from 'react'
import { useQuery } from '@tanstack/react-query'
import { FlaskConical, Thermometer, Zap, Waves } from 'lucide-react'
import { fetchAlertas, fetchMedicionesGraficas, fetchParametros } from '../services/api'
import type { Alerta, Lectura, Parametro } from '../types'
import { formatDateTimeEs } from '../utils/date'
import { evaluarEstadoHidrico } from '../utils/waterQuality'
import { QualityComparisonChart } from './QualityComparisonChart'
import { QualityTrendChart } from './QualityTrendChart'
import { WaterGauge } from './WaterGauge'
import { WaterStatusCard } from './WaterStatusCard'

const MEDICIONES_LIMIT = 150

type NumericKey =
  | 'lec_ph'
  | 'lec_temperatura'
  | 'lec_conductividad_us_cm'
  | 'lec_tds_ppm'

function ultimoValor(lecturas: Lectura[], key: NumericKey): number | null {
  for (let index = lecturas.length - 1; index >= 0; index -= 1) {
    const valor = lecturas[index][key]
    if (valor !== null && valor !== undefined && Number.isFinite(Number(valor))) {
      return Number(valor)
    }
  }
  return null
}

export function WaterQualityDashboard() {
  const medicionesQuery = useQuery<Lectura[]>({
    queryKey: ['dashboard-mediciones', MEDICIONES_LIMIT],
    queryFn: () => fetchMedicionesGraficas(undefined, MEDICIONES_LIMIT),
    refetchInterval: 10000,
  })
  const parametrosQuery = useQuery<Parametro[]>({
    queryKey: ['parametros'],
    queryFn: fetchParametros,
    refetchInterval: 30000,
  })
  const alertasQuery = useQuery<Alerta[]>({
    queryKey: ['alertas', 'pendiente'],
    queryFn: () => fetchAlertas('pendiente'),
    refetchInterval: 10000,
  })

  const lecturas = useMemo(() => medicionesQuery.data ?? [], [medicionesQuery.data])
  const parametros = useMemo(() => parametrosQuery.data ?? [], [parametrosQuery.data])
  const alertas = useMemo(() => alertasQuery.data ?? [], [alertasQuery.data])

  const ultimaLectura = lecturas.length > 0 ? lecturas[lecturas.length - 1] : null
  const ultimaFecha = ultimaLectura
    ? ultimaLectura.lec_fecha_hora || ultimaLectura.lec_recibido_at
    : null

  const { ph, temperatura, conductividad, tds } = useMemo(
    () => ({
      ph: ultimoValor(lecturas, 'lec_ph'),
      temperatura: ultimoValor(lecturas, 'lec_temperatura'),
      conductividad: ultimoValor(lecturas, 'lec_conductividad_us_cm'),
      tds: ultimoValor(lecturas, 'lec_tds_ppm'),
    }),
    [lecturas],
  )

  const estadoHidrico = useMemo(
    () => evaluarEstadoHidrico(lecturas, parametros, alertas),
    [lecturas, parametros, alertas],
  )

  return (
    <section className="space-y-6">
      <div className="flex flex-col gap-2 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h2 className="flex items-center gap-2 text-lg font-semibold text-white">
            <Waves className="h-5 w-5 text-cyan-400" />
            Panel de calidad del agua
          </h2>
          <p className="text-xs text-slate-500">
            Medidores instantáneos, tendencia y comparativa de las lecturas recibidas
          </p>
        </div>
        <div className="text-[11px] text-slate-500">
          {medicionesQuery.isFetching ? (
            <span className="text-cyan-400">Actualizando datos…</span>
          ) : ultimaFecha ? (
            <span>Última lectura: {formatDateTimeEs(ultimaFecha)}</span>
          ) : (
            <span>Sin lecturas registradas</span>
          )}
        </div>
      </div>

      <WaterStatusCard estado={estadoHidrico} />

      <div className="grid grid-cols-1 gap-4 lg:grid-cols-12 lg:gap-6">
        <div className="lg:col-span-4">
          <WaterGauge
            title="pH del agua"
            subtitle="Escala 0 – 14 · franja óptima 6.5 – 8.5"
            value={ph}
            unit="pH"
            min={0}
            max={14}
            optimalMin={6.5}
            optimalMax={8.5}
            decimals={2}
            icon={<FlaskConical className="h-4 w-4" />}
          />
        </div>
        <div className="lg:col-span-4">
          <WaterGauge
            title="Temperatura del agua"
            subtitle="Rango operativo 18 – 30 °C"
            value={temperatura}
            unit="°C"
            min={0}
            max={45}
            optimalMin={18}
            optimalMax={30}
            decimals={1}
            icon={<Thermometer className="h-4 w-4" />}
          />
        </div>
        <div className="lg:col-span-4">
          <WaterGauge
            title={
              conductividad === null && tds !== null
                ? 'Sólidos disueltos (TDS)'
                : 'Conductividad / TDS'
            }
            subtitle={
              conductividad === null && tds !== null
                ? 'Valor TDS más reciente'
                : 'Conductividad eléctrica'
            }
            value={conductividad ?? tds}
            unit={conductividad === null && tds !== null ? 'ppm' : 'µS/cm'}
            min={0}
            max={conductividad === null && tds !== null ? 1000 : 2000}
            optimalMin={conductividad === null && tds !== null ? 0 : 200}
            optimalMax={conductividad === null && tds !== null ? 500 : 1000}
            decimals={0}
            icon={<Zap className="h-4 w-4" />}
          />
        </div>

        <div className="lg:col-span-8">
          <QualityTrendChart data={lecturas} parametros={parametros} />
        </div>
        <div className="lg:col-span-4">
          <QualityComparisonChart data={lecturas} />
        </div>
      </div>
    </section>
  )
}
