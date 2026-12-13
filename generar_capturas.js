const { chromium } = require('playwright')
const fs = require('fs')
const path = require('path')

const BASE_URL = process.env.BASE_URL || 'http://localhost:5173'
const API_URL = process.env.API_URL || 'http://localhost:8000/api/v1'
const OUT_DIR = path.join(__dirname, 'docs', 'img')
const CORREO = process.env.ADMIN_EMAIL || 'admin@itvh.edu.mx'
const PASSWORD = process.env.ADMIN_PASSWORD || 'Admin1234!'

const EXPECTED = [
  '01_login.png',
  '02_login_credenciales.png',
  '03_dashboard_general.png',
  '04_dashboard_estado.png',
  '05_dashboard_contadores.png',
  '06_dashboard_panel_calidad.png',
  '07_dashboard_medidores_echarts.png',
  '08_dashboard_tendencia.png',
  '09_dashboard_comparativa.png',
  '10_dashboard_humedales.png',
  '11_historial_general.png',
  '12_historial_filtros.png',
  '13_historial_tabla.png',
  '14_historial_exportar.png',
  '15_predictivo_general.png',
  '16_predictivo_selectores.png',
  '17_predictivo_entrenar.png',
  '18_predictivo_grafica.png',
  '19_predictivo_modelos.png',
  '20_predictivo_proyecciones.png',
  '21_alertas_general.png',
  '22_alertas_filtros.png',
  '23_alertas_tarjeta.png',
  '24_alertas_marcar_atendida.png',
  '25_estructura_general.png',
  '26_estructura_humedal.png',
  '27_estructura_nuevo_humedal.png',
  '28_estructura_nuevo_contenedor.png',
  '29_estructura_nuevo_nodo.png',
  '30_estructura_nuevo_sensor.png',
  '31_estructura_parametros_sensor.png',
  '32_configuracion_general.png',
  '33_configuracion_tarjetas.png',
  '34_configuracion_rangos.png',
  '35_configuracion_usuarios.png',
  '36_configuracion_nuevo_usuario.png',
]

const captured = []
const failures = []

function log(message) {
  process.stdout.write(`${message}\n`)
}

async function settle(page, extra = 1500) {
  await page.waitForLoadState('networkidle', { timeout: 30000 }).catch(() => {})
  await page.waitForTimeout(extra)
}

async function scrollElementToTop(page, locator) {
  const handle = await locator.first().elementHandle().catch(() => null)
  if (!handle) return
  await handle
    .evaluate((node) => node.scrollIntoView({ block: 'start', inline: 'nearest' }))
    .catch(() => {})
  await page.waitForTimeout(250)
}

async function applyOutline(locator) {
  const total = await locator.count().catch(() => 0)
  for (let index = 0; index < total; index += 1) {
    await locator
      .nth(index)
      .evaluate((element) => {
        element.style.outline = '3px solid #FF0000'
        element.style.outlineOffset = '3px'
      })
      .catch(() => {})
  }
}

async function clearOutline(locator) {
  const total = await locator.count().catch(() => 0)
  for (let index = 0; index < total; index += 1) {
    await locator
      .nth(index)
      .evaluate((element) => {
        element.style.outline = ''
        element.style.outlineOffset = ''
      })
      .catch(() => {})
  }
}

async function shot(page, filename, options = {}) {
  const { highlight = [], scrollTo = null, fullPage = false } = options
  try {
    if (scrollTo) {
      await scrollElementToTop(page, scrollTo)
    }
    for (const locator of highlight) {
      await applyOutline(locator)
    }
    await page.waitForTimeout(250)
    const target = path.join(OUT_DIR, filename)
    await page.screenshot({ path: target, fullPage })
    const stats = fs.statSync(target)
    if (!stats.size) {
      throw new Error('la imagen quedó vacía')
    }
    captured.push({ filename, bytes: stats.size })
    log(`  [ok] ${filename} (${Math.round(stats.size / 1024)} KB)`)
  } catch (error) {
    failures.push({ filename, error: error.message })
    log(`  [error] ${filename}: ${error.message}`)
  } finally {
    for (const locator of highlight) {
      await clearOutline(locator)
    }
  }
}

async function closeModal(page) {
  const overlay = page.locator('div.fixed.inset-0.z-50').last()
  const closeButton = overlay.locator('button').first()
  await closeButton.click().catch(() => {})
  await overlay.waitFor({ state: 'detached', timeout: 5000 }).catch(() => {})
  await page.waitForTimeout(300)
}

async function openAndCaptureModal(page, button, title, filename) {
  await button.click()
  await page.getByText(title, { exact: true }).waitFor({ state: 'visible', timeout: 15000 })
  await page.waitForTimeout(300)
  await shot(page, filename, {
    scrollTo: page.getByText(title, { exact: true }).first(),
    highlight: [page.locator('div.fixed.inset-0.z-50 form').first()],
  })
  await closeModal(page)
}

async function login(page) {
  log('Iniciando sesión y capturando pantalla de acceso...')
  await page.goto(`${BASE_URL}/login`, { waitUntil: 'networkidle' })
  await settle(page, 800)
  await page.locator('#correo').waitFor({ state: 'visible', timeout: 20000 })

  await shot(page, '01_login.png', { scrollTo: page.locator('form').first() })

  await page.fill('#correo', CORREO)
  await page.fill('#password', PASSWORD)
  await shot(page, '02_login_credenciales.png', {
    scrollTo: page.locator('form').first(),
    highlight: [
      page.locator('#correo'),
      page.locator('#password'),
      page.getByRole('button', { name: /Iniciar sesión/i }),
    ],
  })

  await page.getByRole('button', { name: /Iniciar sesión/i }).click()
  await Promise.race([
    page.waitForURL((url) => url.pathname === '/', { timeout: 20000 }),
    page
      .getByText(/Correo o contraseña incorrectos/i)
      .waitFor({ state: 'visible', timeout: 20000 })
      .then(() => {
        throw new Error('No se pudo iniciar sesión con las credenciales configuradas')
      }),
  ])
  await page.getByText('Panel de calidad del agua').waitFor({ state: 'visible', timeout: 20000 })
  await settle(page, 1800)
}

async function captureDashboard(page) {
  log('Capturando Dashboard...')
  await settle(page, 1500)

  await shot(page, '03_dashboard_general.png')

  await shot(page, '04_dashboard_estado.png', {
    highlight: [page.getByText(/API: v/).first().locator('..')],
  })

  const counterCards = [
    page.locator('div.bg-surface').filter({ hasText: 'Sistemas artificiales' }).first(),
    page.locator('div.bg-surface').filter({ hasText: 'Secciones / estanques' }).first(),
    page.locator('div.bg-surface').filter({ hasText: 'Dispositivos IoT activos' }).first(),
    page.locator('div.bg-surface').filter({ hasText: 'Lecturas físico-químicas' }).first(),
  ]
  await shot(page, '05_dashboard_contadores.png', {
    scrollTo: counterCards[0],
    highlight: counterCards,
  })

  await shot(page, '06_dashboard_panel_calidad.png', {
    scrollTo: page.getByText('Panel de calidad del agua', { exact: true }),
  })

  const gauges = [
    page.locator('div.rounded-2xl').filter({ hasText: 'pH del agua' }).first(),
    page.locator('div.rounded-2xl').filter({ hasText: 'Temperatura del agua' }).first(),
    page.locator('div.rounded-2xl').filter({ hasText: 'Conductividad / TDS' }).first(),
  ]
  await shot(page, '07_dashboard_medidores_echarts.png', {
    scrollTo: gauges[0],
    highlight: gauges,
  })

  await shot(page, '08_dashboard_tendencia.png', {
    scrollTo: page.getByText('Tendencia del parámetro', { exact: true }),
    highlight: [page.locator('select').first()],
  })

  await shot(page, '09_dashboard_comparativa.png', {
    scrollTo: page.getByText('Turbidez vs TDS', { exact: true }),
  })

  await shot(page, '10_dashboard_humedales.png', {
    scrollTo: page.getByText('Humedales Artificiales Registrados', { exact: true }),
  })
}

async function captureHistorial(page) {
  log('Capturando Historial de Mediciones...')
  await page.goto(`${BASE_URL}/historial`, { waitUntil: 'networkidle' })
  await page
    .getByRole('heading', { name: 'Historial de Mediciones', exact: true })
    .waitFor({ state: 'visible' })
  await settle(page, 1500)

  await shot(page, '11_historial_general.png')

  const parametroSelect = page.locator('select').nth(0)
  const limiteSelect = page.locator('select').nth(1)
  const buscador = page.locator('input[placeholder^="Buscar por"]')
  const exportar = page.getByRole('button', { name: /Exportar Reporte/i }).first()
  const actualizar = page.getByRole('button', { name: /^Actualizar$/ }).first()

  await shot(page, '12_historial_filtros.png', {
    scrollTo: parametroSelect,
    highlight: [parametroSelect, limiteSelect, buscador, exportar, actualizar],
  })

  await shot(page, '13_historial_tabla.png', {
    scrollTo: page.getByText('Registros de Detalle de Lectura', { exact: true }),
  })

  await shot(page, '14_historial_exportar.png', {
    scrollTo: exportar,
    highlight: [exportar],
  })
}

async function capturePredictivo(page) {
  log('Capturando Análisis Predictivo...')
  await page.goto(`${BASE_URL}/predictivo`, { waitUntil: 'networkidle' })
  await page
    .getByRole('heading', { name: 'Análisis Predictivo', exact: true })
    .waitFor({ state: 'visible' })
  await settle(page, 2000)

  await shot(page, '15_predictivo_general.png')

  const nodoSelect = page.locator('select').nth(0)
  const parametroSelect = page.locator('select').nth(1)
  const refrescar = page.locator('button[title="Actualizar datos"]').first()
  await shot(page, '16_predictivo_selectores.png', {
    scrollTo: nodoSelect,
    highlight: [nodoSelect, parametroSelect, refrescar],
  })

  const entrenar = page.getByRole('button', { name: /Entrenar y Generar Proyecciones/i }).first()
  if (await entrenar.count()) {
    await shot(page, '17_predictivo_entrenar.png', {
      scrollTo: entrenar,
      highlight: [entrenar],
    })
  } else {
    throw new Error('El botón de entrenamiento no está disponible para el usuario actual')
  }

  await shot(page, '18_predictivo_grafica.png', {
    scrollTo: page.getByText(/Curva histórica y proyección/).first(),
  })

  await shot(page, '19_predictivo_modelos.png', {
    scrollTo: page.getByText('Modelos de Machine Learning', { exact: true }),
  })

  await shot(page, '20_predictivo_proyecciones.png', {
    scrollTo: page.getByText('Proyecciones generadas', { exact: true }),
  })
}

async function captureAlertas(page) {
  log('Capturando Módulo de Alertas...')
  await page.goto(`${BASE_URL}/alertas`, { waitUntil: 'networkidle' })
  await page
    .getByRole('heading', { name: 'Módulo de Alertas', exact: true })
    .waitFor({ state: 'visible' })
  await settle(page, 1500)

  await shot(page, '21_alertas_general.png')

  const estadoSelect = page.locator('select').first()
  const actualizar = page.getByRole('button', { name: /^Actualizar$/ }).first()
  await shot(page, '22_alertas_filtros.png', {
    scrollTo: estadoSelect,
    highlight: [estadoSelect, actualizar],
  })

  const primeraTarjeta = page.getByText(/fuera de rango/i).first()
  if (await primeraTarjeta.count()) {
    await shot(page, '23_alertas_tarjeta.png', { scrollTo: primeraTarjeta })
  } else {
    await shot(page, '23_alertas_tarjeta.png')
  }

  const marcarAtendida = page.getByRole('button', { name: /Marcar Atendida/i }).first()
  if (await marcarAtendida.count()) {
    await shot(page, '24_alertas_marcar_atendida.png', {
      scrollTo: marcarAtendida,
      highlight: [marcarAtendida],
    })
  } else {
    await shot(page, '24_alertas_marcar_atendida.png', {
      scrollTo: page.getByText('Módulo de Alertas', { exact: true }),
    })
  }
}

async function captureEstructura(page) {
  log('Capturando Humedales y Nodos...')
  await page.goto(`${BASE_URL}/estructura`, { waitUntil: 'networkidle' })
  await page
    .getByRole('heading', { name: 'Humedales y Nodos', exact: true })
    .waitFor({ state: 'visible' })
  await settle(page, 1500)

  await shot(page, '25_estructura_general.png')

  const contenedoresHeading = page.getByText(/^Contenedores \(/).first()
  if (await contenedoresHeading.count()) {
    await shot(page, '26_estructura_humedal.png', { scrollTo: contenedoresHeading })
  } else {
    await shot(page, '26_estructura_humedal.png')
  }

  const nuevoHumedal = page.getByRole('button', { name: /Nuevo Humedal/i }).first()
  if (await nuevoHumedal.count()) {
    await openAndCaptureModal(page, nuevoHumedal, 'Nuevo humedal', '27_estructura_nuevo_humedal.png')
  }

  const nuevoContenedor = page.getByRole('button', { name: /^Contenedor$/ }).first()
  if (await nuevoContenedor.count()) {
    await openAndCaptureModal(
      page,
      nuevoContenedor,
      'Nuevo contenedor',
      '28_estructura_nuevo_contenedor.png',
    )
  }

  const nuevoNodo = page.getByRole('button', { name: /^Nodo$/ }).first()
  if (await nuevoNodo.count()) {
    await openAndCaptureModal(page, nuevoNodo, 'Nuevo nodo', '29_estructura_nuevo_nodo.png')
  }

  const nuevoSensor = page.getByRole('button', { name: /^Sensor$/ }).first()
  if (await nuevoSensor.count()) {
    await openAndCaptureModal(page, nuevoSensor, 'Nuevo sensor', '30_estructura_nuevo_sensor.png')
  }

  await captureSensorParams(page)
}

async function captureSensorParams(page) {
  const token = await page.evaluate(() => localStorage.getItem('humedales_token'))
  const auth = { Authorization: `Bearer ${token}` }

  const nodosResponse = await page.request.get(`${API_URL}/nodos`, { headers: auth })
  const nodos = await nodosResponse.json()
  const parametrosResponse = await page.request.get(`${API_URL}/parametros`, { headers: auth })
  const parametros = await parametrosResponse.json()

  const nodeId = Array.isArray(nodos) && nodos.length ? nodos[0].nod_id : 1
  const parametro =
    (Array.isArray(parametros) &&
      parametros.find((item) => String(item.par_codigo).toUpperCase() === 'PH')) ||
    (Array.isArray(parametros) && parametros.length ? parametros[0] : null)
  const parId = parametro ? parametro.par_id : 1

  const fakeSensor = {
    sen_id: 9001,
    sen_nod_id: nodeId,
    sen_tipo: 'Sonda multiparamétrica',
    sen_modelo: 'DEMO-MP',
    sen_unidad: parametro?.par_unidad_ref ?? 'pH',
    sen_fabricante: 'ITVH',
    sen_numero_serie: 'DEMO-001',
    sen_fecha_instalacion: '2026-12-01',
    sen_activo: true,
    sen_creado_at: '2026-12-01T10:00:00',
  }

  const fakeLink = {
    senpar_id: 9001,
    senpar_sen_id: 9001,
    senpar_par_id: parId,
    senpar_unidad: parametro?.par_unidad_ref ?? 'pH',
    senpar_resolucion: 0.01,
    senpar_minimo: parametro?.par_minimo ?? 6.5,
    senpar_maximo: parametro?.par_maximo ?? 8.5,
    senpar_activo: true,
  }

  await page.route('**/api/v1/sensores', async (route) => {
    if (route.request().method() !== 'GET') {
      await route.continue()
      return
    }
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify([fakeSensor]),
    })
  })

  await page.route('**/api/v1/sensores/9001/parametros', async (route) => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify([fakeLink]),
    })
  })

  try {
    await page.reload({ waitUntil: 'networkidle' })
    await settle(page, 1500)

    const parametrosButton = page.getByRole('button', { name: /^Parámetros$/ }).first()
    await parametrosButton.waitFor({ state: 'visible', timeout: 15000 })
    await parametrosButton.scrollIntoViewIfNeeded()
    await parametrosButton.click()

    const modalTitle = page.getByText('Parámetros del sensor #9001', { exact: true })
    await modalTitle.waitFor({ state: 'visible', timeout: 15000 })
    await page.waitForTimeout(400)

    await shot(page, '31_estructura_parametros_sensor.png', {
      scrollTo: modalTitle,
      highlight: [page.locator('div.fixed.inset-0.z-50 > div').first()],
    })

    await closeModal(page)
  } finally {
    await page.unroute('**/api/v1/sensores')
    await page.unroute('**/api/v1/sensores/9001/parametros')
  }
}

async function captureConfiguracion(page) {
  log('Capturando Configuración del Sistema...')
  await page.goto(`${BASE_URL}/configuracion`, { waitUntil: 'networkidle' })
  await page
    .getByRole('heading', { name: 'Configuración del Sistema', exact: true })
    .waitFor({ state: 'visible' })
  await settle(page, 1500)

  await shot(page, '32_configuracion_general.png')

  const tarjetaApi = page
    .locator('div.bg-surface.rounded-2xl')
    .filter({ hasText: 'Servidor Backend FastAPI' })
    .first()
  const tarjetaDb = page
    .locator('div.bg-surface.rounded-2xl')
    .filter({ hasText: 'Base de Datos PostgreSQL' })
    .first()

  await shot(page, '33_configuracion_tarjetas.png', {
    scrollTo: tarjetaApi,
    highlight: [tarjetaApi, tarjetaDb],
  })

  await shot(page, '34_configuracion_rangos.png', {
    scrollTo: page.getByText('Rangos de alerta por parámetro', { exact: true }),
  })

  await shot(page, '35_configuracion_usuarios.png', {
    scrollTo: page.getByText('Administración de usuarios', { exact: true }),
  })

  const nuevoUsuarioForm = page.locator('form').filter({ hasText: 'Nuevo usuario' }).first()
  await shot(page, '36_configuracion_nuevo_usuario.png', {
    scrollTo: nuevoUsuarioForm,
    highlight: [nuevoUsuarioForm],
  })
}

async function main() {
  fs.mkdirSync(OUT_DIR, { recursive: true })

  log('Iniciando generación de capturas...')
  log(`  Frontend: ${BASE_URL}`)
  log(`  API:      ${API_URL}`)
  log(`  Salida:   ${OUT_DIR}`)

  const browser = await chromium.launch({ headless: true })
  const context = await browser.newContext({
    viewport: { width: 1920, height: 1080 },
    deviceScaleFactor: 1,
    colorScheme: 'dark',
  })
  const page = await context.newPage()

  try {
    await login(page)
    await captureDashboard(page)
    await captureHistorial(page)
    await capturePredictivo(page)
    await captureAlertas(page)
    await captureEstructura(page)
    await captureConfiguracion(page)
  } catch (error) {
    failures.push({ filename: 'flujo-general', error: error.message })
    log(`  [error] flujo general: ${error.message}`)
  } finally {
    await context.close()
    await browser.close()
  }

  const missing = EXPECTED.filter((filename) => !fs.existsSync(path.join(OUT_DIR, filename)))
  const totalBytes = captured.reduce((acc, item) => acc + item.bytes, 0)

  log('')
  log('Resumen')
  log(`  Capturas generadas: ${captured.length}/${EXPECTED.length}`)
  log(`  Tamaño total:       ${Math.round(totalBytes / 1024)} KB`)
  if (missing.length) {
    log(`  Faltantes:          ${missing.join(', ')}`)
  }
  if (failures.length) {
    log('  Errores:')
    for (const failure of failures) {
      log(`    - ${failure.filename}: ${failure.error}`)
    }
  }

  if (missing.length || failures.length) {
    process.exitCode = 1
  } else {
    log('  Todas las capturas se generaron correctamente.')
  }
}

main().catch((error) => {
  console.error(error)
  process.exit(1)
})
