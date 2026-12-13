import type { Alerta } from '../types'
import {
  detectarParametroAlerta,
  esAlertaPreventiva,
  normalizarCodigo,
} from './waterQuality'

export interface RecomendacionOperativa {
  tipo: 'real' | 'preventiva'
  tipoEtiqueta: string
  parametro: string
  parametroCodigo: string
  accion: string
  riesgo: string
}

interface RecomendacionTexto {
  accion: string
  riesgo: string
}

const RECOMENDACIONES: Record<string, { real: RecomendacionTexto; preventiva: RecomendacionTexto }> = {
  PH: {
    real: {
      accion:
        'Ajusta la dosificación de corrector de pH y confirma la lectura con una medición manual antes de continuar el reúso.',
      riesgo:
        'Un pH fuera de 6.5–8.5 puede dañar el suelo, los cultivos y los equipos, además de indicar un tratamiento inestable.',
    },
    preventiva: {
      accion:
        'Vigila la tendencia del pH y prepara el ajuste de dosificación si la proyección se confirma en las próximas lecturas.',
      riesgo:
        'Si la tendencia continúa, el agua podría salir de norma y quedar no apta para reúso directo.',
    },
  },
  TEMPERATURA: {
    real: {
      accion:
        'Revisa aireación, sombra y caudal del estanque para estabilizar la temperatura antes de reutilizar el agua.',
      riesgo:
        'Temperaturas fuera de 18–30 °C favorecen proliferación de algas, reducen el oxígeno disuelto y afectan el tratamiento.',
    },
    preventiva: {
      accion:
        'Anticipa maniobras de regulación térmica y programa una inspección del estanque en las próximas horas.',
      riesgo:
        'Una temperatura en ascenso puede desencadenar crecimiento microbiano y pérdida de eficiencia del humedal.',
    },
  },
  TURBIDEZ: {
    real: {
      accion:
        'Suspende el reúso directo, revisa filtración y sedimentación, y realiza una purga o limpieza del estanque afectado.',
      riesgo:
        'La turbidez elevada arrastra sólidos y patógenos, obstruye riego y reduce la desinfección del agua.',
    },
    preventiva: {
      accion:
        'Refuerza el monitoreo de filtración y programa limpieza preventiva si la turbidez sigue subiendo.',
      riesgo:
        'Un aumento sostenido de turbidez anticipa obstrucciones y riesgo sanitario para el reúso.',
    },
  },
  TDS: {
    real: {
      accion:
        'Revisa el arrastre de sólidos, purga el sistema y evita el reúso directo hasta que los sólidos disueltos bajen.',
      riesgo:
        'El exceso de TDS saliniza el suelo, afecta cultivos y puede dañar equipos de riego.',
    },
    preventiva: {
      accion:
        'Vigila la conductividad y los sólidos disueltos, y planifica una purga o dilución preventiva.',
      riesgo:
        'Si la tendencia se mantiene, la salinidad del agua podría superar el límite apto para reúso.',
    },
  },
  CONDUCTIVIDAD: {
    real: {
      accion:
        'Revisa aportes de sales, purga el sistema y verifica la fuente de agua antes de reutilizarla.',
      riesgo:
        'La conductividad alta indica exceso de sales disueltas y puede dañar el suelo, los cultivos y los equipos.',
    },
    preventiva: {
      accion:
        'Monitorea la tendencia de conductividad y prepara una purga o dilución si continúa en ascenso.',
      riesgo:
        'Una conductividad creciente anticipa problemas de salinidad y pérdida de aptitud para reúso.',
    },
  },
  GENERAL: {
    real: {
      accion:
        'Revisa la lectura afectada, verifica el nodo y realiza una medición de confirmación antes de reutilizar el agua.',
      riesgo:
        'Una condición fuera de norma puede comprometer la seguridad del reúso y la operación del humedal.',
    },
    preventiva: {
      accion:
        'Da seguimiento a la proyección del modelo y programa una inspección preventiva del nodo afectado.',
      riesgo:
        'Si la predicción se confirma, el agua podría salir de norma en las próximas horas.',
    },
  },
}

export function getRecomendacionOperativa(alerta: Alerta): RecomendacionOperativa {
  const preventiva = esAlertaPreventiva(alerta)
  const parametro = detectarParametroAlerta(alerta)
  const codigo = parametro ? normalizarCodigo(parametro.code) : 'GENERAL'
  const textos = RECOMENDACIONES[codigo] ?? RECOMENDACIONES.GENERAL
  const seleccion = preventiva ? textos.preventiva : textos.real

  return {
    tipo: preventiva ? 'preventiva' : 'real',
    tipoEtiqueta: preventiva
      ? 'Predicción preventiva (lectura proyectada)'
      : 'Lectura real fuera de rango',
    parametro: parametro?.label ?? 'Calidad general del agua',
    parametroCodigo: codigo,
    accion: seleccion.accion,
    riesgo: seleccion.riesgo,
  }
}
