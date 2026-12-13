const MONTHS_ES = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
]

const ISO_DATE_TIME =
  /\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}(?::\d{2})?(?:\.\d+)?(?:Z|[+-]\d{2}:?\d{2})?/g

function pad(value: number): string {
  return value.toString().padStart(2, '0')
}

/**
 * Formatea una fecha como `18 nov 2026, 05:52 a.m.`.
 * Devuelve `N/D` para valores vacíos y el texto original si no es parseable.
 */
export function formatDateTimeEs(value?: string | number | Date | null): string {
  if (value === null || value === undefined || value === '') return 'N/D'

  const date = value instanceof Date ? value : new Date(value)
  if (Number.isNaN(date.getTime())) return String(value)

  const day = date.getDate()
  const month = MONTHS_ES[date.getMonth()]
  const year = date.getFullYear()

  const hours24 = date.getHours()
  const suffix = hours24 >= 12 ? 'p.m.' : 'a.m.'
  const hours12 = hours24 % 12 || 12

  return `${day} ${month} ${year}, ${pad(hours12)}:${pad(date.getMinutes())} ${suffix}`
}

/**
 * Versión compacta para ejes: `18 nov, 05:52`.
 */
export function formatAxisDate(value: string | number | Date): string {
  const date = value instanceof Date ? value : new Date(value)
  if (Number.isNaN(date.getTime())) return String(value)
  const day = date.getDate()
  const month = MONTHS_ES[date.getMonth()]
  return `${day} ${month}, ${pad(date.getHours())}:${pad(date.getMinutes())}`
}

/**
 * Reemplaza cualquier fecha ISO incrustada en un texto por su versión legible.
 */
export function formatIsoDatesInText(text?: string | null): string {
  if (!text) return ''
  return text.replace(ISO_DATE_TIME, (match) => formatDateTimeEs(match))
}
