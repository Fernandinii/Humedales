import { AlertTriangle, CheckCircle2, Clock, Info, ShieldAlert, ShieldCheck } from 'lucide-react'
import type { EstadoHidrico, EstadoNivel, EstadoParametro } from '../utils/waterQuality'
import { formatDateTimeEs } from '../utils/date'

interface WaterStatusCardProps {
  estado: EstadoHidrico
}

const NIVELES: Record<
  EstadoNivel,
  {
    icon: typeof ShieldCheck
    card: string
    iconWrap: string
    title: string
    subtitle: string
    chip: string
  }
> = {
  verde: {
    icon: ShieldCheck,
    card: 'border-emerald-500/30 bg-emerald-500/10',
    iconWrap: 'bg-emerald-500/15 text-emerald-400',
    title: 'text-emerald-400',
    subtitle: 'text-emerald-300/90',
    chip: 'border-emerald-500/30 bg-emerald-500/10 text-emerald-400',
  },
  ambar: {
    icon: AlertTriangle,
    card: 'border-amber-500/30 bg-amber-500/10',
    iconWrap: 'bg-amber-500/15 text-amber-400',
    title: 'text-amber-400',
    subtitle: 'text-amber-300/90',
    chip: 'border-amber-500/30 bg-amber-500/10 text-amber-400',
  },
  rojo: {
    icon: ShieldAlert,
    card: 'border-rose-500/30 bg-rose-500/10',
    iconWrap: 'bg-rose-500/15 text-rose-400',
    title: 'text-rose-400',
    subtitle: 'text-rose-300/90',
    chip: 'border-rose-500/30 bg-rose-500/10 text-rose-400',
  },
  'sin-datos': {
    icon: Info,
    card: 'border-line bg-surface',
    iconWrap: 'bg-slate-700/40 text-slate-400',
    title: 'text-slate-300',
    subtitle: 'text-slate-500',
    chip: 'border-line bg-slate-800/60 text-slate-400',
  },
}

const ESTADO_PARAMETRO: Record<
  EstadoParametro,
  { label: string; dot: string; text: string }
> = {
  ok: { label: 'En rango', dot: 'bg-emerald-400', text: 'text-emerald-400' },
  cerca: { label: 'Cerca del límite', dot: 'bg-amber-400', text: 'text-amber-400' },
  fuera: { label: 'Fuera de rango', dot: 'bg-rose-400', text: 'text-rose-400' },
  'sin-datos': { label: 'Sin datos', dot: 'bg-slate-500', text: 'text-slate-400' },
}

export function WaterStatusCard({ estado }: WaterStatusCardProps) {
  const nivel = NIVELES[estado.nivel]
  const Icono = nivel.icon

  return (
    <div
      role="status"
      aria-live="polite"
      className={`rounded-2xl border p-5 md:p-6 ${nivel.card}`}
    >
      <div className="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
        <div className="flex items-start gap-4">
          <div className={`shrink-0 rounded-xl p-3 ${nivel.iconWrap}`}>
            <Icono className="h-7 w-7" aria-hidden="true" />
          </div>
          <div>
            <p className={`text-base font-bold tracking-tight md:text-lg ${nivel.title}`}>
              {estado.titulo}
            </p>
            <p className={`mt-0.5 text-sm ${nivel.subtitle}`}>{estado.subtitulo}</p>
            <p className="mt-1 text-xs text-slate-400">{estado.detalle}</p>
          </div>
        </div>

        <div className="flex flex-col items-start gap-2 lg:items-end">
          <div className="flex flex-wrap items-center gap-2">
            {estado.alertasCriticas > 0 && (
              <span className={`inline-flex items-center gap-1.5 rounded-full border px-2.5 py-1 text-[11px] font-medium ${nivel.chip}`}>
                <ShieldAlert className="h-3.5 w-3.5" aria-hidden="true" />
                {estado.alertasCriticas} crítica(s)
              </span>
            )}
            {estado.alertasPreventivas > 0 && (
              <span className="inline-flex items-center gap-1.5 rounded-full border border-amber-500/30 bg-amber-500/10 px-2.5 py-1 text-[11px] font-medium text-amber-400">
                <AlertTriangle className="h-3.5 w-3.5" aria-hidden="true" />
                {estado.alertasPreventivas} preventiva(s)
              </span>
            )}
            {estado.totalAlertasPendientes === 0 && (
              <span className="inline-flex items-center gap-1.5 rounded-full border border-emerald-500/30 bg-emerald-500/10 px-2.5 py-1 text-[11px] font-medium text-emerald-400">
                <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />
                Sin alertas pendientes
              </span>
            )}
          </div>

          <span className="inline-flex items-center gap-1.5 text-[11px] text-slate-400">
            <Clock className="h-3.5 w-3.5 text-cyan-400" aria-hidden="true" />
            {estado.ultimaFecha
              ? `Última lectura: ${formatDateTimeEs(estado.ultimaFecha)}`
              : 'Sin lecturas recientes'}
          </span>
        </div>
      </div>

      <div className="mt-4 grid grid-cols-1 gap-2 border-t border-line/70 pt-4 sm:grid-cols-2 xl:grid-cols-3">
        {estado.parametros.map((parametro) => {
          const detalle = ESTADO_PARAMETRO[parametro.estado]
          return (
            <div
              key={parametro.key}
              className="flex items-start gap-2 rounded-lg border border-line/60 bg-slate-800/40 px-3 py-2"
            >
              <span
                className={`mt-1.5 h-2 w-2 shrink-0 rounded-full ${detalle.dot}`}
                aria-hidden="true"
              />
              <div className="min-w-0">
                <p className="truncate text-xs font-medium text-slate-200">
                  {parametro.label}
                </p>
                <p className="text-[11px] text-slate-400">{parametro.mensaje}</p>
                <p className={`text-[10px] font-medium ${detalle.text}`}>
                  {detalle.label}
                </p>
              </div>
            </div>
          )
        })}
      </div>

      {estado.parametros.some((parametro) => !parametro.configurado) && (
        <p className="mt-3 text-[10px] text-slate-500">
          Los parámetros sin umbral configurado usan rangos de referencia del laboratorio.
        </p>
      )}
    </div>
  )
}
