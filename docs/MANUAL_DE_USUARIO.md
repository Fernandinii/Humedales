================================================================================
                 HUMEDALES WEB - MANUAL DE USUARIO
        Sistema de Gestion e Interpretacion de Calidad del Agua
                    Instituto Tecnologico de Villahermosa (ITVH)
                          Laboratorio Ambiental
================================================================================

Version del documento : 1.0
Dirigido a            : Administrador, Investigador y Tecnico del Laboratorio
                        Ambiental del ITVH
Alcance               : Uso operativo de la interfaz web actual del sistema
                        Humedales Web (frontend React + API FastAPI).
Ultima actualizacion  : Diciembre de 2026


================================================================================
1. INTRODUCCION Y PROPOSITO DEL SISTEMA
================================================================================

Humedales Web es una plataforma web para la gestion e interpretacion de la
calidad del agua en humedales artificiales monitoreados con dispositivos IoT.
El sistema recibe lecturas fisico-quimicas de nodos de monitoreo, las almacena
en PostgreSQL, las clasifica frente a umbrales configurables, genera alertas y
ofrece herramientas de analisis historico y predictivo.

El sistema cubre las siguientes funciones principales:

  - Autenticacion de usuarios con roles diferenciados (JWT + RBAC).
  - Panel general (Dashboard) con indicadores, medidores instantaneos,
    tendencias y comparativas de calidad del agua.
  - Historial de mediciones con filtros, busqueda y exportacion a CSV/Excel.
  - Analisis predictivo con modelos de regresion temporal (Machine Learning).
  - Gestion de alertas por lectura real y alertas preventivas generadas por ML.
  - Administracion de la estructura fisica: humedales, contenedores, nodos IoT,
    sensores fisicos y umbrales especificos por sensor.
  - Configuracion de rangos globales por parametro y administracion de usuarios.

La informacion que se muestra proviene de la base de datos PostgreSQL
"humedales_db" y de la API REST que expone el backend FastAPI. La interfaz se
actualiza automaticamente mediante consultas periodicas (polling), por lo que
no es necesario recargar la pagina para ver datos nuevos.


================================================================================
2. PERFILES DE USUARIO Y PERMISOS
================================================================================

El sistema tiene tres roles creados por el script de inicializacion
(backend/scripts/seed_auth.py):

  Administrador
  Investigador
  Tecnico

A continuacion se describe que puede hacer cada perfil dentro de la interfaz y
que restricciones aplica el backend.


--------------------------------------------------------------------------------
2.1 ADMINISTRADOR
--------------------------------------------------------------------------------

  Descripcion oficial del rol:
    "Acceso total al sistema y administracion de usuarios".

  Puede:
    - Iniciar sesion y consultar todas las pantallas.
    - Crear y editar Humedales.
    - Crear y editar Contenedores.
    - Crear y editar Nodos IoT.
    - Crear y editar Sensores fisicos.
    - Vincular parametros a sensores y editar sus umbrales especificos
      (unidad, resolucion, minimo, maximo y estado activo).
    - Editar los rangos globales de los parametros (unidad de referencia,
      minimo y maximo).
    - Entrenar modelos de analisis predictivo y generar proyecciones.
    - Consultar modelos y predicciones generadas.
    - Consultar el historial de mediciones y exportarlo a CSV.
    - Consultar alertas y marcarlas como atendidas.
    - Crear usuarios, asignarles rol y activarlos o desactivarlos.
    - Consultar el catalogo de roles.
    - Ver los estados de salud de la API y de la base de datos.

  Restricciones:
    - No existe en la interfaz una opcion para eliminar usuarios, humedales,
      contenedores, nodos ni sensores. En su lugar se usa el campo "Activo".
    - No existe en la interfaz una opcion para restablecer contrasenas de otros
      usuarios; el backend si lo permite mediante la API (campo usr_password en
      PATCH /api/v1/usuarios/{usr_id}).


--------------------------------------------------------------------------------
2.2 INVESTIGADOR
--------------------------------------------------------------------------------

  Descripcion oficial del rol:
    "Gestion de infraestructura, sensores y parametros".

  Puede:
    - Iniciar sesion y consultar todas las pantallas operativas.
    - Crear y editar Humedales.
    - Crear y editar Contenedores.
    - Crear y editar Nodos IoT.
    - Crear y editar Sensores fisicos.
    - Vincular parametros a sensores y editar umbrales especificos.
    - Editar los rangos globales de los parametros.
    - Entrenar modelos predictivos y generar proyecciones.
    - Consultar modelos, predicciones, historial y alertas.
    - Marcar alertas como atendidas.

  Restricciones:
    - No puede administrar usuarios ni consultar el listado de roles desde la
      interfaz. La seccion "Administracion de usuarios" solo se muestra al
      Administrador.
    - Las llamadas a GET /api/v1/usuarios y GET /api/v1/roles responden 403
      para este rol.


--------------------------------------------------------------------------------
2.3 TECNICO DEL LABORATORIO AMBIENTAL
--------------------------------------------------------------------------------

  Descripcion oficial del rol:
    "Consulta de informacion y seguimiento de alertas".

  Puede:
    - Iniciar sesion y consultar el Dashboard.
    - Consultar el historial de mediciones y exportarlo a CSV.
    - Consultar el analisis predictivo, los modelos y las proyecciones ya
      generadas.
    - Consultar la estructura de humedales, contenedores, nodos y sensores.
    - Consultar los rangos de parametros (en modo solo lectura).
    - Consultar alertas y marcarlas como atendidas.
    - Cambiar entre modo oscuro y modo claro.

  Restricciones:
    - No puede crear ni editar humedales, contenedores, nodos, sensores ni
      vinculos sensor-parametro. Los botones de alta y edicion no se muestran.
    - No puede editar rangos globales de parametros; los campos aparecen
      deshabilitados y con la etiqueta "Solo lectura".
    - No puede entrenar modelos. El boton "Entrenar y Generar Proyecciones" no
      se muestra y el backend responde 403 si se invoca directamente.
    - No puede administrar usuarios ni roles.
    - No puede modificar la estructura fisica ni los umbrales de sensores.

  Nota sobre alertas:
    El endpoint de "marcar atendida" no restringe por rol en el backend. La
    interfaz permite la accion a cualquier usuario autenticado que tenga acceso
    a la pantalla de Alertas.


--------------------------------------------------------------------------------
2.4 RESUMEN DE PERMISOS POR MODULO
--------------------------------------------------------------------------------

  Modulo / accion                     Admin   Investigador   Tecnico
  ----------------------------------  ------  -------------  --------
  Dashboard (consulta)                  Si         Si           Si
  Historial (consulta + CSV)            Si         Si           Si
  Predictivo (consulta)                 Si         Si           Si
  Predictivo (entrenar)                 Si         Si           No
  Alertas (consultar/atender)           Si         Si           Si
  Estructura (consultar)                Si         Si           Si
  Estructura (crear/editar)             Si         Si           No
  Sensores y umbrales por sensor        Si         Si           No
  Parametros globales (editar)          Si         Si           No
  Usuarios y roles (administrar)        Si         No           No
  Configuracion (consulta)              Si         Si           Si


================================================================================
3. INICIO DE SESION (/login)

![Pantalla de inicio de sesión](img/01_login.png)

================================================================================

3.1 ACCESO A LA PANTALLA

  1. Abra un navegador web moderno (Chrome, Edge, Firefox o Safari).
  2. Ingrese a la URL donde este publicado el frontend. En desarrollo local
     normalmente es:

       http://localhost:5173

  3. Si no tiene una sesion activa, el sistema redirige automaticamente a:

       http://localhost:5173/login

3.2 CREDENCIALES INICIALES

![Formulario de inicio de sesión con credenciales](img/02_login_credenciales.png)


  El script de inicializacion crea un usuario administrador con estas
  credenciales:

    Correo electronico : admin@itvh.edu.mx
    Contrasena         : Admin1234!

  Estas credenciales tambien se muestran en la parte inferior de la pantalla de
  inicio de sesion. Se recomienda cambiarlas despues de la primera puesta en
  marcha.

3.3 PASOS PARA INICIAR SESION

  1. En el campo "Correo electronico" escriba el correo del usuario.
     El correo no distingue mayusculas de minusculas.
  2. En el campo "Contrasena" escriba la contrasena.
  3. Pulse el boton "Iniciar sesion".
  4. Mientras se valida, el boton muestra el texto "Verificando...".
  5. Si las credenciales son correctas, el sistema abre el Dashboard (/).
  6. Si son incorrectas, aparece un mensaje en rojo con el texto
     "Correo o contrasena incorrectos".

3.4 SESION, EXPIRACION Y CIERRE

  - Al iniciar sesion, el navegador guarda el token JWT y los datos del usuario
    en el almacenamiento local (localStorage).
  - El token tiene una vigencia de 120 minutos (2 horas). Al expirar, la
    siguiente peticion a la API falla y el sistema elimina la sesion; vuelva a
    iniciar sesion.
  - Al recargar la pagina, el sistema valida la sesion contra el endpoint
    /api/v1/auth/me. Mientras lo hace muestra "Verificando sesion...".
  - Para cerrar sesion, use el boton "Cerrar sesion" en la parte inferior del
    menu lateral. El sistema borra el token y regresa a /login.
  - Si un administrador desactiva un usuario, ese usuario ya no podra iniciar
    sesion ni continuar usando un token vigente.


================================================================================
4. DASHBOARD PRINCIPAL (/)

![Dashboard principal](img/03_dashboard_general.png)

================================================================================

4.1 PROPOSITO

  El Dashboard es la vista general del sistema. Presenta el estado de
  comunicacion con la API y la base de datos, los contadores generales, los
  medidores instantaneos de calidad del agua, las graficas de tendencia y la
  lista de humedales registrados.

  Todos los bloques se actualizan automaticamente cada 10 segundos. El boton
  "Actualizar" fuerza una recarga inmediata de todas las consultas.

4.2 BARRA DE ESTADO (SALUD DEL SISTEMA)

![Indicador de estado de la API y la base de datos](img/04_dashboard_estado.png)


  En la esquina superior derecha se muestra una insignia:

    - Verde: "API: v1.0.0 | DB: connected"
      Indica que la API responde y que la base de datos esta conectada.

    - Roja: "Desconectado de API"
      Indica que no se pudo consultar /api/v1/health. Revise que el backend
      FastAPI este ejecutandose en http://localhost:8000.

    - Gris: "Verificando sistema..."
      La consulta inicial aun esta en curso.

  Si hay un error de comunicacion, aparece ademas una franja roja con el
  mensaje "No se pudo establecer comunicacion con el servidor" y el detalle
  tecnico. En ese caso confirme la URL de la API y el estado del backend.

4.3 TARJETAS DE CONTADORES

![Tarjetas de contadores generales](img/05_dashboard_contadores.png)


  El Dashboard muestra cuatro tarjetas:

    Humedales
      Numero de registros en la tabla humedal. Texto: "Sistemas artificiales".

    Contenedores
      Numero de registros en la tabla contenedor. Texto: "Secciones /
      estanques".

    Nodos de Monitoreo
      Numero de registros en la tabla nodo. Texto: "Dispositivos IoT activos".

    Mediciones Registradas
      Total de filas en la tabla lectura. Texto: "Lecturas fisico-quimicas".

  Estos contadores reflejan todos los registros existentes, no solo los
  activos ni los de las ultimas horas.

4.4 PANEL DE CALIDAD DEL AGUA

![Panel de calidad del agua con medidores y gráficas](img/06_dashboard_panel_calidad.png)


  Debajo de los contadores se encuentra el "Panel de calidad del agua", que
  incluye medidores instantaneos (gauges) y dos graficas.

  4.4.1 Medidores instantaneos (WaterGauge)

![Medidores instantáneos construidos con ECharts](img/07_dashboard_medidores_echarts.png)


    Se muestran tres medidores construidos con Apache ECharts:

      - pH del agua
          Escala visual 0 a 14.
          Franja optima resaltada en verde: 6.5 a 8.5.
          Valor con 2 decimales.

      - Temperatura del agua
          Escala visual 0 a 45 grados Celsius.
          Rango operativo resaltado en verde: 18 a 30 grados Celsius.
          Valor con 1 decimal.

      - Conductividad / TDS
          Si hay conductividad disponible, muestra conductividad electrica
          en microsiemens por centimetro (uS/cm), escala 0 a 2000 y franja
          optima 200 a 1000.
          Si no hay conductividad pero si TDS, muestra "Solidos disueltos
          (TDS)" en ppm, escala 0 a 1000 y franja optima 0 a 500.

    Cada medidor muestra una etiqueta de estado:

      - "Optimo" (verde): el valor esta dentro de la franja optima.
      - "Fuera de rango" (rojo): el valor esta fuera de la franja.
      - "Sin datos" (gris): no hay lecturas recientes del parametro.

    Importante: las franjas optimas de los medidores son valores visuales
    predefinidos en la interfaz. Los umbrales que generan estados de
    "fuera_rango" y alertas reales son los configurados en el parametro o en el
    sensor, no la franja visual del medidor.

  4.4.2 Grafica "Tendencia del parametro" (QualityTrendChart)

![Gráfica de tendencia del parámetro con umbrales](img/08_dashboard_tendencia.png)


    - Muestra la serie historica de las lecturas recibidas.
    - Puede cambiar de parametro con el selector: pH, Temperatura, Turbidez,
      Solidos disueltos (TDS) o Conductividad.
    - La linea se dibuja suavizada y con area de relleno.
    - Se agregan dos lineas punteadas de umbral: minimo y maximo. Estos valores
      se toman de la configuracion global del parametro (tabla parametro). Si
      el parametro no tiene rango configurado, se usan valores por defecto de
      la interfaz.
    - El eje horizontal es de tipo tiempo y se puede hacer zoom con la rueda
      del raton o gesto equivalente.
    - El tooltip muestra fecha, valor y rango.

  4.4.3 Grafica "Turbidez vs TDS" (QualityComparisonChart)

![Gráfica comparativa de turbidez y TDS](img/09_dashboard_comparativa.png)


    - Muestra una comparativa de barras de los ultimos 8 registros que tengan
      turbidez o TDS.
    - Usa dos ejes verticales: NTU para turbidez y ppm para TDS.
    - Permite comparar visualmente ambas variables en el tiempo.
    - Si no hay lecturas de turbidez ni TDS, muestra "Sin lecturas de turbidez
      o TDS.".

  4.4.4 Datos utilizados

    - El panel consume las ultimas 150 lecturas de la tabla lectura mediante
      GET /api/v1/mediciones/graficas?limit=150.
    - Muestra "Ultima lectura: <fecha>" con formato en espanol, por ejemplo
      "2 dic 2026, 10:30 a.m.".
    - Si no hay lecturas, muestra "Sin lecturas registradas".

4.5 LISTADO DE HUMEDALES REGISTRADOS

![Listado de humedales registrados en el Dashboard](img/10_dashboard_humedales.png)


  En la parte inferior del Dashboard se listan los humedales en tarjetas. Cada
  tarjeta muestra:

    - Nombre del humedal.
    - Etiqueta "Activo" o "Inactivo".
    - Descripcion (o "Sin descripcion detallada.").
    - Ubicacion, si esta registrada.
    - Coordenadas (latitud, longitud), si ambas estan registradas.

  Si no hay humedales, se muestra un mensaje indicando que la tabla humedal
  esta vacia o no hay registros. Para crear uno, vaya a la pantalla
  "Humedales y Nodos" (solo Administrador o Investigador).


================================================================================
5. HISTORIAL DE MEDICIONES (/historial)

![Pantalla de Historial de Mediciones](img/11_historial_general.png)

================================================================================

5.1 PROPOSITO

  Permite consultar los detalles de las lecturas fisico-quimicas almacenadas,
  filtrarlas, buscarlas y exportarlas a un archivo CSV compatible con Excel.

  La pantalla lee los datos de la tabla detalle_lectura (modelo EAV) y los
  presenta una fila por parametro medido. Cada lectura de paquete puede producir
  varios registros de detalle, uno por parametro.

5.2 CONTROLES DISPONIBLES

![Filtros, buscador y botones del Historial](img/12_historial_filtros.png)


  - Selector "Todos los parametros" / parametro
      Filtra por un parametro del catalogo activo (pH, temperatura, turbidez,
      TDS, conductividad, oxigeno, salinidad, resistividad o potencial).
      Al elegir uno, el backend recibe par_id y devuelve solo ese parametro.

  - Selector de cantidad de registros
      Opciones: 50, 100, 200 o 500 registros.
      Valor inicial: 100.

  - Buscador de texto
      Filtra en el navegador sobre los registros ya cargados. Busca en:
        - Nombre del parametro.
        - Codigo del parametro.
        - Valor numerico o de texto.
      No distingue mayusculas de minusculas.

  - Boton "Exportar Reporte (CSV)"
      Genera y descarga un archivo CSV con los registros actualmente
      filtrados por el buscador. Si no hay registros, el boton esta
      deshabilitado.

  - Boton "Actualizar"
      Fuerza la recarga inmediata de parametros y detalles.

  - Actualizacion automatica
      La pantalla se refresca cada 10 segundos.

5.3 FILTRO POR NODO

  El endpoint del backend acepta el parametro nod_id para filtrar por nodo.
  Sin embargo, la version actual de la pantalla de Historial no muestra un
  selector de nodo; solo expone filtro por parametro, cantidad de registros y
  busqueda de texto. Si necesita filtrar por nodo, use la API directamente o
  solicite la ampliacion de la interfaz.

5.4 TABLA DE RESULTADOS

![Tabla de resultados del Historial](img/13_historial_tabla.png)


  Columnas mostradas:

    ID Detalle
      Identificador det_id del registro de detalle_lectura.

    Parametro
      Nombre del parametro y, entre parentesis, su codigo. Si no se encuentra
      el nombre, muestra "Parametro #<id>".

    Valor
      Valor numerico con 2 decimales si existe; si no, valor de texto; si no,
      "Si" o "No" para valores booleanos.

    Unidad
      Unidad registrada para el detalle (por ejemplo pH, grados C, NTU, ppm,
      uS/cm) o "-" si no tiene.

    Estado
      Estado calculado al momento de la ingesta. Los valores principales son:
        - valido     : el valor esta dentro del rango permitido.
        - fuera_rango: el valor esta por debajo del minimo o por encima del
                       maximo permitido.
      La interfaz tambien considera como normales los estados "ok" y "normal"
      para compatibilidad. Los estados distintos de valido/ok se muestran con
      color ambar.

    Fecha / Hora
      Fecha de creacion del detalle (det_creado_at) en formato local, o "N/D"
      si no esta disponible.

  En la cabecera de la tabla se indica el numero de resultados mostrados.

5.5 EXPORTACION CSV PARA EXCEL

![Botón de exportación a CSV resaltado](img/14_historial_exportar.png)


  El archivo se genera en el navegador, sin enviar datos a otro servidor.

  - Nombre del archivo:
      reporte_mediciones_AAAA-MM-DD.csv
      Ejemplo: reporte_mediciones_2026-12-02.csv

  - Codificacion:
      UTF-8 con BOM, para que Excel reconozca correctamente acentos y
      caracteres especiales.

  - Separador:
      Coma (,). Los valores que contienen comas, comillas o saltos de linea se
      escapan correctamente.

  - Columnas exportadas:
      ID Detalle, Parametro, Codigo, Valor, Unidad, Estado, Fecha / Hora.

  - Alcance:
      Se exportan unicamente las filas visibles despues del filtro de busqueda
      y del filtro de parametro aplicado. El limite de registros tambien
      aplica.

  Pasos recomendados:
    1. Seleccione el parametro y la cantidad de registros.
    2. Escriba un termino de busqueda si desea acotar.
    3. Pulse "Exportar Reporte (CSV)".
    4. Abra el archivo con Excel o LibreOffice Calc.
    5. Si Excel muestra los acentos incorrectos, use "Datos > Desde texto/CSV"
       y seleccione codificacion UTF-8.

5.6 CASOS SIN DATOS

  Si no hay registros, la tabla muestra "No se encontraron registros de
  mediciones." y sugiere verificar los filtros o la existencia de datos en la
  tabla detalle_lectura.


================================================================================
6. ANALISIS PREDICTIVO (/predictivo)

![Pantalla de Análisis Predictivo](img/15_predictivo_general.png)

================================================================================

6.1 PROPOSITO

  La pantalla de Analisis Predictivo permite visualizar la serie historica de
  un parametro y su proyeccion futura generada por modelos de regresion
  temporal. Tambien permite entrenar nuevos modelos (solo Administrador e
  Investigador) y consultar el catalogo de modelos y las predicciones
  almacenadas.

6.2 SELECTORES SUPERIORES

![Selectores de nodo, parámetro y recarga](img/16_predictivo_selectores.png)


  - Selector de nodo
      Lista todos los nodos registrados con el formato
      "CODIGO . Nombre". Si no hay nodos, muestra "Sin nodos".
      Al cambiar de nodo se consultan sus predicciones e historial.

  - Selector de parametro
      Opciones fijas de la interfaz: pH, Temperatura, Turbidez, TDS y
      Conductividad. El parametro seleccionado controla la grafica y la tabla
      de proyecciones.

  - Boton de recarga (icono de refresco)
      Vuelve a consultar modelos, predicciones e historial.

  - Boton "Entrenar y Generar Proyecciones"
      Solo visible para Administrador e Investigador. Entrena modelos para el
      nodo seleccionado y genera proyecciones.

6.3 COMO ENTRENAR MODELOS

![Botón Entrenar y Generar Proyecciones resaltado](img/17_predictivo_entrenar.png)


  Requisitos:
    - Haber iniciado sesion como Administrador o Investigador.
    - Que el nodo tenga al menos 2 lecturas historicas por parametro. Si un
      parametro tiene menos, se omite y se informa en el resultado.
    - Que los parametros esten activos en el catalogo.

  Pasos:
    1. Seleccione el nodo en el selector.
    2. Pulse "Entrenar y Generar Proyecciones".
    3. Espere mientras el boton muestra "Entrenando...".
    4. Al finalizar aparece un panel verde "Entrenamiento completado" con:
         - Cantidad de modelos entrenados.
         - Cantidad de proyecciones generadas.
         - Cantidad de alertas preventivas generadas.
         - Detalle por parametro: estado (entrenado, omitido o error),
           mensaje, R2, intervalo estimado, predicciones y alertas.
    5. Las tablas de modelos y proyecciones se actualizan automaticamente.

  Comportamiento real del boton:
    - La interfaz envia nod_id y horizonte = 12.
    - No envia una lista de parametros, por lo que el backend entrena los cinco
      parametros por defecto: PH, TEMPERATURA, TURBIDEZ, TDS y CONDUCTIVIDAD.
    - El resultado puede incluir parametros omitidos si no hay suficientes
      lecturas.

  Interpretacion del resultado:
    - "entrenado": el modelo se creo y se guardaron proyecciones.
    - "omitido": no habia suficientes lecturas o el parametro no existe/esta
      inactivo.
    - "error": ocurrio un problema controlado al entrenar ese parametro; los
      demas parametros pueden haberse entrenado correctamente.

6.4 GRAFICA "CURVA HISTORICA Y PROYECCION"

![Gráfica de curva histórica y proyección](img/18_predictivo_grafica.png)


  La grafica combina dos series:

    - Historico real (linea solida del color del parametro)
        Ultimas 200 lecturas del nodo para el parametro seleccionado.

    - Proyeccion (linea punteada ambar)
        Valores futuros devueltos por el modelo. La linea se conecta con el
        ultimo punto historico para mantener continuidad visual.

  Elementos adicionales:
    - Lineas punteadas rojas de minimo y maximo del parametro, si estan
      configurados.
    - Tooltip con fecha, valor y unidad.
    - Leyenda "Historico" y "Proyeccion".
    - Eje horizontal temporal.

  Si no hay datos historicos ni proyecciones, se muestra un mensaje. Si el
  usuario puede entrenar, se sugiere usar el boton de entrenamiento; si no,
  sugiere solicitar el modelo a un Administrador o Investigador.

6.5 TARJETAS RESUMEN

  - Modelos registrados: total de filas en modelo_ml.
  - Proyecciones: cantidad de predicciones del nodo y parametro seleccionados.
  - Confianza promedio: promedio de pre_confianza de las proyecciones, en
    porcentaje con un decimal.
  - Fuera de rango: cantidad de proyecciones cuyo valor esta fuera del minimo o
    maximo global del parametro.

6.6 INDICE DE CONFIANZA

  Cada proyeccion tiene un valor de confianza entre 0 y 1 (0% a 100%). Se
  calcula a partir de:

    - La calidad del ajuste del modelo (R2).
    - La cantidad de muestras historicas disponibles (hasta 24 muestras).
    - Un factor de decaimiento de 0.985 por cada intervalo proyectado, de modo
      que las proyecciones mas lejanas tienen menor confianza.

  En la tabla de proyecciones la confianza se muestra como barra y porcentaje:

    - Verde: confianza >= 70%.
    - Ambar: confianza >= 40% y < 70%.
    - Rojo: confianza < 40%.

  Una confianza baja no significa que el dato sea invalido, sino que la
  proyeccion es menos confiable. Interprete siempre la curva junto con el
  historico reciente y las alertas.

6.7 TABLA "MODELOS DE MACHINE LEARNING"

![Tabla de modelos de Machine Learning](img/19_predictivo_modelos.png)


  Columnas:

    - Modelo: nombre del modelo y descripcion.
    - Version: version con formato vAAAAMMDDHHMMSS.
    - Algoritmo: "Ridge (regresion con rezagos temporales)" o
      "Ridge (tendencia temporal)".
    - Entrenado: fecha y hora de entrenamiento.
    - Estado: Activo o Inactivo.
    - Artefacto: ruta relativa del archivo .joblib, por ejemplo
      ml_models/pred_NODO-DEMO-01_PH.joblib.

  Si no hay modelos, muestra "Aun no hay modelos entrenados en la tabla
  modelo_ml.".

6.8 TABLA "PROYECCIONES GENERADAS"

![Tabla de proyecciones generadas](img/20_predictivo_proyecciones.png)


  Columnas:

    - Fecha objetivo: momento futuro al que corresponde la prediccion.
    - Valor predicho: valor numerico con 3 decimales. Si esta fuera del rango
      global se marca con la etiqueta "fuera de rango" en rojo.
    - Unidad: unidad de referencia del parametro.
    - Confianza: barra y porcentaje.
    - Modelo: identificador del modelo (pre_mod_id).
    - Generado: fecha y hora en que se genero la prediccion.

  Las proyecciones se reemplazan cada vez que se reentrena el mismo nodo y
  parametro, de modo que la tabla siempre muestra la version mas reciente.

6.9 ALERTAS PREVENTIVAS

  Si alguna proyeccion queda fuera del rango global del parametro, el sistema
  genera una alerta preventiva de tipo "prediccion_fuera_rango". Estas alertas
  aparecen en el modulo de Alertas y pueden marcarse como atendidas. Antes de
  un nuevo entrenamiento, el sistema elimina las alertas preventivas pendientes
  del mismo parametro y nodo para evitar duplicados.


================================================================================
7. MODULO DE ALERTAS (/alertas)

![Módulo de Alertas](img/21_alertas_general.png)

================================================================================

7.1 PROPOSITO

  Centraliza las anomalias detectadas por el sistema. Existen dos origenes:

    - Alertas por lectura real
        Se generan durante la ingesta cuando un valor medido queda fuera del
        rango permitido. Tipo: "fuera_de_rango".

    - Alertas preventivas por Machine Learning
        Se generan al entrenar modelos, cuando una proyeccion futura queda
        fuera del rango global del parametro. Tipo: "prediccion_fuera_rango".

7.2 FILTROS Y CONTROLES

![Filtros y controles de Alertas](img/22_alertas_filtros.png)


  - Selector de estado:
      "Todas las alertas", "Pendientes" o "Atendidas".
      El filtro se envia al backend mediante el parametro estado.

  - Boton "Actualizar":
      Recarga inmediata de alertas.

  - Actualizacion automatica cada 10 segundos.

7.3 TARJETA DE ALERTA

![Tarjeta de alerta con severidad y estado](img/23_alertas_tarjeta.png)


  Cada alerta muestra:

    - Titulo (ale_titulo).
    - Insignia de severidad.
    - Etiqueta de estado (pendiente o atendida).
    - Descripcion, con las fechas ISO convertidas a formato legible.
    - Fecha de generacion.
    - Fecha de atencion, si ya fue atendida.
    - Boton "Marcar Atendida" si esta pendiente.
    - Insignia "Atendida" si ya fue atendida.

7.4 SEVERIDADES

  El backend asigna severidad a las alertas por lectura real:

    - critica: el exceso respecto al limite es igual o mayor al 15%.
    - alta: el exceso es menor al 15%.

  Para alertas predictivas, la severidad es "critica" si al menos una
  proyeccion tiene severidad critica; en caso contrario es "alta".

  La interfaz agrupa las severidades para mostrarlas:

    - Critico:
        valores criticos, critica, alta, danger o high.
        Color rojo e icono de escudo.

    - Advertencia:
        valores advertencia, warning o medio.
        Color ambar e icono de triangulo.

    - Informativo:
        cualquier otro valor.
        Color cian e icono de informacion.

  Nota: una alerta de severidad "alta" se muestra visualmente como "Critico"
  en la interfaz. El valor exacto se conserva en la base de datos.

7.5 FLUJO PARA MARCAR UNA ALERTA COMO ATENDIDA

![Botón Marcar Atendida resaltado](img/24_alertas_marcar_atendida.png)


  1. Entre a "Alertas" desde el menu lateral.
  2. Localice la alerta pendiente.
  3. Pulse "Marcar Atendida".
  4. El boton muestra un indicador de carga mientras se actualiza.
  5. El sistema llama a PATCH /api/v1/alertas/{ale_id}/atender.
  6. La alerta cambia a estado "atendida", se registra la fecha de atencion y
     se muestra la insignia verde "Atendida".
  7. Si ocurre un error, se registra en la consola del navegador y la alerta
     permanece pendiente. Puede reintentar.

  Las alertas atendidas siguen visibles si el filtro es "Todas" o "Atendidas".
  No se eliminan del historial.

7.6 INTERPRETACION PRACTICA

  - Una alerta por lectura real indica que el agua medida salio del rango
    configurado. Verifique el sensor, la calibracion y las condiciones del
    humedal.
  - Una alerta preventiva indica que, si la tendencia continua, el parametro
    podria salir del rango en el futuro. No es una medicion real; es una
    proyeccion.
  - Atender una alerta no corrige la causa; solo registra que el equipo tomo
    conocimiento del evento. Documente la accion realizada en los registros
    del laboratorio.


================================================================================
8. HUMEDALES Y NODOS (/estructura)

![Pantalla de Humedales y Nodos](img/25_estructura_general.png)

================================================================================

8.1 PROPOSITO

  Permite consultar y administrar la estructura fisica del sistema:

    Humedal
      Sistema artificial de tratamiento o monitoreo.

    Contenedor
      Seccion, estanque o compartimento dentro de un humedal. Es opcional
      para un nodo.

    Nodo IoT
      Dispositivo de monitoreo asociado a un humedal y, opcionalmente, a un
      contenedor. Tiene un codigo unico usado en la ingesta.

    Sensor fisico
      Dispositivo instalado en un nodo. Puede medir uno o varios parametros.

    Sensor-Parametro
      Vinculo entre un sensor y un parametro del catalogo, con unidad,
      resolucion y umbrales especificos.

8.2 PERMISOS EN LA PANTALLA

  - Administrador e Investigador:
      Ven los botones "Nuevo Humedal", "Editar", "Contenedor", "Nodo",
      "Sensor" y "Parametros".

  - Tecnico:
      Solo consulta. No se muestran botones de alta ni edicion.

8.3 CONTADORES SUPERIORES

  La pantalla muestra cuatro tarjetas: Humedales, Contenedores, Nodos y
  Sensores, con el total de registros cargados.

8.4 ESTRUCTURA VISUAL

![Estructura del humedal con contenedores, nodos y sensores](img/26_estructura_humedal.png)


  Cada humedal se muestra en una seccion con:

    - Nombre, estado Activo/Inactivo, descripcion y ubicacion.
    - Botones "Editar", "Contenedor" y "Nodo" (si tiene permiso).
    - Columna de Contenedores del humedal.
    - Columna de Nodos del humedal, con sus sensores y botones de accion.

  Los nodos se filtran por humedal; los contenedores se filtran por humedal;
  los sensores se filtran por nodo.

8.5 CREAR UN HUMEDAL

![Modal para crear un nuevo humedal](img/27_estructura_nuevo_humedal.png)


  1. Pulse "Nuevo Humedal".
  2. Complete el formulario:
       - Nombre (obligatorio).
       - Descripcion.
       - Ubicacion.
       - Latitud (grados decimales, entre -90 y 90).
       - Longitud (grados decimales, entre -180 y 180).
       - Activo (casilla marcada por defecto).
  3. Pulse "Guardar".
  4. El modal se cierra y la lista se actualiza.

  Para editar, use el boton "Editar" en la tarjeta del humedal. Los campos se
  precargan con los valores actuales.

8.6 CREAR UN CONTENEDOR

![Modal para crear un nuevo contenedor](img/28_estructura_nuevo_contenedor.png)


  1. En la seccion del humedal, pulse "Contenedor".
  2. Seleccione el humedal (viene preseleccionado).
  3. Complete:
       - Codigo (obligatorio, maximo 50 caracteres).
       - Orden (numero entero mayor que 0; opcional).
       - Nombre (obligatorio, maximo 150 caracteres).
       - Descripcion.
       - Activo.
  4. Pulse "Guardar".

  Para editar, use el icono de lapiz en la fila del contenedor.

8.7 CREAR UN NODO IoT

![Modal para crear un nuevo nodo IoT](img/29_estructura_nuevo_nodo.png)


  1. En la seccion del humedal, pulse "Nodo".
  2. Seleccione:
       - Humedal (obligatorio).
       - Contenedor (opcional; solo muestra contenedores del humedal
         seleccionado).
  3. Complete:
       - Nombre (obligatorio, maximo 100 caracteres).
       - Codigo (obligatorio, maximo 100 caracteres). Este codigo es el que
         debe enviar el dispositivo IoT en el campo nodo_codigo.
       - Ubicacion.
       - Activo.
  4. Pulse "Guardar".

  Para editar, use el icono de lapiz en la tarjeta del nodo.

  Importante: el codigo del nodo debe ser unico y coincidir exactamente con el
  que envia el hardware. La ingesta no distingue mayusculas de minusculas y
  elimina espacios al comparar, pero se recomienda mantener un codigo estable.

8.8 CREAR UN SENSOR FISICO

![Modal para crear un nuevo sensor físico](img/30_estructura_nuevo_sensor.png)


  1. En la tarjeta del nodo, pulse "Sensor".
  2. Seleccione el nodo (viene preseleccionado).
  3. Complete:
       - Tipo (obligatorio, maximo 40 caracteres; por ejemplo "Sonda
         multiparametrica").
       - Modelo (maximo 100 caracteres).
       - Unidad (maximo 30 caracteres).
       - Fabricante (maximo 100 caracteres).
       - Numero de serie (maximo 120 caracteres).
       - Fecha de instalacion.
       - Activo.
  4. Pulse "Guardar".

  Para editar, use el icono de lapiz en la fila del sensor.

8.9 VINCULAR PARAMETROS Y CONFIGURAR UMBRALES POR SENSOR

![Modal de parámetros y umbrales del sensor](img/31_estructura_parametros_sensor.png)


  1. En la fila del sensor, pulse "Parametros".
  2. Se abre el modal "Parametros del sensor #<id>".
  3. Si el sensor ya tiene parametros vinculados, se muestran en tarjetas.
     Para cada uno puede editar:
       - Unidad.
       - Resolucion.
       - Minimo.
       - Maximo.
       - Activo.
     Pulse "Guardar umbrales".
  4. Para vincular un nuevo parametro:
       - En "Vincular nuevo parametro", seleccione un parametro disponible.
       - La unidad, el minimo y el maximo se precargan del parametro global.
       - Ajuste los valores si el sensor requiere umbrales distintos.
       - Pulse "Vincular parametro".
  5. Solo se muestran parametros que aun no estan vinculados al sensor.

  Regla de prioridad de umbrales:
    - Si el sensor tiene minimo configurado, se usa ese valor.
    - Si no, se usa el minimo global del parametro.
    - Lo mismo aplica al maximo.
    - Si ninguno esta configurado, no se evalua fuera de rango para ese
      parametro.

  Esta prioridad es la que utiliza la ingesta para decidir si un detalle queda
  en estado "valido" o "fuera_rango" y si se genera una alerta.

8.10 DESACTIVAR EN LUGAR DE ELIMINAR

  El sistema no ofrece eliminacion fisica de humedales, contenedores, nodos ni
  sensores. Para retirar un elemento de la operacion, edite y desmarque
  "Activo". Los registros historicos se conservan.


================================================================================
9. CONFIGURACION DEL SISTEMA (/configuracion)

![Pantalla de Configuración del Sistema](img/32_configuracion_general.png)

================================================================================

9.1 PROPOSITO

  Permite editar los rangos globales de alerta por parametro y, si el usuario
  es Administrador, crear y administrar usuarios y roles.

9.2 TARJETAS INFORMATIVAS

![Tarjetas informativas del backend y la base de datos](img/33_configuracion_tarjetas.png)


  La parte superior muestra dos tarjetas de solo lectura:

    - Servidor Backend FastAPI
        Endpoint base: http://localhost:8000/api/v1
        Autenticacion: JWT + RBAC
        Version API: 1.0.0

    - Base de Datos PostgreSQL
        Host / Puerto: localhost:5433
        Parametros: cantidad de parametros registrados
        Esquema: "Sin alteraciones estructurales"

  Estos valores son informativos y no se editan desde la interfaz.

9.3 RANGOS DE ALERTA POR PARAMETRO

![Rangos de alerta por parámetro](img/34_configuracion_rangos.png)


  Tabla con una fila por parametro activo. Columnas:

    - Parametro: nombre y codigo.
    - Unidad: unidad de referencia editable.
    - Minimo: valor minimo global editable.
    - Maximo: valor maximo global editable.
    - Accion: boton "Guardar".

  Permisos:
    - Administrador e Investigador: pueden editar y guardar.
    - Tecnico: campos deshabilitados y etiqueta "Solo lectura".

  Comportamiento:
    - Al guardar se actualiza el parametro mediante
      PATCH /api/v1/parametros/{par_id}.
    - Los campos vacios se envian como nulos, lo que desactiva ese limite.
    - Estos rangos se usan cuando el nodo/sensor no tiene un umbral especifico
      configurado.
    - Cambiar un rango no recalcula los detalles historicos ya guardados; solo
      afecta a las nuevas ingestas y a las nuevas proyecciones.

  Parametros iniciales conocidos (segun datos de ejemplo del sistema):

    Codigo           Nombre                          Unidad    Min    Max
    ---------------  ------------------------------  --------  -----  -----
    PH               Potencial de hidrogeno          pH        6.5    8.5
    TEMPERATURA      Temperatura del agua            C         18.0   30.0
    TDS              Solidos disueltos totales       ppm       100.0  500.0
    TURBIDEZ         Turbidez del agua               NTU       0.0    25.0
    CONDUCTIVIDAD    Conductividad electrica         uS/cm     150.0  900.0
    O2_PORCENTAJE    Oxigeno en porcentaje           %         -      -
    O2_PPM           Oxigeno en ppm                  ppm       -      -
    SALINIDAD        Salinidad                       -         -      -
    RESISTIVIDAD     Resistividad electrica          -         -      -
    POTENCIAL_MV     Potencial electrico             mV        -      -

  Nota: los nombres y unidades pueden variar ligeramente por la codificacion
  de caracteres de la base de datos; los codigos son los identificadores
  estables.

9.4 ADMINISTRACION DE USUARIOS (SOLO ADMINISTRADOR)

![Administración de usuarios y roles](img/35_configuracion_usuarios.png)


  Esta seccion solo se muestra al rol Administrador.

  9.4.1 Lista de roles

    Se muestran etiquetas con los roles disponibles y su descripcion:

      - Administrador: acceso total y administracion de usuarios.
      - Investigador: gestion de infraestructura, sensores y parametros.
      - Tecnico: consulta de informacion y seguimiento de alertas.

    Los roles no se crean ni se editan desde la interfaz.

  9.4.2 Crear usuario

![Formulario para crear un nuevo usuario](img/36_configuracion_nuevo_usuario.png)


    1. En "Nuevo usuario", complete:
         - Nombre (obligatorio).
         - Apellido.
         - Correo (obligatorio; debe ser unico).
         - Contrasena (minimo 8 caracteres).
         - Rol (obligatorio).
    2. Pulse "Crear usuario".
    3. Si el correo ya existe, la API responde 409 y se muestra el error.
    4. Si se crea correctamente, aparece "Usuario creado correctamente." y el
       formulario se limpia.

    El usuario se crea activo por defecto.

  9.4.3 Editar rol o estado de un usuario

    En la tabla de usuarios, para cada fila:
      - Cambie el rol en el selector.
      - Marque o desmarque "Activo".
      - Pulse "Guardar".

    Desactivar un usuario impide que inicie sesion y que use tokens vigentes.

  9.4.4 Limitaciones de la interfaz

    - No hay boton para eliminar usuarios.
    - No hay campo para cambiar la contrasena desde esta tabla.
    - No hay administracion de permisos granular; los permisos dependen del rol
      fijo.


================================================================================
10. PREGUNTAS FRECUENTES Y RESOLUCION DE PROBLEMAS
================================================================================

10.1 No puedo iniciar sesion

  Sintomas:
    - Mensaje "Correo o contrasena incorrectos".
    - Mensaje "No autenticado o token invalido".

  Causas y soluciones:
    - Verifique el correo y la contrasena. El correo no distingue mayusculas,
      pero la contrasena si.
    - Confirme que el usuario este activo. Un Administrador puede revisarlo en
      Configuracion > Administracion de usuarios.
    - Si el token expiro (120 minutos), vuelva a iniciar sesion.
    - Si el backend no esta disponible, el inicio de sesion fallara. Revise la
      barra de salud del Dashboard o la conexion al puerto 8000.
    - Credenciales iniciales: admin@itvh.edu.mx / Admin1234!.


10.2 El Dashboard muestra "Desconectado de API"

  Causas:
    - El backend FastAPI no esta en ejecucion.
    - La URL de la API es incorrecta.
    - Hay un problema de red o de CORS.

  Soluciones:
    - Inicie el backend en http://localhost:8000.
    - Verifique que el frontend apunte a http://localhost:8000/api/v1
      (variable VITE_API_URL).
    - Abra http://localhost:8000/api/v1/health en el navegador. Debe devolver
      un JSON con status "ok" y database_status "connected".
    - Si usa otro host o puerto, ajuste VITE_API_URL y reinicie el servidor de
      desarrollo del frontend.


10.3 No aparecen datos en el Dashboard o en el Historial

  Causas:
    - La base de datos no tiene lecturas.
    - El simulador IoT no esta enviando datos.
    - Los filtros excluyen todos los registros.

  Soluciones:
    - Ejecute el simulador IoT (backend/scripts/simulador_iot.py) o conecte el
      hardware real.
    - Quite el filtro de parametro y borre el texto de busqueda.
    - Aumente el limite de registros en el Historial.
    - Verifique que la ingesta responda con detalles_insertados mayor que cero.


10.4 Una lectura aparece como "fuera_rango"

  Explicacion:
    - El valor medido esta por debajo del minimo o por encima del maximo
      permitido.
    - El sistema uso primero el umbral especifico del sensor; si no existe, uso
      el umbral global del parametro.

  Acciones:
    - Revise la calibracion del sensor.
    - Confirme que los umbrales del sensor y del parametro sean correctos.
    - Consulte la alerta asociada en el modulo de Alertas.
    - Si el rango cambio, tenga en cuenta que los registros historicos no se
      recalculan.


10.5 No veo el boton para crear o editar en Estructura o Configuracion

  Causa:
    - Su rol no tiene permisos de escritura.

  Solucion:
    - Inicie sesion como Administrador o Investigador para editar estructura,
      sensores y parametros.
    - Solo el Administrador puede administrar usuarios.


10.6 No puedo entrenar modelos predictivos

  Causas:
    - Su rol es Tecnico.
    - El nodo no tiene al menos 2 lecturas historicas.
    - El parametro esta inactivo o no existe.
    - El backend no puede escribir el archivo .joblib.

  Soluciones:
    - Solicite el entrenamiento a un Administrador o Investigador.
    - Genere mas lecturas con el simulador o el hardware.
    - Revise el mensaje de resultado por parametro; indica si fue omitido o si
      hubo error.
    - Verifique permisos de escritura en backend/ml_models.


10.7 La grafica predictiva no muestra proyecciones

  Causas:
    - No se ha entrenado el nodo/parametro seleccionado.
    - El parametro fue omitido por falta de datos.
    - El filtro de nodo o parametro no coincide con las predicciones.

  Soluciones:
    - Pulse "Entrenar y Generar Proyecciones" (si tiene permiso).
    - Cambie al nodo y parametro correctos.
    - Consulte la tabla "Modelos de Machine Learning" y el panel de resultado
      del entrenamiento.


10.8 El CSV no se abre correctamente en Excel

  Soluciones:
    - El archivo se genera con UTF-8 y BOM. Si Excel no lo detecta, use
      "Datos > Desde texto/CSV" y seleccione UTF-8.
    - Verifique que el separador sea coma.
    - Si el archivo se genero con muchas filas, es posible que Excel tarde en
      abrirlo; es normal.


10.9 La interfaz no se actualiza sola

  Explicacion:
    - La actualizacion automatica depende de que la pestana este activa y de
      que las peticiones a la API respondan.

  Soluciones:
    - Pulse "Actualizar" en la pantalla correspondiente.
    - Revise la conexion con la API.
    - Recargue la pagina con F5.


10.10 Quiero eliminar un humedal, nodo o sensor

  Explicacion:
    - La interfaz no tiene eliminacion fisica.

  Solucion:
    - Edite el registro y desmarque "Activo".
    - Los datos historicos se conservan para auditoria.


10.11 El hardware reporta "No existe un nodo con codigo ..."

  Causas:
    - El codigo enviado no coincide con ningun nodo registrado.
    - El nodo fue desactivado o eliminado de la base.

  Soluciones:
    - Verifique el campo nodo_codigo en el JSON de ingesta.
    - Registre el nodo en Estructura o corrija el codigo.
    - La comparacion no distingue mayusculas y recorta espacios, pero no
      corrige errores de escritura.


10.12 La ingesta responde con "parametros_ignorados"

  Explicacion:
    - El paquete incluyo codigos que no existen en el catalogo de parametros.

  Soluciones:
    - Use los codigos reales: PH, TEMPERATURA, TURBIDEZ, TDS, CONDUCTIVIDAD,
      O2_PORCENTAJE, O2_PPM, SALINIDAD, RESISTIVIDAD, POTENCIAL_MV.
    - Se aceptan alias como PH_AGUA, TEMPERATURA_C, TURBIDEZ_NTU, TDS_PPM,
      CONDUCTIVIDAD_US_CM, entre otros.
    - Revise la lista devuelta en parametros_ignorados.


10.13 La fecha aparece como "N/D"

  Explicacion:
    - El registro no tiene fecha de captura ni fecha de creacion.
    - El texto de la fecha no es parseable.

  Solucion:
    - Verifique que la ingesta envie fecha_hora valida o que la base asigne
      lec_recibido_at / det_creado_at.


10.14 Quiero cambiar entre modo oscuro y claro

  Solucion:
    - Use el interruptor "Modo oscuro / Modo claro" del menu lateral.
    - En movil, use el boton de tema en la cabecera superior.
    - La preferencia se guarda en el navegador.


10.15 El administrador desactivo mi usuario y no puedo entrar

  Solucion:
    - Solicite al Administrador que reactive su usuario en
      Configuracion > Administracion de usuarios.


================================================================================
11. GLOSARIO RAPIDO
================================================================================

  API REST
    Interfaz de programacion que usa el frontend para consultar y modificar
    datos en el backend.

  Dashboard
    Pantalla principal de indicadores y graficas.

  Detalle de lectura
    Registro individual de un parametro dentro de una lectura. Se almacena en
    la tabla detalle_lectura.

  Fuera de rango
    Valor que esta por debajo del minimo o por encima del maximo permitido.

  Gauge / medidor
    Grafico circular que muestra un valor instantaneo dentro de una escala.

  Humedal
    Sistema artificial de tratamiento o monitoreo registrado en la plataforma.

  Ingesta
    Proceso de recibir y almacenar un paquete de lecturas enviado por un nodo.

  JWT
    Token firmado que identifica al usuario durante la sesion.

  Lectura
    Paquete de datos recibido de un nodo. Se almacena en la tabla lectura.

  Modelo ML
    Artefacto entrenado que genera proyecciones futuras de un parametro.

  Nodo
    Dispositivo IoT que envia lecturas y se identifica por un codigo.

  Parametro
    Variable fisico-quimica medida (pH, temperatura, turbidez, TDS,
    conductividad, etc.).

  Polling
    Actualizacion periodica automatica de las consultas de la interfaz.

  Prediccion
    Valor futuro estimado por un modelo. Se almacena en prediccion_lectura.

  RBAC
    Control de acceso basado en roles.

  Sensor
    Dispositivo fisico instalado en un nodo.

  Umbral
    Valor minimo o maximo que define cuando una lectura esta fuera de rango.


================================================================================
12. BUENAS PRACTICAS DE USO
================================================================================

  - Mantenga actualizados los rangos globales y los umbrales por sensor.
  - Registre codigos de nodo estables y documentados.
  - Antes de analizar una alerta, confirme la calibracion del sensor.
  - Exporte periodicamente el historial a CSV como respaldo operativo.
  - Revise las alertas pendientes al inicio de cada jornada.
  - No comparta contrasenas; solicite una cuenta individual.
  - Cierre sesion al terminar en equipos compartidos.
  - Use el modo claro u oscuro segun las condiciones del laboratorio.
  - Ante cualquier duda sobre un modelo predictivo, consulte al Investigador o
    Administrador responsable.


================================================================================
                              FIN DEL DOCUMENTO
================================================================================
