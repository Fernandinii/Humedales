import type { Alerta, Lectura, Parametro } from '../types'

export type QualityParamKey =
  | 'lec_ph'
  | 'lec_temperatura'
  | 'lec_turbidez'
  | 'lec_tds_ppm'
  | 'lec_conductividad_us_cm'

export interface QualityParamConfig {
  key: QualityParamKey
  code: string
  label: string
  unit: string
  defaultMin: number
  defaultMax: number
  decimals: number
  /** Si un valor por debajo del mínimo también representa un riesgo. */
  warnLow: boolean
}

export const QUALITY_PARAMS: QualityParamConfig[] = [
  {
    key: 'lec_ph',
    code: 'PH',
    label: 'pH',
    unit: 'pH',
    defaultMin: 6.5,
    defaultMax: 8.5,
    decimals: 2,
    warnLow: true,
  },
  {
    key: 'lec_temperatura',
    code: 'TEMPERATURA',
    label: 'Temperatura',
    unit: '°C',
    defaultMin: 18,
    defaultMax: 30,
    decimals: 1,
    warnLow: true,
  },
  {
    key: 'lec_turbidez',
    code: 'TURBIDEZ',
    label: 'Turbidez',
    unit: 'NTU',
    defaultMin: 0,
    defaultMax: 50,
    decimals: 1,
    warnLow: false,
  },
  {
    key: 'lec_tds_ppm',
    code: 'TDS',
    label: 'Sólidos disueltos (TDS)',
    unit: 'ppm',
    defaultMin: 0,
    defaultMax: 500,
    decimals: 0,
    warnLow: false,
  },
  {
    key: 'lec_conductividad_us_cm',
    code: 'CONDUCTIVIDAD',
    label: 'Conductividad',
    unit: 'µS/cm',
    defaultMin: 200,
    defaultMax: 1000,
    decimals: 0,
    warnLow: false,
  },
]

export type EstadoNivel = 'verde' | 'ambar' | 'rojo' | 'sin-datos'

export type EstadoParametro = 'ok' | 'cerca' | 'fuera' | 'sin-datos'

export interface LimitesParametro {
  min: number
  max: number
  configurado: boolean
}

export interface ParametroEvaluado {
  key: QualityParamKey
  code: string
  label: string
  unit: string
  decimals: number
  value: number | null
  fecha: string | null
  min: number
  max: number
  configurado: boolean
  estado: EstadoParametro
  mensaje: string
}

export interface EstadoHidrico {
  nivel: EstadoNivel
  titulo: string
  subtitulo: string
  detalle: string
  parametros: ParametroEvaluado[]
  incumplidos: string[]
  alertasCriticas: number
  alertasPreventivas: number
  totalAlertasPendientes: number
  ultimaFecha: string | null
}

const MARGEN_CERCANIA = 0.1

const ALIAS_CODIGOS: Record<string, string> = {
  PH_AGUA: 'PH',
  TEMPERATURA_C: 'TEMPERATURA',
  TEMPERATURA_AGUA: 'TEMPERATURA',
  TURBIDEZ_NTU: 'TURBIDEZ',
  TDS_PPM: 'TDS',
  CONDUCTIVIDAD_US_CM: 'CONDUCTIVIDAD',
  CONDUCTIVIDAD_ELECTRICA: 'CONDUCTIVIDAD',
}

const SEVERIDADES_CRITICAS = new Set([
  'critica',
  'crítica',
  'critico',
  'crítico',
  'alta',
  'alto',
  'high',
  'danger',
])

export function normalizarCodigo(codigo: string | null | undefined): string {
  const base = (codigo || '')
    .trim()
    .toUpperCase()
    .replace(/[\s-]+/g, '_')
  return ALIAS_CODIGOS[base] ?? base
}

function normalizarTexto(texto: string): string {
  return texto
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
}

export function resolverLimites(
  parametros: Parametro[],
  config: QualityParamConfig,
): LimitesParametro {
  const encontrado = parametros.find(
    (parametro) => normalizarCodigo(parametro.par_codigo) === config.code,
  )
  const min =
    encontrado?.par_minimo != null ? Number(encontrado.par_minimo) : config.defaultMin
  const max =
    encontrado?.par_maximo != null ? Number(encontrado.par_maximo) : config.defaultMax
  const configurado =
    encontrado != null &&
    (encontrado.par_minimo != null || encontrado.par_maximo != null)
  return {
    min: Number.isFinite(min) ? min : config.defaultMin,
    max: Number.isFinite(max) ? max : config.defaultMax,
    configurado,
  }
}

function esValorNumerico(valor: unknown): boolean {
  return valor !== null && valor !== undefined && Number.isFinite(Number(valor))
}

function ultimoValor(
  lecturas: Lectura[],
  key: QualityParamKey,
): { value: number | null; fecha: string | null } {
  for (let index = lecturas.length - 1; index >= 0; index -= 1) {
    const lectura = lecturas[index]
    const valor = lectura[key]
    if (esValorNumerico(valor)) {
      return {
        value: Number(valor),
        fecha: lectura.lec_fecha_hora || lectura.lec_recibido_at || null,
      }
    }
  }
  return { value: null, fecha: null }
}

function clasificarValor(
  value: number,
  min: number,
  max: number,
  warnLow: boolean,
): EstadoParametro {
  if (value < min || value > max) {
    return 'fuera'
  }
  const span = max - min
  if (span <= 0) {
    return 'ok'
  }
  const margen = span * MARGEN_CERCANIA
  const cercaMax = value >= max - margen
  const cercaMin = warnLow && value <= min + margen
  return cercaMax || cercaMin ? 'cerca' : 'ok'
}

export function esAlertaPendiente(alerta: Alerta): boolean {
  return normalizarTexto(alerta.ale_estado || 'pendiente') !== 'atendida'
}

export function esAlertaPreventiva(alerta: Alerta): boolean {
  const tipo = normalizarTexto(alerta.ale_tipo || '')
  return tipo.includes('prediccion')
}

export function esAlertaCritica(alerta: Alerta): boolean {
  if (esAlertaPreventiva(alerta)) {
    return false
  }
  const severidad = normalizarTexto(alerta.ale_severidad || '')
  return SEVERIDADES_CRITICAS.has(severidad)
}

export function detectarParametroAlerta(alerta: Alerta): QualityParamConfig | null {
  const texto = normalizarTexto(
    `${alerta.ale_titulo || ''} ${alerta.ale_descripcion || ''}`,
  )
  if (!texto) {
    return null
  }
  const matchers: Array<[string, RegExp]> = [
    ['CONDUCTIVIDAD', /conductividad/],
    ['TDS', /\btds\b|solidos disueltos/],
    ['TURBIDEZ', /turbidez|turbiedad/],
    ['TEMPERATURA', /temperatura/],
    ['PH', /\bph\b/],
  ]
  for (const [code, patron] of matchers) {
    if (patron.test(texto)) {
      return QUALITY_PARAMS.find((parametro) => parametro.code === code) ?? null
    }
  }
  return null
}

function formatearValor(value: number, decimals: number): string {
  return value.toLocaleString('es-MX', {
    minimumFractionDigits: decimals,
    maximumFractionDigits: decimals,
  })
}

export function evaluarEstadoHidrico(
  lecturas: Lectura[],
  parametros: Parametro[],
  alertas: Alerta[],
): EstadoHidrico {
  const evaluados: ParametroEvaluado[] = QUALITY_PARAMS.map((config) => {
    const limites = resolverLimites(parametros, config)
    const { value, fecha } = ultimoValor(lecturas, config.key)
    let estado: EstadoParametro = 'sin-datos'
    if (value !== null) {
      estado = clasificarValor(value, limites.min, limites.max, config.warnLow)
    }
    const rango = `${formatearValor(limites.min, config.decimals)} – ${formatearValor(
      limites.max,
      config.decimals,
    )} ${config.unit}`

    let mensaje = `Sin lectura reciente · rango ${rango}`
    if (value !== null) {
      const valorTexto = `${formatearValor(value, config.decimals)} ${config.unit}`
      if (estado === 'fuera') {
        mensaje = `${valorTexto} fuera del rango ${rango}`
      } else if (estado === 'cerca') {
        mensaje = `${valorTexto} cerca del límite · rango ${rango}`
      } else {
        mensaje = `${valorTexto} dentro del rango ${rango}`
      }
    }

    return {
      key: config.key,
      code: config.code,
      label: config.label,
      unit: config.unit,
      decimals: config.decimals,
      value,
      fecha,
      min: limites.min,
      max: limites.max,
      configurado: limites.configurado,
      estado,
      mensaje,
    }
  })

  const pendientes = alertas.filter(esAlertaPendiente)
  const alertasCriticas = pendientes.filter(esAlertaCritica)
  const preventivas = pendientes.filter(esAlertaPreventiva)

  const incumplidos = new Set<string>()
  for (const parametro of evaluados) {
    if (parametro.estado === 'fuera') {
      incumplidos.add(parametro.label)
    }
  }
  for (const alerta of alertasCriticas) {
    const parametro = detectarParametroAlerta(alerta)
    if (parametro) {
      incumplidos.add(parametro.label)
    }
  }

  const conLecturas = evaluados.filter((parametro) => parametro.estado !== 'sin-datos')
  const hayFueraDeRango = evaluados.some((parametro) => parametro.estado === 'fuera')
  const hayCercaDeLimite = evaluados.some((parametro) => parametro.estado === 'cerca')
  const ultimaFecha = conLecturas.reduce<string | null>((masReciente, parametro) => {
    if (!parametro.fecha) return masReciente
    if (!masReciente) return parametro.fecha
    return new Date(parametro.fecha).getTime() > new Date(masReciente).getTime()
      ? parametro.fecha
      : masReciente
  }, null)

  const base = {
    parametros: evaluados,
    incumplidos: Array.from(incumplidos),
    alertasCriticas: alertasCriticas.length,
    alertasPreventivas: preventivas.length,
    totalAlertasPendientes: pendientes.length,
    ultimaFecha,
  }

  if (conLecturas.length === 0 && pendientes.length === 0) {
    return {
      ...base,
      nivel: 'sin-datos',
      titulo: 'SIN DATOS SUFICIENTES',
      subtitulo: 'Aún no hay lecturas recientes registradas',
      detalle:
        'Cuando los nodos envíen mediciones, este semáforo evaluará automáticamente el agua contra sus umbrales.',
    }
  }

  if (hayFueraDeRango || alertasCriticas.length > 0) {
    const detalleLista = base.incumplidos.length
      ? `Parámetros que incumplen: ${base.incumplidos.join(', ')}.`
      : 'Existen alertas críticas activas que requieren revisión inmediata.'
    return {
      ...base,
      nivel: 'rojo',
      titulo: 'FUERA DE NORMA — NO APTA PARA REÚSO DIRECTO',
      subtitulo: 'Se detectaron condiciones que comprometen la calidad del agua',
      detalle: detalleLista,
    }
  }

  if (preventivas.length > 0 || hayCercaDeLimite) {
    const motivos: string[] = []
    if (preventivas.length > 0) {
      motivos.push(
        `${preventivas.length} alerta(s) preventiva(s) del modelo predictivo`,
      )
    }
    const cerca = evaluados
      .filter((parametro) => parametro.estado === 'cerca')
      .map((parametro) => parametro.label)
    if (cerca.length > 0) {
      motivos.push(`parámetros cerca del límite: ${cerca.join(', ')}`)
    }
    return {
      ...base,
      nivel: 'ambar',
      titulo: 'PRECAUCIÓN — ADVERTENCIA PREVENTIVA',
      subtitulo: 'El agua se mantiene en rango, pero hay señales tempranas de riesgo',
      detalle: `Atención a ${motivos.join(' y ')}. Conviene monitorear y anticipar acciones.`,
    }
  }

  return {
    ...base,
    nivel: 'verde',
    titulo: 'AGUA EN NORMA — APTA PARA REÚSO / OPERACIÓN SEGURA',
    subtitulo: 'Todos los parámetros recientes están dentro de rango',
    detalle: 'No hay alertas críticas pendientes. Operación estable y segura.',
  }
}
