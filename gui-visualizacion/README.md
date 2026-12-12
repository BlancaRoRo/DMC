# DMC · Interfaz gráfica

Interfaz web para configurar, compilar, ejecutar y seguir el simulador
**Diffusion Monte Carlo (DMC)** acelerado con GPU (CUDA Fortran), y para
visualizar sus resultados.

## 1. Descripción

El simulador DMC calcula el estado fundamental de un sistema de átomos de
helio con una impureza molecular. Cada simulación se define con un fichero
de configuración (`in.mcv`) de más de cien líneas que, sin esta interfaz,
hay que editar a mano.

La interfaz permite, desde el navegador:

- **Configurar** la simulación con un formulario construido a partir de un
  `in.mcv` de plantilla, con validación de cada campo (números, opciones
  de los desplegables, símbolos químicos), o **cargar** unos valores de
  entrada y una configuración inicial (`.HH`) ya preparados.
- **Compilar** el simulador y ver la salida de la compilación en directo.
- **Ejecutar** la simulación en segundo plano y seguir su progreso: bloque
  actual, tiempo transcurrido, estimación del tiempo restante y registro
  en vivo. La ejecución no depende de que la página siga abierta: al
  volver a abrirla se retoma el seguimiento. Se puede detener en cualquier
  momento.
- **Ver los resultados** de cada ejecución:
  - nube de puntos 3D con la configuración final de los *walkers*;
  - histogramas radiales y angulares (sin los del tipo de helio que no
    haya en la simulación, que el simulador escribe a cero, ni los de
    impureza-He total si solo hay un tipo, porque repetirían el de ese tipo);
  - estadísticas por bloque (gráficas y tabla) en la pestaña *Numéricos*.
- **Reabrir ejecuciones anteriores** desde el historial, con sus
  resultados y con los ficheros de entrada con los que se lanzaron.

Cada ejecución se lanza en una carpeta propia
(`runs/run_<fecha>_<hora>/`), de modo que las ejecuciones no se mezclan
entre sí ni con el código fuente:

| Fichero | Contenido |
|---|---|
| `qmccluster_pipeline` y `*.pot` | copia del binario y de los potenciales |
| `in.mcv` | valores de entrada de la ejecución |
| `conf.NN.MM.XX` y `conf_inicial.HH` | configuración inicial cargada (solo si se cargó una); el simulador sobrescribe el `conf.*` con la configuración final y `conf_inicial.HH` conserva la inicial para el historial |
| `nombre.txt` | nombre de la ejecución |
| `meta.json` | PID del proceso y hora de inicio |
| `salida.log` | salida del simulador, que lee el seguimiento |
| `returncode` | código de salida al terminar (0 si terminó bien) |
| histogramas | ficheros de resultados que escribe el simulador |

## 2. Lenguajes y librerías

| Parte | Tecnología |
|---|---|
| Servidor | **Python 3** con **Flask** (≥ 3.1) |
| Interfaz | **HTML**, **CSS** y **JavaScript** sin *frameworks* |
| Gráficas | **Plotly** 2.35.2, cargado desde CDN |
| Simulador (`../dmc-hibrido-double/`) | **Fortran** y **CUDA Fortran**, compilado con `nvfortran` |

El navegador y el servidor se comunican mediante una API HTTP que
intercambia JSON. La salida de la compilación llega en directo mediante
*Server-Sent Events*, y el progreso de una ejecución se consulta
periódicamente (`/api/runs/<run_id>/seguimiento`).

### Estructura de esta carpeta

La interfaz está en la rama `main` del repositorio
[BlancaRoRo/DMC](https://github.com/BlancaRoRo/DMC), al mismo nivel que el
simulador:

```
DMC/
├── dmc-cpu/                    # versión original (CPU)
├── dmc-hibrido-double/         # versión acelerada (CPU+GPU), precisión doble: la que usa la interfaz
├── dmc-hibrido-float/          # versión acelerada con parte en precisión simple
└── gui-visualizacion/
```

```
gui-visualizacion/
├── app.py                      # servidor Flask: API, validación y gestión de ejecuciones
├── requirements.txt            # dependencias de Python
├── settings.json               # rutas elegidas en "Ajustes" (local, no se sube al repositorio)
├── static/
│   ├── config.html             # página de configuración, compilación y ejecución
│   ├── results.html            # página de resultados
│   ├── app-config.js           # lógica del formulario y del seguimiento
│   ├── app-results.js          # gráficas, tabla y selector de ejecuciones
│   ├── app-settings.js         # ventana de ajustes (común a ambas páginas)
│   ├── style.css               # estilos de las dos páginas
│   └── index.html, app.js      # versión anterior de una sola página (ya no se sirve)
├── pruebas/
│   ├── test_api.py             # pruebas automáticas de la API
│   └── sondeo_api.py           # sondeo exploratorio de la API
├── plantilla/
│   └── in.mcv                  # plantilla del in.mcv que edita el formulario
├── INVENTARIO_INTERACCIONES.md # interacciones de la interfaz y huecos detectados (H1-H12)
└── runs/                       # carpeta de las ejecuciones (se rellena al usarla)
```

## 3. Cómo usarlo

### Requisitos

- **Para ver la interfaz:** Python 3 y un navegador con conexión a
  internet (Plotly y las fuentes se cargan desde CDN).
- **Para compilar y ejecutar el simulador:** Linux, una GPU NVIDIA con
  sus controladores, el NVIDIA HPC SDK (`nvfortran`) y LAPACK/BLAS.

### Archivos necesarios

No hay que descargar nada aparte: la versión final del simulador está en
`../dmc-hibrido-double/`, en el mismo repositorio, y ya trae todo lo necesario.
Nada más clonar, las rutas por defecto apuntan ahí:

```bash
git clone https://github.com/BlancaRoRo/DMC.git
cd DMC/gui-visualizacion
```

| Archivo | Para qué se usa | Si falta |
|---|---|---|
| `Makefile` y el código fuente del simulador | Botón *Compilar* (ejecuta `make`) | No se puede compilar |
| `qmccluster_pipeline` (binario que genera la compilación) y los potenciales `*.pot` | Botón *Ejecutar* | No se puede ejecutar |

Las rutas se pueden cambiar en la ventana **Ajustes** (icono ⚙), que las
guarda en `settings.json`. Se pueden escribir a mano (tienen que ser rutas
absolutas) o elegir con el botón de examinar, que abre el selector de
carpetas del escritorio (`zenity` si está instalado; si no, el de
`tkinter`, que viene con Python). Si ese fichero no existe (como ocurre nada más
clonar), se usan los valores por defecto: las dos primeras apuntan a
`../dmc-hibrido-double` y la tercera a `runs/`. Para volver a los valores por
defecto basta con borrar `settings.json`.

- **Carpeta con los ficheros a compilar:** la que contiene el `Makefile`
  y el código fuente. También se aceptan las carpetas de desarrollo
  anteriores, que se compilan con `compilar_pipeline.sh`.
- **Carpeta donde está el binario compilado:** la que contiene
  `qmccluster_pipeline`; los `*.pot` se buscan en su subcarpeta
  `configuration/` y, si no hay, en la propia carpeta. Normalmente es la misma que la
  anterior, porque la compilación deja ahí el binario. Los `conf.*` de
  esta carpeta no se usan: la configuración inicial se carga en la
  interfaz (ver más abajo).
- **Carpeta donde se guardan las ejecuciones:** por defecto, `runs/`
  dentro de este repositorio. Se crea si no existe.

### Ficheros de entrada

No hace falta aportar ninguno. Para el `in.mcv`, la interfaz incluye una
plantilla en `plantilla/in.mcv`. El formulario se construye a partir de ella y, al
ejecutar, se genera el `in.mcv` de la ejecución sustituyendo en la
plantilla solo los valores editados; el resto de líneas (separadores,
comentarios y campos fijos) se copia tal cual, porque el simulador lee el
fichero por posición de línea.

Para partir de otra configuración, la página de configuración tiene el
panel **Ficheros de entrada**:

- **Valores de entrada:** se elige un fichero del equipo con cualquier
  nombre (`in.mcv`, `in.dmc`...). El formulario se rellena con sus valores
  y ese fichero pasa a ser la base de la ejecución. Solo se aceptan
  ficheros con la misma estructura que la plantilla (mismo número de
  líneas y mismos `lmax` de la función de onda), para que cada campo se
  lea de la línea correcta. El fichero del potencial y la opción de
  programa se toman siempre de la plantilla.
- **Configuración inicial (.HH):** se elige un fichero de configuraciones
  de cualquier carpeta. Se duplica en la carpeta de la ejecución, donde lo
  busca el simulador. Su nombre y su contenido tienen que corresponder a
  los valores de entrada (ver abajo); si no, la interfaz da error y no
  ejecuta. Si no se elige ninguno, el simulador crea las configuraciones
  aleatoriamente (el registro muestra "Creando configuraciones").
- **Historial** (desplegable arriba a la derecha): cada ejecución guarda
  su `in.mcv` y una copia de su configuración inicial (`conf_inicial.HH`). Al elegir una
  ejecución anterior se recuperan las dos, sin volver a elegir ficheros.

**Nombre y contenido de la configuración inicial:** el simulador abre el
fichero `conf.NN.MM.XX`, donde `NN` es el número de He4, `MM` el de He3 y
`XX` los átomos de la impureza (`conf.20.00.HH` para la plantilla,
`conf.01.00.HH` con un solo He4). La interfaz calcula ese nombre a partir
del `in.mcv` y comprueba que la configuración cargada se llama así y que su
contenido es de ese número de átomos: primera línea con el número de
walkers y, por cada walker, una línea `x y z` por átomo (He4, He3 y el
centro de masas de la impureza) más una con la orientación de la
molécula. Un fichero de otro número de átomos se leería descolocado sin
ningún error, porque el simulador lo lee por posición.

### Instalación

```bash
cd DMC/gui-visualizacion
python3 -m venv venv
./venv/bin/pip install -r requirements.txt
```

### Arrancar

```bash
./venv/bin/python3 app.py
```

Abre <http://127.0.0.1:5057> en el navegador. Para desarrollar con recarga
automática y depurador: `DMC_GUI_DEBUG=1 ./venv/bin/python3 app.py`.

### Uso

1. **Configuración:** carga los ficheros de entrada o revisa y cambia los
   parámetros del formulario. Los valores se validan antes de lanzar nada.
2. **Compilar:** compila el simulador con `make` (o con
   `compilar_pipeline.sh` en las carpetas de desarrollo anteriores). La
   salida del compilador aparece en directo. El indicador del menú
   lateral muestra si el binario existe en la carpeta configurada.
3. **Ejecutar:** opcionalmente, escribe un nombre para la ejecución (por
   defecto, la fecha y la hora) y lánzala. Se muestran el registro, el
   bloque actual y el tiempo restante estimado. El botón *Parar* la
   detiene. Solo puede haber una ejecución en curso: mientras dure, la
   interfaz no deja lanzar otra.
4. **Resultados:** al terminar con código 0, la página de resultados se
   abre sola. Desde su selector se pueden abrir también las ejecuciones
   anteriores. Si una ejecución terminó con error o se detuvo, la página
   lo indica en lugar de mostrar resultados incompletos.

### Pruebas

```bash
./venv/bin/python3 -m unittest discover -s pruebas -v
```

Usan el cliente de pruebas de Flask con carpetas temporales: no lanzan el
simulador ni modifican `settings.json` ni `runs/`.

### Limitaciones conocidas

Quedan abiertos dos huecos de prioridad baja del inventario
(`INVENTARIO_INTERACCIONES.md`), que no afectan a la seguridad ni a una
ejecución normal:

- **H8:** dos ejecuciones lanzadas en el mismo segundo chocarían, porque la
  carpeta se nombra con la fecha y la hora. En la práctica no ocurre,
  porque solo se permite una ejecución a la vez.
- **H12:** no se impide lanzar dos compilaciones a la vez (por ejemplo,
  desde dos pestañas).

### Seguridad

La interfaz está pensada para usarse **solo en local**: puede lanzar
procesos y escribir en disco, y no tiene autenticación. Por eso el
servidor escucha únicamente en `127.0.0.1`, rechaza las peticiones que no
vienen de la propia interfaz (comprobando las cabeceras `Origin` y
`Host`), exige cuerpos JSON y valida todos los valores antes de escribir
el `in.mcv`. No debe exponerse en una red.
