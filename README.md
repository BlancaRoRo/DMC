# Simulación DMC de gotas de helio en GPU

Este repositorio contiene un simulador *Diffusion Monte Carlo* (DMC) para gotas de
helio con una impureza molecular dentro. El programa original, escrito en Fortran para
CPU, es de Antonio Sarsa (Universidad de Córdoba). En mi Trabajo Fin de Grado, en la
Universidad de Almería, lo he adaptado a CUDA Fortran para que los cálculos más
pesados se hagan en una tarjeta gráfica NVIDIA.

## Qué hace el programa

El DMC sirve para calcular el estado fundamental de un sistema cuántico, es decir, el de
mínima energía. Para ello se simulan a la vez miles de copias del sistema, llamadas
*walkers*. Cada una es una posible colocación de los átomos. En cada paso, los átomos de
cada *walker* se mueven un poco, se calcula su energía y, según el resultado, ese
*walker* desaparece, sigue igual o se duplica. Tras muchos pasos, la población acaba
representando el estado fundamental.

Dentro de un paso, los *walkers* no dependen unos de otros, así que se pueden calcular
todos a la vez. Por eso el problema encaja tan bien en una GPU.

## Qué hay en cada carpeta

| Carpeta | Contenido |
|---|---|
| `dmc-cpu/` | El programa original, solo para CPU. Se compila con `gfortran`. |
| `dmc-hibrido-double/` | La versión para CPU y GPU, con los cálculos de la GPU en doble precisión. Se compila con `nvfortran`. |
| `dmc-hibrido-float/` | Igual que la anterior, pero con la correlación helio-impureza de la función de onda en precisión simple. El resto sigue en doble. Se compila con `nvfortran`. |
| `gui-visualizacion/` | Una interfaz web para preparar las simulaciones, lanzarlas y ver los resultados. |
| `wavefhe3/` | Rutinas para GPU que no se usan en la simulación, sobre todo las de helio-3. Se guardan por si hacen falta más adelante. |
| `docs-kernels/` | Un diagrama con las llamadas entre las funciones del programa. |

En las dos versiones híbridas, el código que se ejecuta en la gráfica está en la
subcarpeta `gpu-hibrid/`, y los ficheros de entrada en `configuration/`.

En esta rama, `main`, solo están las versiones finales. El desarrollo paso a paso se
puede consultar en las ramas `fase0-compilación` a `fase4-pruebas`.

## Qué hace falta instalar

Para cualquiera de las versiones se necesitan LAPACK y BLAS. En Debian o Ubuntu:

```bash
sudo apt install liblapack-dev libblas-dev
```

Además, según la versión:

- Para `dmc-cpu`, el compilador `gfortran`, que viene con GCC.
- Para `dmc-hibrido-double` y `dmc-hibrido-float`, una GPU de NVIDIA con sus
  controladores y el compilador `nvfortran`. Este último no viene con GCC: hay que
  instalar el [NVIDIA HPC SDK](https://developer.nvidia.com/hpc-sdk), que es gratuito.

Para saber si `nvfortran` está listo, ejecuta `which nvfortran`. Si no devuelve nada,
falta instalarlo o añadir su carpeta `compilers/bin` al `PATH`.

## Compilar y ejecutar

### Versión de CPU

```bash
cd dmc-cpu
./compilar_gfortran.sh
./qmccluster < in.mcv
```

### Versiones con GPU

Los pasos son los mismos para las dos. Para usar la de precisión simple, cambia
`dmc-hibrido-double` por `dmc-hibrido-float`.

```bash
cd dmc-hibrido-double
make clean
make
cd configuration
../qmccluster_pipeline < in.mcv
```

Conviene hacer `make clean` la primera vez, porque el repositorio incluye ficheros ya
compilados en otro ordenador.

### Antes de lanzar una simulación

- No olvides el `<`. El programa lee la configuración por la entrada estándar, así que
  sin él se queda esperando a que la escribas con el teclado. Y si pones `>` por error,
  se borra el contenido de `in.mcv`.
- Ejecuta el programa desde la carpeta donde están `in.mcv` y `heh2m.pot`. Ahí es donde
  los busca y donde guarda los resultados.
- Al terminar, el programa sobrescribe `conf.20.00.HH` con las posiciones finales de los
  *walkers*. Si quieres conservar las iniciales, haz antes una copia.

El tipo de cálculo se elige en la línea `opcion` de `in.mcv`. La opción 4 es el DMC en
CPU y la 5 el DMC en GPU, que solo está en las versiones híbridas.

## Interfaz web

Si prefieres no editar `in.mcv` a mano, puedes usar la interfaz. Permite rellenar los
parámetros en un formulario, compilar, lanzar la simulación, seguirla mientras avanza y
ver los resultados en gráficas.

```bash
cd gui-visualizacion
python3 -m venv venv
./venv/bin/pip install -r requirements.txt
./venv/bin/python3 app.py
```

Después, abre <http://127.0.0.1:5057> en el navegador. Por defecto trabaja con
`dmc-hibrido-double`; para usar la versión float, cambia las carpetas en Ajustes. El
resto de detalles está en el [README de la interfaz](gui-visualizacion/README.md).

## Para entender el código

- [Descripción de la parte de GPU](dmc-hibrido-double/descripcion-gpu.md): qué variables
  hay, qué hace cada fichero y cómo es un paso de la simulación, con diagramas.
- [Árbol de llamadas de `dmc2`](https://htmlpreview.github.io/?https://raw.githubusercontent.com/BlancaRoRo/DMC/main/docs-kernels/dmc2-call-graph.html):
  dónde está cada función en la versión de CPU y en la de GPU. Se hizo antes de separar
  las versiones double y float, y por eso habla de una sola carpeta, `dmc-hibrido`.
- [Esquema de un paso entre CPU y GPU](https://htmlpreview.github.io/?https://raw.githubusercontent.com/BlancaRoRo/DMC/fase3-optimizaci%C3%B3n/arquitectura-lanzamiento/fusion-fases-cd-fgh/pipeline-cpu-gpu.html):
  es de la rama `fase3-optimización`, así que algunos nombres no coinciden con los
  actuales.

## Una corrección en el código original

El código de `dmc-cpu` es el original, salvo por un cambio en `bh_heh2m.f`. En la
función `Vp_hehe`, que calcula la derivada del potencial entre dos átomos de helio, la
variable `Vap` se quedaba sin valor inicial para algunas distancias. Ahora empieza en
cero.

## Créditos

- **Antonio Sarsa** (Universidad de Córdoba): programa original para CPU, con la física
  y los métodos numéricos en los que se basa todo lo demás.
- **Blanca Romero Rodríguez** (Universidad de Almería, 2026): adaptación a GPU,
  optimización, comprobación de los resultados frente a la versión de CPU e interfaz
  web, como Trabajo Fin de Grado.
