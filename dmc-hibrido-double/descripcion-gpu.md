# Parte GPU de `dmc-hibrido`: descripción del código

Guía esquemática de la parte del DMC que se ejecuta en la tarjeta gráfica (GPU).
Explica qué variables hay, qué hace cada fichero y cómo se encadena un paso DMC.
Los nombres de ficheros, subrutinas y variables son los reales; las rutas son
relativas a `dmc-hibrido-double/`. `dmc-hibrido-float/` tiene la misma
estructura; solo cambian algunos nombres de rutinas en precisión simple
(`k_derananum_resto_float2_t`, `wavefx_float2`, `derwavefx_float`...).

---

## 0. Vocabulario mínimo

| Término | Qué significa aquí |
|---|---|
| **CPU / host** | El procesador normal. Lee la configuración, controla los bloques y la población de walkers. |
| **GPU / device** | La gráfica. Hace el cálculo físico de **todos los walkers a la vez**. |
| **Kernel** | Subrutina que corre en la GPU (`attributes(global)`). **Un hilo = un walker.** |
| **Subida / bajada** | Copia de datos CPU → GPU (subida) o GPU → CPU (bajada). Tiene un coste en tiempo. |
| **Stream** | Cola de trabajo de la GPU. Kernels en streams distintos pueden ejecutarse a la vez. |
| **CUDA Graph** | Secuencia de kernels con sus dependencias, grabada una vez y relanzada entera en cada paso. |

---

## 1. Por dónde se entra

La simulación con GPU es la **opción 5** del fichero de entrada:

```
qmccluster.f90            select case (opcion) → case (5): call dmc_gpu_pipeline
└─ mmontecarlo.f90        dmc_gpu_pipeline          (bucle de bloques y pasos)
   └─ msteps.f90          pasodmc_gpu_pipeline      (un paso DMC: CPU ⇄ GPU)
      └─ gpu-hibrid/mdmc2_pipeline.cuf
                          inicializa_pipeline / lanza_pipeline  (grafo de kernels)
```

---

## 2. Variables

Hay tres tipos de variables: **estáticas**, **dinámicas** y **locales**.

### 2.1 Variables estáticas

Ficheros: [gpu-hibrid/mcuda_globals.cuf](gpu-hibrid/mcuda_globals.cuf) (declaración) y
[gpu-hibrid/msync_gpu.cuf](gpu-hibrid/msync_gpu.cuf) (copia desde la CPU).

- Son las **constantes de la simulación**.
- Se suben a la GPU **una sola vez, al inicio** (primer paso), con
  `sincroniza_constantes_gpu` ([msync_gpu.cuf:49](gpu-hibrid/msync_gpu.cuf#L49)).
- Su valor es **exactamente el de la CPU** tras leer los ficheros de configuración
  (`in.mcv`, `heh2m.pot`) en `mentradatos.f90`. Algunas la CPU las calcula a partir
  de lo leído (p. ej. `hb2he4 = hb2/mhe4`, `brot = hb2/momi`, `ncmtras`); la GPU
  recibe ese mismo valor, sin recalcularlo.
- Ningún kernel las modifica: solo las leen.
- **Excepción:** `etrial` se vuelve a subir **en cada paso** con
  `sincroniza_etrial_gpu` ([msync_gpu.cuf:83](gpu-hibrid/msync_gpu.cuf#L83)),
  porque la CPU la reajusta cada `ncetrial` pasos (control de población).

**Declaradas en `mcuda_globals.cuf`:**

| Variable | Tipo | Valor de origen en la CPU | Significado |
|---|---|---|---|
| `natom` | entero | `mparametros: natom` | nº total de partículas (He + impureza) |
| `ngatom` | entero | `mparametros: ngatom` | nº de átomos de He |
| `nhe4` | entero | `mparametros: nhe4` | nº de átomos de ⁴He |
| `impureza` | lógico | `mparametros: impureza` | hay impureza o no |
| `impurfija` | lógico | `mparametros: impurfija` | la impureza no se traslada |
| `rotamol` | lógico | `mparametros: rotamol` | la molécula rota |
| `opot` | entero | `mparametros: opot` | tipo de potencial (4 = He–H₂⁺, Bretón et al.) |
| `libre` | lógico | `mparametros: libre` | cálculo sin interacción (se sube, pero ningún kernel lo usa) |
| `ncmtras` | entero | `mparametros: ncmtras` | nº de partículas que se trasladan en la difusión |
| `dtau` | real | `mparametros: dtau` | paso de tiempo imaginario |
| `etrial` | real | `mparametros: etrial` | energía de referencia (**se resube en cada paso**) |
| `dhcm` | real | `common /datosbh/` (leído en [bh_heh2m.f:40](bh_heh2m.f#L40)) | distancia de cada H al centro de la molécula |
| `hb2m(natom)` | real, vector | `hb2he4`, `hb2he3`, `hb2x` | ħ²/2m de cada partícula |
| `brot` | real | `mparametros: brot` | constante rotacional de la molécula |
| `nhe3` | `parameter` = 0 | — (fijada al compilar) | nº de ³He: siempre 0 en la GPU |
| `ratio` | `parameter` = 1·10⁻⁷ | — (fijada al compilar) | umbral del test (wf/wfold)² |

**Declaradas en otros módulos de la GPU**, pero también rellenadas por
`sincroniza_constantes_gpu`:

| Variable | Fichero | Significado |
|---|---|---|
| `lxhe4`, `pxhe4` | [gpu-hibrid/md_uhex4.cuf:10-12](gpu-hibrid/md_uhex4.cuf#L10-L12) | orden y coeficientes (Legendre) de la correlación ⁴He–impureza |
| `impurmol` | [gpu-hibrid/md_uhex4.cuf:11](gpu-hibrid/md_uhex4.cuf#L11) | la impureza es una molécula |
| `phe4(3)` | [gpu-hibrid/mder_wavefhe4.cuf:12](gpu-hibrid/mder_wavefhe4.cuf#L12) | parámetros del Jastrow ⁴He–⁴He |
| `pmix(3)` | [gpu-hibrid/mder_wavefm.cuf:10](gpu-hibrid/mder_wavefm.cuf#L10) | parámetros del Jastrow ⁴He–³He |

### 2.2 Variables dinámicas

Fichero: [gpu-hibrid/mdmc2_pipeline.cuf:36-60](gpu-hibrid/mdmc2_pipeline.cuf#L36-L60).

- Son las variables que **se recalculan en cada paso** para mover las partículas
  de los walkers: posiciones, orientación de la molécula, función de onda,
  energías, fuerzas de deriva y número de hijos.
- Son vectores con **un elemento por walker**. Se reservan una sola vez con
  tamaño `2·nwalkers` y en cada paso se usan los `nwpaso` primeros.
- Las que necesita la CPU **suben y bajan en cada paso**, en
  `pasodmc_gpu_pipeline` (subida en [msteps.f90:161-165](msteps.f90#L161-L165),
  bajada en [msteps.f90:199-205](msteps.f90#L199-L205)).

**a) Estado de cada walker, que viaja entre CPU y GPU**

| Variable | Dimensión | Significado | Sube | Baja |
|---|---|---|:-:|:-:|
| `atom_p` | (walker, natom) vec3 | posiciones de las partículas | ✔ | ✔ |
| `sprop_p` | (walker, 3) vec3 | ejes propios de la molécula (orientación) | ✔ | ✔ |
| `wf_p` | (walker) | función de onda | ✔ | ✔ |
| `ene_p` | (walker) | energía local | ✔ | ✔ |
| `dwf_p` | (walker, natom) vec3 | fuerza de deriva (traslación) | ✔ | ✔ |
| `dphi_p` | (walker, 2) | fuerza de deriva (rotación) | ✔ | ✔ |
| `irn_p` | (walker) entero 8 | semilla aleatoria propia de cada walker | ✔ | ✔ |
| `kin_p` | (walker) | energía cinética local | ✘ | ✔ |
| `pot_p` | (walker) | energía potencial | ✘ | ✔ |
| `eimp_p` | (walker) | energía cinética de la impureza | ✘ | ✔ |
| `erot_p` | (walker) | energía rotacional | ✘ | ✔ |
| `nsons_p` | (walker) entero | nº de copias (hijos) del walker | ✘ | ✔ |
| `nw_actual` | escalar | nº de walkers en este paso | ✔ (en `lanza_pipeline`) | ✘ |

`kin_p`, `pot_p`, `eimp_p`, `erot_p` y `nsons_p` solo bajan: los kernels las
calculan desde cero en cada paso, así que no hace falta subir su valor anterior.

**b) Dinámicas que no salen nunca de la GPU** (se recalculan en cada paso, pero
la CPU no las necesita):

| Variable | Significado |
|---|---|
| `eold_p`, `wfold_p` | energía y función de onda al principio del paso |
| `activo_p` | el walker ha pasado el test (wf/wfold)² ≥ `ratio` |
| `wfhe4_s`, `d1wfhe4_s`, `d2wfhe4_s` | parte ⁴He–⁴He de la función de onda, gradiente y laplaciano |
| `wfm_s`, `d1wfm_s`, `d2wfm_s` | parte ⁴He–³He |
| `wfx_s`, `d1wfx_s`, `d2wfx_s`, `d1zwfx_s`, `d2zwfx_s` | parte He–impureza (y derivadas respecto a la orientación) |

Las `*_s` son resultados parciales que pasan de un kernel a otro
(`k_derananum_he4_t` / `k_derananum_resto_t` → `k_derananum_join_t`).

**c) Histogramas de densidad** (también en `mdmc2_pipeline.cuf`):
`h44_p`, `h33_p`, `h43_p`, `hi4_p`, `hi3_p`, `hia_p` (radiales) y
`hbhe4_p`, `hbhe3_p`, `hbhe_p`, `hybhe4_p`, `hybhe3_p`, `hybhe_p` (en los ejes de la molécula).
Se acumulan en la GPU en cada paso, pero bajan a la CPU **una vez por bloque**
(ver §3).

### 2.3 Variables locales

Son propias de cada subrutina o kernel y solo sirven para **cálculos
intermedios** (por ejemplo `atom_l`, `sprop_l`, `gvar3`, `rtemp`, `energy1..3`
dentro de los kernels, o `atom_h`, `wf_h`... que usa `pasodmc_gpu_pipeline` para
empaquetar los datos antes de subirlos). Nacen y mueren con cada llamada.

---

## 3. `mmontecarlo.f90` → `dmc_gpu_pipeline`

[mmontecarlo.f90:118](mmontecarlo.f90#L118)

- Es una **copia de `dmc`** (el DMC original de CPU, [mmontecarlo.f90:36](mmontecarlo.f90#L36), que no se toca).
- Diferencias con `dmc`:
  - Llama a la nueva **`pasodmc_gpu_pipeline`** en lugar de `pasodmc`
    ([línea 166](mmontecarlo.f90#L166)).
  - Los histogramas de **`denssumapaso`** ya no se calculan en la CPU: se
    calculan **en la GPU**, dentro del grafo (kernel `k_ramificacion_histogramas`, §5.7).
  - Al empezar cada bloque, `resetea_histogramas_gpu` pone a cero los histogramas
    de la GPU ([línea 161](mmontecarlo.f90#L161)).
  - Al acabar cada bloque, `vuelca_histogramas_gpu` los baja a la CPU y los
    suma a los acumuladores de `mdensidades` ([línea 183](mmontecarlo.f90#L183)).

```
para cada bloque:
    resetea_histogramas_gpu
    para cada paso:
        pasodmc_gpu_pipeline        ← todo el cálculo pesado (GPU)
        dmcsumapaso, difussumapaso  ← promedios (CPU)
    vuelca_histogramas_gpu
    dmcsumablo, denssumablo, ...
```

---

## 4. `msteps.f90` → `pasodmc_gpu_pipeline`

[msteps.f90:91](msteps.f90#L91). Hace **un paso DMC** y es el puente entre la CPU
y la GPU: adapta las variables de la CPU a la GPU y viceversa.

1. **Sube `etrial`** en cada paso: `sincroniza_etrial_gpu` ([línea 127](msteps.f90#L127)).
2. **Solo en la primera llamada** ([líneas 130-142](msteps.f90#L130-L142)) crea los
   valores constantes en la GPU y les da valor:
   - `sincroniza_constantes_gpu` → sube las variables estáticas.
   - `sacasemilla` + kernel `k_split_seeds` → una semilla aleatoria distinta para cada walker.
   - `inicializa_pipeline(2*nwalkers)` → reserva la memoria de la GPU y **construye el grafo**.
3. **Empaqueta y sube** el estado de los walkers: `wsim` → `atom_h`, `wf_h`... →
   `atom_p`, `wf_p`... ([líneas 146-165](msteps.f90#L146-L165)).
4. **Lanza el grafo** con `lanza_pipeline(nwpaso)` ([línea 195](msteps.f90#L195)). Es lo más
   importante: el grafo contiene todos los kernels de cálculo en paralelo para
   cada walker (§5).
5. **Baja y desempaqueta** los resultados en `wsim` ([líneas 199-221](msteps.f90#L199-L221)).
6. **Ramificación en la CPU** ([línea 226](msteps.f90#L226)): según `nsons` de cada walker,
   se eliminan los que tienen 0 hijos y se replican los que tienen más de uno
   (a cada copia se le da una semilla distinta con `rand1p_gpu`).
7. Calcula `egrow` y, cada `ncetrial` pasos, reajusta `etrial` ([líneas 275-279](msteps.f90#L275-L279)).

---

## 5. `gpu-hibrid/mdmc2_pipeline.cuf` → el grafo de kernels

### 5.1 `inicializa_pipeline` y `lanza_pipeline`

- **`inicializa_pipeline`** ([línea 73](gpu-hibrid/mdmc2_pipeline.cuf#L73)) se ejecuta **una sola vez**:
  - reserva los vectores dinámicos y los histogramas;
  - crea 3 streams (`stream_a`, `stream_b`, `stream_c`);
  - **genera el grafo** de kernels con sus dependencias (CUDA Graph).
- **`lanza_pipeline`** ([línea 179](gpu-hibrid/mdmc2_pipeline.cuf#L179)) se llama **en cada paso**:
  pone `nw_actual` al número de walkers del paso, relanza el grafo ya generado y
  espera a que termine.
- El grafo funciona como una **plantilla**: como ya está preparado, la GPU se
  ahorra gestionar los recursos de cada kernel cada vez que se lanza.

### 5.2 Las tres fases de `dmc2`

El `dmc2` original de CPU ([msteps.f90:291](msteps.f90#L291)) procesa un walker
cada vez. En la GPU se ha dividido en **3 fases** para poder paralelizar los
cálculos que hay entre ellas. Esos cálculos (función de onda y potencial) corren
**a la vez**, en streams distintos.

| Orden | Kernel | Stream | Qué hace |
|:-:|---|:-:|---|
| 1 | **Fase 1:** `k_difusion_media_deriva` | a | Salto gaussiano + primera media deriva; rota la molécula |
| 2a | `k_derananum_he4_t` | a | Función de onda ⁴He–⁴He y derivadas |
| 2b | `k_derananum_resto_t` | c | Funciones de onda ⁴He–³He y He–impureza y derivadas |
| 2c | `k_vpot_3warp_t` | b | Energía potencial |
| 3 | `k_derananum_join_t` | a | Une 2a + 2b → `wf`, `kin`, `eimp`, `erot`, `dwf`, `dphi` |
| 4 | **Fase 2:** `k_test_segunda_deriva` | a | Descarta walkers malos; segunda media deriva; rota la molécula |
| 5a-c | `k_derananum_he4_t`, `k_derananum_resto_t`, `k_vpot_3warp_t` | a, c, b | Se recalculan en las posiciones nuevas |
| 6 | `k_derananum_join_t` | a | Une de nuevo |
| 7 | **Fase 3:** `k_ramificacion_histogramas` | a | Última verificación, nº de hijos, histogramas |

### 5.3 Fase 1 — `k_difusion_media_deriva`

[gpu-hibrid/mdmc2_pipeline.cuf:218](gpu-hibrid/mdmc2_pipeline.cuf#L218)

- Guarda la energía y la función de onda de partida: `eold = ene`, `wfold = wf`.
  Pone `nsons = 0`.
- **Salto gaussiano**: cada partícula que se traslada (`ncmtras`) se mueve con un
  número aleatorio gaussiano (`gauss3_gpu`) de anchura √(2·ħ²/2m·dtau), más
  **media deriva** con la fuerza del paso anterior (`dwf`).
- Si `rotamol`: **rota la molécula** (sus ejes `sprop`) con un ángulo gaussiano +
  media deriva rotacional (`dphi`), con la subrutina `rota` ([gpu-hibrid/mrota.cuf](gpu-hibrid/mrota.cuf)).

### 5.4 Cálculo de la función de onda — `mderananum_split.cuf`

[gpu-hibrid/mderananum_split.cuf](gpu-hibrid/mderananum_split.cuf). Sustituye a la
subrutina `derananum` de la CPU, partida en tres kernels:

- **`k_derananum_he4_t`** ([línea 16](gpu-hibrid/mderananum_split.cuf#L16)) llama a
  `wavef_derwavefhe4` ([gpu-hibrid/mder_wavefhe4.cuf:17](gpu-hibrid/mder_wavefhe4.cuf#L17)),
  que hace **en una sola rutina** lo que en la CPU hacían `wavefhe4` y
  `derwavefhe4` (Jastrow ⁴He–⁴He, su gradiente y su laplaciano).
- **`k_derananum_resto_t`** ([línea 46](gpu-hibrid/mderananum_split.cuf#L46)) llama a:
  - `wavefm` y `derwavefm` → [gpu-hibrid/mder_wavefm.cuf](gpu-hibrid/mder_wavefm.cuf) (Jastrow ⁴He–³He).
  - `wavefx` y `derwavefx` → [gpu-hibrid/mder_wavefx.cuf](gpu-hibrid/mder_wavefx.cuf)
    (correlación He–impureza; usan `uhe4x`/`duhe4x` de [gpu-hibrid/md_uhex4.cuf](gpu-hibrid/md_uhex4.cuf)).
- **`k_derananum_join_t`** ([línea 99](gpu-hibrid/mderananum_split.cuf#L99)) une los resultados de
  los dos anteriores:
  - `wf = wfhe4 · wfm · wfx`
  - `kin`, `eimp`, `erot` (energía cinética local) a partir de los gradientes y laplacianos;
  - `dwf`, `dphi` (fuerzas de deriva).

**No están `wavefhe3` ni `derwavefhe3`.** En la GPU `nhe3 = 0` está fijado al
compilar: la configuración se ha adaptado para ser lo más eficiente posible y no
calcular términos que siempre darían 1 o 0. Su versión para GPU existe y está en
la carpeta [../wavefhe3/](../wavefhe3/) (§6), por si se quiere integrar en la simulación.

### 5.5 Energía potencial — `k_vpot_3warp_t`

[gpu-hibrid/mdmc2_pipeline.cuf:280](gpu-hibrid/mdmc2_pipeline.cuf#L280)

- Adaptado a la opción de potencial **`opot = 4`** (He–H₂⁺). En la CPU la cadena
  era `hpsi` → `vpot` → `potenbh` → `He_dihydrogen`. En la GPU:
  - **`hpsi` desaparece**: su trabajo se reparte entre los kernels de
    `derananum` (§5.4), este kernel y la suma `ene = kin + pot`, que se hace en la
    fase siguiente.
  - **`valibre` desaparece**: solo se usaba con `libre = .true.` (cálculo sin
    interacción), caso que la GPU no contempla.
  - **`potenbh` se integra en este kernel**: aquí se preparan las posiciones de
    los H (`r_dih`, `orHH`) y se suman las tres energías.
- Primero `ccuerpo` ([gpu-hibrid/mccuerpo.cuf](gpu-hibrid/mccuerpo.cuf)) pasa las posiciones de los He
  a los ejes de la molécula.
- El `He_dihydrogen` original se ha dividido en **3 subrutinas**
  ([gpu-hibrid/mHe_dihydrogen.f](gpu-hibrid/mHe_dihydrogen.f)). Cada bloque de hilos tiene 3
  grupos de 32 hilos (*warps*), y cada grupo calcula **a la vez** uno de los tres
  términos para los mismos 32 walkers:

| Warp | Subrutina | Energía |
|:-:|---|---|
| 0 | `He_dihydrogen_hehe` ([línea 71](gpu-hibrid/mHe_dihydrogen.f#L71)) | `energy1`: He–He. Suma sobre todas las parejas `V_and_Vp_hehe` ([gpu-hibrid/mVheheVphehe.cuf](gpu-hibrid/mVheheVphehe.cuf)), que une las antiguas `V_hehe` y `Vp_hehe` |
| 1 | `He_dihydrogen_dispersion` ([línea 93](gpu-hibrid/mHe_dihydrogen.f#L93)) | `energy2`: He–impureza, repulsión y dispersión C6 amortiguada, según el ángulo con el eje de la molécula |
| 2 | `He_dihydrogen_induccion` ([línea 166](gpu-hibrid/mHe_dihydrogen.f#L166)) | `energy3`: He–impureza, inducción (polarización de cada He por las cargas de la molécula) |

- Cuando terminan los tres (`syncthreads`): **`pot = energy1 + energy2 + energy3`**.

### 5.6 Fase 2 — `k_test_segunda_deriva`

[gpu-hibrid/mdmc2_pipeline.cuf:339](gpu-hibrid/mdmc2_pipeline.cuf#L339)

- `ene = kin + pot`.
- **Descarta los walkers con malas configuraciones**: si (wf/wfold)² < `ratio`, el
  walker se marca como no activo (`activo = .false.`) y no tendrá hijos.
- Si está activo: **segunda media deriva** con la fuerza nueva `dwf` y **segunda
  rotación** de la molécula con `dphi`.
- Después el grafo vuelve a lanzar la segunda parte del cálculo en las posiciones
  nuevas: `k_derananum_he4_t`, `k_derananum_resto_t` y `k_vpot_3warp_t` a la vez,
  y luego `k_derananum_join_t`.

### 5.7 Fase 3 — `k_ramificacion_histogramas`

[gpu-hibrid/mdmc2_pipeline.cuf:392](gpu-hibrid/mdmc2_pipeline.cuf#L392)

- `ene = kin + pot` con los valores finales del paso.
- **Última verificación** del walker: de nuevo (wf/wfold)² ≥ `ratio`.
- **Número de hijos** (ramificación):
  `nsons = int( exp(-(½(eold + ene) − etrial)·dtau) + rn )`, con `rn` aleatorio
  uniforme. Si `nsons > 10`, se pone a 0.
- **Histogramas**, pesados con `nsons`:
  - radiales: distancias ⁴He–⁴He, ³He–³He, ⁴He–³He y He–impureza;
  - angulares (si la impureza es una molécula): posición de cada He en los ejes
    de la molécula (`hbhe*`, `hybhe*`).

  Varios walkers suman a la vez en la misma casilla; por eso se usa `atomicadd`.

Al terminar el grafo se vuelve a `pasodmc_gpu_pipeline`, que baja los valores
calculados a la CPU (§4, puntos 5-7). **Subir las variables, lanzar el grafo con
todas las fases de `dmc2` y bajarlas se repite en cada paso de la simulación.**

---

## 6. Carpeta `wavefhe3/` (fuera de la simulación)

[../wavefhe3/](../wavefhe3/)

- `mwavefhe3.cuf`: versión GPU de `wavefhe3`, `derwavefhe3`, `uhe3x`, `duhe3x`
  y sus auxiliares. Funciona en la GPU, pero **no se usa** porque `nhe3 = 0`.
- `valibre_mod.cuf`: versión GPU de `valibre`.
- La cabecera de `mwavefhe3.cuf` explica qué habría que cambiar para integrarlas
  si se quiere simular ³He.

---

## 7. Equivalencias con el código de CPU

| CPU (`dmc`, opción 4) | GPU (`dmc_gpu_pipeline`, opción 5) |
|---|---|
| `pasodmc` → bucle `dmc2` walker a walker | `pasodmc_gpu_pipeline` → grafo con todos los walkers a la vez |
| `dmc2` | 3 fases: `k_difusion_media_deriva`, `k_test_segunda_deriva`, `k_ramificacion_histogramas` |
| `hpsi` | eliminado: `derananum` + `vpot` como kernels separados en paralelo, y `ene = kin + pot` en la fase siguiente |
| `valibre` | eliminado (solo para `libre`); versión GPU en `wavefhe3/` |
| `derananum` | `k_derananum_he4_t` + `k_derananum_resto_t` + `k_derananum_join_t` |
| `wavefhe4` + `derwavefhe4` | `wavef_derwavefhe4` |
| `wavefhe3`, `derwavefhe3` | no se usan (`nhe3 = 0`); versión GPU en `wavefhe3/` |
| `vpot` → `potenbh` (`opot = 4`) | `k_vpot_3warp_t` |
| `He_dihydrogen` | `He_dihydrogen_hehe` + `He_dihydrogen_dispersion` + `He_dihydrogen_induccion` |
| `V_hehe` + `Vp_hehe` | `V_and_Vp_hehe` |
| `denssumapaso` (cada paso, CPU) | histogramas en `k_ramificacion_histogramas` + `vuelca_histogramas_gpu` (cada bloque) |

---

## 8. Diagramas de flujo

### 8.1 Un paso DMC (CPU ⇄ GPU)

```mermaid
flowchart TD
    A["dmc_gpu_pipeline<br/>(mmontecarlo.f90)"] -->|cada bloque| R["resetea_histogramas_gpu"]
    R -->|cada paso| P["pasodmc_gpu_pipeline<br/>(msteps.f90)"]

    P --> E["sincroniza_etrial_gpu<br/>sube etrial"]
    E --> Q{"¿primera llamada?"}
    Q -- sí --> I["sincroniza_constantes_gpu<br/>k_split_seeds<br/>inicializa_pipeline (genera el grafo)"]
    Q -- no --> S
    I --> S["Empaqueta wsim y SUBE<br/>atom, sprop, wf, ene, dwf, dphi, irn"]
    S --> L["lanza_pipeline<br/>ejecuta el grafo en la GPU"]
    L --> B["BAJA<br/>atom, sprop, wf, kin, pot, eimp, erot,<br/>ene, dwf, dphi, nsons, irn"]
    B --> D["Desempaqueta en wsim"]
    D --> RM["Ramificación según nsons (CPU)<br/>egrow, ajuste de etrial"]
    RM --> M["dmcsumapaso, difussumapaso"]
    M -->|siguiente paso| P
    M -->|fin de bloque| V["vuelca_histogramas_gpu<br/>baja los histogramas"]
    V -->|siguiente bloque| R
```

### 8.2 El grafo de kernels (dentro de `lanza_pipeline`)

```mermaid
flowchart TD
    F1["FASE 1<br/>k_difusion_media_deriva<br/>salto gaussiano + ½ deriva + rotación"]

    F1 --> H1["k_derananum_he4_t<br/>(stream a)<br/>wavef_derwavefhe4"]
    F1 --> R1["k_derananum_resto_t<br/>(stream c)<br/>wavefm, derwavefm,<br/>wavefx, derwavefx"]
    F1 --> V1["k_vpot_3warp_t<br/>(stream b)<br/>hehe | dispersion | induccion"]
    H1 --> J1["k_derananum_join_t<br/>wf, kin, dwf, dphi"]
    R1 --> J1
    J1 --> F2
    V1 --> F2

    F2["FASE 2<br/>k_test_segunda_deriva<br/>descarta walkers + ½ deriva + rotación"]

    F2 --> H2["k_derananum_he4_t<br/>(stream a)"]
    F2 --> R2["k_derananum_resto_t<br/>(stream c)"]
    F2 --> V2["k_vpot_3warp_t<br/>(stream b)"]
    H2 --> J2["k_derananum_join_t"]
    R2 --> J2
    J2 --> F3
    V2 --> F3

    F3["FASE 3<br/>k_ramificacion_histogramas<br/>verificación final, nsons, histogramas"]
```

### 8.3 Dentro de `k_vpot_3warp_t` (un bloque = 32 walkers)

```mermaid
flowchart LR
    C["ccuerpo<br/>posiciones en los ejes<br/>de la molécula"] --> W0["warp 0<br/>He_dihydrogen_hehe<br/>energy1"]
    C --> W1["warp 1<br/>He_dihydrogen_dispersion<br/>energy2"]
    C --> W2["warp 2<br/>He_dihydrogen_induccion<br/>energy3"]
    W0 --> S["syncthreads<br/>pot = energy1 + energy2 + energy3"]
    W1 --> S
    W2 --> S
```

---

## 9. Mapa de ficheros de `gpu-hibrid/`

| Fichero | Contenido |
|---|---|
| `mcuda_globals.cuf` | Variables estáticas de la GPU |
| `msync_gpu.cuf` | `sincroniza_constantes_gpu`, `sincroniza_etrial_gpu` |
| `mdmc2_pipeline.cuf` | Variables dinámicas, histogramas, grafo y kernels de las 3 fases + `k_vpot_3warp_t` |
| `mderananum_split.cuf` | `k_derananum_he4_t`, `k_derananum_resto_t`, `k_derananum_join_t` |
| `mder_wavefhe4.cuf` | `wavef_derwavefhe4` (Jastrow ⁴He–⁴He) |
| `mder_wavefm.cuf` | `wavefm`, `derwavefm` (Jastrow ⁴He–³He) |
| `mder_wavefx.cuf` | `wavefx`, `derwavefx` (He–impureza) |
| `md_uhex4.cuf` | `uhe4x`, `duhe4x` (correlación ⁴He–impureza, Legendre) |
| `mlegendre_gpu.cuf` | Polinomios de Legendre |
| `mHe_dihydrogen.f` | `He_dihydrogen_hehe`, `_dispersion`, `_induccion` (potencial `opot = 4`) |
| `mVheheVphehe.cuf` | `V_and_Vp_hehe` (potencial He–He) |
| `mangle_scalar_vec.cuf` | Ángulo, producto escalar y módulo de vectores |
| `mccuerpo.cuf` | `ccuerpo`: posiciones en los ejes de la molécula |
| `mrota.cuf` | `rota`: rotación de los ejes de la molécula |
| `mrand_gpu.cuf` | Números aleatorios por walker (`rand1_gpu`, `gauss3_gpu`, `k_split_seeds`) |
