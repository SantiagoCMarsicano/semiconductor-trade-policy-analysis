# Protocolo Fase 3C: modelos de intervención (script 20)

**Proyecto:** Semiconductores II
**Script:** `R/20_policy_intervention_models.R` (versión corregida)
**Estado:** VERSIÓN FINAL CON LAS CORRECCIONES DE REVISIÓN. Aún no aprobado.
**Fecha de redacción:** 2026-12-10
**Calibración y diagnósticos del modelo nulo:** cerrados el 2026-12-10 (resultados definitivos en la sección 5)
**Versión / fecha del script que se congela:** [COMPLETAR]
**Aprobación:** [nombre] · [fecha]

> Todos los resultados de esta fase son **asociaciones entre períodos históricos, no efectos causales**.

---

## 0. Decisiones incorporadas en este protocolo

| # | Decisión | Sección |
|---|---|---|
| 1 | M0 es el modelo principal; M1 es complementario | 4 |
| 2 | Lectura descriptiva en tres momentos: interrupción de la expansión relativa desde 2018, estabilización hasta 2021, debilitamiento desde 2022 | 7.2 |
| 3 | 2025 se interpreta como expansión de ambos mercados, especialmente de AP Other, con distinto horizonte de revisión | 7.3 |
| 4 | El crecimiento de AP Other no se atribuye todavía a memoria ni a IA | 7.3 |
| 5 | WSTS asigna las ventas por destino del envío, no por domicilio de facturación ni lugar de producción | 2.2 |
| 6 | Se incorporan los resultados reales de tamaño y potencia, con las limitaciones de HAC(1) | 5 |
| 7 | HAC(1) se mantiene como inferencia principal, con las sensibilidades acordadas | 6.1 |
| 8 | Un no-rechazo no implica ausencia de cambio económico; se reportan siempre los intervalos de confianza | 6.3 |
| 9 | Se registra qué se conocía antes de congelar el protocolo | 8 |
| 10 | Compuerta de ejecución con `SEMICON_S20_APPROVED = "yes"`; sin MD5 | 9 |
| 11 | Estimación por MCO sin términos autorregresivos; la dependencia temporal se trata solo con errores estándar Newey-West HAC(1) | 6.1 |
| 12 | Calibración y diagnósticos cerrados: no se harán nuevas simulaciones ni se agregarán especificaciones antes de ejecutar `estimation` | 6.1, 9 |
| 13 | El residuo mínimo (2018Q4) se registra solo como observación descriptiva; no modifica la fecha principal (2018Q3) | 5.5 |
| 14 | 2018Q3 se justifica por la entrada en vigor de la primera ronda de aranceles de la Sección 301 (6 de julio de 2018, 83 FR 28710); el diseño es retrospectivo | 3, 8 |
| 15 | La descomposición usa primeras diferencias logarítmicas de las ventas de China y AP Other; es exclusivamente interpretativa, sin contrastes confirmatorios | 4 |
| 16 | Los diagnósticos residuales no permiten descartar con certeza autocorrelaciones grandes ni identificar el proceso generador; respaldan mantener la especificación | 5.5 |
| 17 | El caso extremo del Monte Carlo se describe como límite de un MA(1) no invertible | 5.4 |
| 18 | La ventana de M1 se justifica por la escalada arancelaria de 2018–2019, como representación estilizada | 4 |
| 19 | "China" incluye Hong Kong y Macao, conforme al marco económico aprobado | 2.2 |
| 20 | Los escenarios ilustrativos usan un modelo estacional estimado solo con las observaciones previas; se distingue de la trayectoria de referencia implícita en M0 | 4 |

---

## 1. Propósito y alcance

Evaluar si el crecimiento de las ventas semiconductoras destinadas a China, relativo al resto de Asia-Pacífico, cambió a partir de 2018Q3 en relación con su dinámica anterior, y cuantificar ese cambio con su incertidumbre.

Queda fuera de alcance:

- identificar efectos causales de políticas comerciales o industriales;
- explicar la composición por producto del mercado;
- cualquier modelo adicional a los enumerados en la sección 4.

## 2. Datos y definiciones

### 2.1 Fuentes

- Series trimestrales armonizadas del proyecto (`data/processed/quarterly_series_2010_2025.csv`).
- Resultado principal: serie SIA (`SIA_vintage12m`), China y Asia Pacific Other.
- Contexto mundial y regional: serie WSTS.
- Valores en miles de millones de USD corrientes (nominales).

### 2.2 Definición regional de WSTS

La región de WSTS es **el lugar al que el fabricante envía los semiconductores a un cliente final, distribuidor o consignatario**. No es el domicilio de facturación, ni el lugar de producción, ni (necesariamente) el lugar de uso final del dispositivo.

Consecuencias para la interpretación:

- **"China" incluye China continental, Hong Kong y Macao**, conforme al marco económico aprobado del proyecto. Mide chips enviados a destinatarios en ese territorio, incluyendo las cadenas de ensamblaje que luego reexportan productos terminados.
- "AP Other" es el resto de la región Asia-Pacífico de WSTS, es decir, excluye a China en el sentido anterior; no es una región homogénea.
- Las ventas de una región no equivalen a producción industrial localizada allí.
- "América" es una región comercial de WSTS, no solo Estados Unidos.

Fuentes: WSTS *Product Classification 2021* (definición de regiones) y la página de datos de mercado de SIA; ver sección 12.

### 2.3 Vintage de los datos

- 2015 a 2024: vintage `plus_12_months`.
- 2025: `first_release` (primera publicación), con un horizonte de revisión distinto al resto de la serie.
- La muestra principal termina en 2024Q4. 2025 solo interviene en la sensibilidad de extensión.
- El primer cambio de 2025 (2025Q1) cruza el empalme entre vintages; se interpreta con cautela.

### 2.4 Reconciliación de datos

La suma China + AP Other coincide con la región Asia-Pacífico de WSTS dentro de ±0,05 miles de millones en 2015–2022 y 2024. Excepciones:

| Año | China + AP Other | WSTS Asia-Pacífico | Diferencia |
|---|---|---|---|
| 2023 | 290,43 | 289,99 | +0,44 |
| 2025 | 437,73 | 439,75 | −2,02 (−0,46%) |

Pendiente de explicación. Hipótesis no verificada: diferencias de vintage entre fuentes. El mundial 2025 de la serie (795,64) coincide con el valor publicado por WSTS (≈795,6).

## 3. Resultado y muestra principal

- `y = log(China / AP Other)`. Equivale al logit de la participación de China dentro de China + AP Other.
- `dy` es la primera diferencia trimestral de `y`.
- Muestra principal: 39 cambios trimestrales, 2015Q2–2024Q4, con **13 trimestres previos** (hasta 2018Q2) y **26 posteriores** (desde 2018Q3).
- `D = 1` desde 2018Q3.
- Estacionalidad: tres dummies trimestrales en todos los modelos.

**Justificación de 2018Q3.** Es el trimestre en que entró en vigor la primera ronda de aranceles de la Sección 301 sobre importaciones de China, el 6 de julio de 2018 (lista 1; aviso del USTR del 20 de junio de 2018, 83 FR 28710). La fecha es institucional, es decir, la entrada en vigor de una medida concreta, y no se estima a partir de los datos.

**Carácter retrospectivo del diseño.** La fecha del evento, los modelos y la ventana de M1 se definieron de forma retrospectiva, con conocimiento de eventos posteriores y de resultados de fases anteriores (sección 8). Anuncios previos, como la determinación y la lista propuesta del aviso del 6 de abril de 2018 (83 FR 14906), pueden haber generado efectos de anticipación dentro del período previo. Los resultados se leen como asociaciones históricas y no como un experimento definido con anterioridad a los datos.

## 4. Modelos

| Modelo | Rol | Especificación | Interpretación |
|---|---|---|---|
| **M0** | **Principal** | `dy ~ season + D` | Cambio sostenido en el crecimiento trimestral del cociente. Anualizado: `100·expm1(4β)` |
| **M1** | Complementario | `dy ~ season + transition` (0,25 en 2018Q3–2019Q2) | Desplazamiento total de nivel del log-cociente, repartido en cuatro trimestres y permanente en niveles. `100·expm1(b)` |
| Descomposición | **Exclusivamente interpretativo** | Regresiones separadas de las **primeras diferencias logarítmicas** de las ventas de China (Δlog China) y de AP Other (Δlog AP Other) con la especificación M0. Como dy = Δlog China − Δlog AP Other y los regresores son los mismos, la diferencia de coeficientes reproduce el de M0 (comprobación algebraica en el script) | Indica si el cambio proviene de China o de AP Other. No se realizan contrastes confirmatorios adicionales con estas regresiones |

**Ventana de M1.** La ventana 2018Q3–2019Q2 corresponde a la fase inicial de la escalada arancelaria de 2018–2019: entrada en vigor de la lista 1 (6 de julio de 2018) y de la lista 2 (23 de agosto de 2018) de la Sección 301, la lista 3, anunciada el 21 de septiembre de 2018 (83 FR 47974), y su modificación publicada el 9 de mayo de 2019 (84 FR 20459). Los cuatro trimestres con peso 0,25 son una **representación estilizada**: no se supone que el ajuste sea uniforme ni que concluya en 2019Q2.

**Verificación del script.** ChatGPT verificó el archivo R corregido, incluida la incorporación de la descomposición (bloque 6, con su comprobación algebraica), las sensibilidades, la compuerta de aprobación y las trayectorias económicas, según lo informado al redactar este protocolo. Claude no revisó la versión corregida del script.

### Sensibilidades (rol: robustez, no pruebas adicionales de significancia)

- Inferencia alternativa para M0: clásica, HC3 y HAC(4).
- M1 con HAC(1), clásica, HC3 y HAC(4).
- Primer trimestre plenamente expuesto: 2018Q4.
- COVID: un indicador único para 2020Q1 y 2020Q2. Es una sensibilidad, no un control: 2020 también contiene el acopio asociado a las restricciones a Huawei.
- Extensión hasta 2025 con datos de primera publicación.

### Análisis exploratorios (sin p-valor)

- Intervención desde 2022Q4, comparada con todo el período anterior.
- Perfil de fechas placebo (24 fechas, 2017Q2–2023Q1). Para fechas posteriores a 2018Q3, la ventana "previa" ya contiene el evento real; por eso se lee como **escaneo de quiebres**, no como placebo limpio.
- **Escenarios ilustrativos.** La trayectoria de continuación se calcula con un modelo estacional **estimado exclusivamente con las 13 observaciones previas** y se extrapola a los 26 trimestres posteriores. Extrapola 13 trimestres de crecimiento previo a 26 trimestres y se presenta como ilustración.
- **Trayectoria de referencia implícita en M0.** Se obtiene de M0 fijando D = 0, con los coeficientes estacionales estimados con las 39 observaciones. Es una trayectoria distinta de la anterior y se presenta por separado (traducción del β a participaciones).
- Ninguna de las dos es un contrafactual causal.

## 5. Calibración de tamaño y potencia (resultados definitivos)

**Configuración:** semilla 20261128, 5.000 repeticiones, α = 0,05 bilateral, 39 observaciones, procesos con ρ₁ = 0 (AR1_0), −0,10 (AR1_negative), +0,30 (AR1_positive) y −0,5 (MA1_diff_noise). Cada una con σ del modelo nulo estacional de muestra completa (σ_full) y de la submuestra previa (σ_pre). No se estimó ningún coeficiente de intervención.

### 5.1 Efecto mínimo detectable (80% de potencia, test clásico)

| σ | Valor | MDE (β por trimestre) | Cambio anual del cociente |
|---|---|---|---|
| Completa | 0,04942 | 0,04858 | −17,66% |
| Previa | 0,04253 | 0,04181 | −15,40% |

Acumulado sobre 26 trimestres (β·26 respecto de la trayectoria sin cambio, sin estacionalidad), el MDE equivale a una caída del cociente de unos 72% (σ completa) y 66% (σ previa).

### 5.2 Tamaño empírico bajo H₀ (β = 0)

| σ | Proceso | ρ₁ | Clásico | HAC(1) | Error MC HAC(1) |
|---|---|---|---|---|---|
| Completa | AR1_0 | 0 | 4,88% | **6,14%** | 0,0034 |
| Completa | AR1_negative | −0,1 | 3,20% | 5,10% | 0,0031 |
| Completa | AR1_positive | +0,3 | **13,24%** | **11,92%** | 0,0046 |
| Completa | MA1_diff_noise | −0,5 | 0,00% | 0,00% | 0 |
| Previa | AR1_0 | 0 | 4,76% | **6,50%** | 0,0035 |
| Previa | AR1_negative | −0,1 | 3,78% | 5,52% | 0,0032 |
| Previa | AR1_positive | +0,3 | **14,70%** | **12,84%** | 0,0047 |
| Previa | MA1_diff_noise | −0,5 | 0,00% | 0,00% | 0 |

### 5.3 Potencia (σ completa, ρ = 0)

| β (por trimestre) | Cambio anual del cociente | Clásico | HAC(1) | Error MC HAC(1) |
|---|---|---|---|---|
| −0,05 | −18,13% | 82,30% | 83,26% | 0,0053 |
| −0,04 | −14,79% | 62,94% | 65,46% | 0,0067 |
| −0,03 | −11,31% | 39,92% | 43,02% | 0,0070 |
| −0,02 | −7,69% | 20,90% | 23,76% | 0,0060 |

La consola solo mostró estas filas. Los demás escenarios están en `output/tables/phase3/intervention20/05_power_and_size.csv`.

### 5.4 Lectura de la calibración

1. **HAC(1) sobrerrechaza con ρ = 0**: 6,1% y 6,5%, más de tres errores de Monte Carlo por encima del 5% nominal. Su potencia algo mayor en la tabla 5.3 refleja en parte ese tamaño inflado, no una ventaja real.
2. **HAC(1) es razonable con ρ = −0,1** (5,1% y 5,5%), donde el test clásico es conservador (3,2% y 3,8%).
3. **Con ρ = +0,3 ningún método tiene tamaño aceptable** (12–15%).
4. **El caso MA(1) con ρ₁ = −0,5 da 0% de rechazo con ambos errores estándar.** Es el **caso límite de un MA(1) no invertible**: con ruido en niveles, la media de los cambios posteriores casi se telescopea y su varianza real es mucho menor que la estimada (interpretación de este protocolo, no verificada por separado). Los diagnósticos de la sección 5.5 no sugieren este régimen, aunque no pueden excluirlo con certeza. No se agrega un modelo en niveles.
5. **Potencia limitada.** Solo cambios grandes son detectables con 80% de potencia (sección 5.1).

### 5.5 Diagnóstico residual del modelo nulo (`dy ~ season`, sin D)

Resultados ya obtenidos:

- n = 39 (13 observaciones previas y 26 posteriores), desviación estándar residual = 0,04942008 con 35 gl (coincide con `sigma_full`), R² = 0,348, R² ajustado = 0,2921.
- Coeficientes: intercepto −0,04224 (EE 0,01647; p = 0,0148); season2 +0,09753 (EE 0,02271; p = 0,000132); season3 +0,05180 (p = 0,0287); season4 +0,04270 (p = 0,0684).
- Residuos: mín. −0,107542; 1.er cuartil −0,035116; mediana −0,000913; 3.er cuartil 0,040043; máx. 0,071282.

**Autocorrelación de los residuos.** ACF en los rezagos 1 a 12: −0,103; −0,091; −0,031; −0,145; +0,172; −0,065; +0,053; +0,050; +0,132; −0,061; +0,119; −0,154. Ninguno sale de las bandas de 95% (≈ ±0,32 con n = 39) y la PACF tampoco muestra rezagos fuera de banda.

| Diagnóstico | Resultado |
|---|---|
| ACF, rezago 1 | −0,103 |
| ACF, rezagos 2 a 4 | −0,091; −0,031; −0,145 |
| Ljung-Box, rezago 4 | X² = 1,8038; gl = 4; p = 0,7718 |
| Ljung-Box, rezago 8 | X² = 3,6696; gl = 8; p = 0,8856 |
| Trimestre del residuo mínimo (−0,1075) | 2018Q4 |

Los contrastes de Ljung-Box se calcularon sin ajustar los grados de libertad por los regresores del modelo, por lo que son aproximados.

**Lectura.**

- **No se encontró evidencia clara de dependencia residual**: ninguna autocorrelación sale de las bandas de 95% y Ljung-Box no rechaza la ausencia de autocorrelación.
- Con ρ₁ ≈ −0,10, el punto estimado queda entre las filas ρ = 0 y ρ = −0,1 de la tabla 5.2. Allí HAC(1) tiene un tamaño empírico de 5,1% a 6,5% y el test clásico de 3,2% a 4,9%.
- **Alcance limitado del diagnóstico.** Con n = 39, el error estándar de cada autocorrelación es de unos 0,16, de modo que el intervalo aproximado para ρ₁ es de ±0,3 en torno al punto estimado. Los diagnósticos **no permiten descartar con certeza autocorrelaciones grandes ni identificar el verdadero proceso generador de los residuos**.
- **Estos diagnósticos respaldan mantener la especificación acordada** (MCO sin términos autorregresivos y HAC(1) como inferencia principal, sección 6.1) y no motivan una enmienda ni un modelo en niveles.
- **Residuo mínimo.** Corresponde a **2018Q4** (−0,1075, unas 2,2 desviaciones), el primer trimestre plenamente expuesto y el segundo con `D = 1`. Se registra **únicamente como observación descriptiva**: no modifica 2018Q3 como fecha principal ni agrega especificaciones.

## 6. Inferencia y reglas de interpretación

### 6.1 Inferencia principal

- Estimación por **MCO, sin términos autorregresivos**. La posible dependencia temporal se trata únicamente mediante errores estándar.
- M0 con errores estándar **Newey-West HAC(1)** (Bartlett, sin prewhitening, ajuste de muestra finita n/(n−k)), distribución t con n−k gl y contraste bilateral de nivel 0,05.
- El p-valor HAC(1) se interpreta como **nominal**, dadas las distorsiones de tamaño de la sección 5 (sobrerrechazo leve con ρ ≈ 0; fuerte con ρ positivo, que los diagnósticos no sugieren pero no pueden excluir con certeza).
- Sensibilidades acordadas: errores clásicos, HC3 y HAC(4) para M0; los mismos más HAC(1) para M1; el resto de la sección 4.
- **Alcance congelado.** No se realizarán nuevas simulaciones ni se agregarán especificaciones antes de ejecutar `estimation`. Cualquier cambio posterior a esta versión y anterior a la ejecución se registra como **enmienda fechada** en la sección 10. Una vez ejecutada la estimación, no se cambia el método principal; se reportan todas las alternativas.

### 6.2 Reporte obligatorio

Para cada modelo: estimación, error estándar, intervalo de confianza de 95% en la escala del coeficiente y en la escala económica anualizada (M0) o de desplazamiento total (M1), junto con la sensibilidad a los métodos de la sección 4.

### 6.3 Lectura de resultados

- Un **no-rechazo no implica ausencia de cambio económico**. Con el MDE de la sección 5.1, un no-rechazo es compatible con efectos moderados. La conclusión se apoya en el intervalo de confianza.
- Un rechazo tampoco es evidencia causal, y su p-valor es nominal.
- Orden de magnitud descriptivo (no es la estimación de M0 ni evidencia): con datos anuales, el cociente China/AP Other crece unos 9,8% anual entre 2015 y 2018 y cae unos 0,8% anual entre 2018 y 2024. La diferencia equivale a β ≈ −0,025 por trimestre, aproximadamente la mitad del MDE, con potencia de referencia de entre ≈21% (β = −0,02) y ≈40% (β = −0,03). Se registra para que un resultado no significativo no se lea como sorpresa ni como prueba de ausencia de cambio.
- La decisión de qué se concluye se toma sobre la estimación y su intervalo, no sobre el cruce de un umbral.

## 7. Lectura descriptiva previa (no son resultados de modelos)

### 7.1 Datos anuales, China y AP Other (miles de millones USD)

| Año | China | AP Other | Participación de China |
|---|---|---|---|
| 2015 | 98,58 | 102,51 | 49,02% |
| 2016 | 107,64 | 100,71 | 51,66% |
| 2017 | 131,49 | 117,33 | 52,85% |
| 2018 | 158,46 | 124,41 | 56,02% |
| 2019 | 144,48 | 113,40 | 56,03% |
| 2020 | 151,47 | 119,52 | 55,90% |
| 2021 | 192,48 | 150,51 | 56,12% |
| 2022 | 180,48 | 150,45 | 54,54% |
| 2023 | 155,13 | 135,30 | 53,41% |
| 2024 | 185,10 | 152,34 | 54,85% |
| 2025* | 217,89 | 219,84 | 49,78% |

\* Primera publicación.

### 7.2 Tres momentos descriptivos

Son lecturas de los datos, **no quiebres estadísticamente demostrados**:

1. **2015–2018, expansión relativa.** La participación sube 7,00 pp (49,02% → 56,02%). Crecimiento acumulado: China +60,74%, AP Other +21,36% (tasas anuales compuestas ≈17,1% y ≈6,7%).
2. **2018–2021, estabilización.** La participación pasa de 56,02% a 56,12% (+0,10 pp). Con tasas anuales compuestas de ≈6,7% (China) y ≈6,6% (AP Other), el crecimiento es prácticamente igual.
3. **Desde 2022, debilitamiento relativo.** El máximo anual es 2021; la participación cae a 54,54% en 2022 y a 54,85% en 2024 (−1,26 pp respecto de 2021).

Para 2018–2024, China crece +16,81% (≈2,6% anual) y AP Other +22,45% (≈3,4% anual). La ligera inversión depende del año final elegido, porque la diferencia aparece sobre todo en 2022–2024. China sigue creciendo en términos acumulados después de 2018, aunque con caídas en 2019, 2022 y 2023.

### 7.3 El año 2025

- Ambos mercados se expanden: China +17,71% y AP Other +44,31%. La participación cae a 49,78% (−5,08 pp) porque AP Other crece más, **no** porque las ventas a China retrocedan.
- Es primera publicación y su horizonte de revisión difiere del de 2015–2024 (sección 2.3). No entra en la muestra principal.
- **No se atribuye el crecimiento de AP Other a memoria, a inteligencia artificial ni a ningún otro factor.** Es una hipótesis abierta que requeriría datos por categoría de producto, que esta fase no utiliza.

### 7.4 Contexto mundial (descriptivo)

- Ventas mundiales WSTS: 468,78 (2018) → 795,64 (2025), +69,7% nominal; con ciclos pronunciados (2019: −12,05%; 2023: −8,22%).
- Participación de América: 21,85% (2021) → 30,94% (2024); Asia-Pacífico: 61,70% → 53,51%.
- Por la definición de la sección 2.2, estas cifras describen destinos de envío; no deben leerse como localización de la producción ni como efecto de políticas industriales.

## 8. Registro de divulgación: qué se conocía antes de congelar el protocolo

1. Se conocían los resultados de los análisis de quiebres de fases anteriores.
2. Se conocían las tablas descriptivas 01–03 (contexto mundial y regional, contexto de China y serie trimestral). Se generan en la etapa de calibración y la 03 contiene la serie trimestral de resultado, por lo que **la calibración no fue ciega** respecto de los datos.
3. σ se calibró con los residuos del modelo nulo estacional (sin D) de la muestra observada.
4. **M0 ya había sido seleccionado como modelo principal antes de las últimas tablas descriptivas.** Posteriormente, esas tablas reforzaron su plausibilidad económica. Eso no constituye evidencia a favor de M0 y no altera su rol.
5. La lectura en tres momentos (sección 7.2) se formuló después de ver las series anuales.
6. En esta fase no se estimó ningún modelo de intervención sobre la serie observada antes de la aprobación. Sí se estimó el modelo nulo estacional (sin D) para calibrar σ.
7. Se conocían los diagnósticos residuales del modelo nulo (ACF, Ljung-Box y el residuo mínimo en 2018Q4, sección 5.5) antes de la aprobación. No modificaron el método de inferencia, los modelos ni la fecha principal del evento.
8. El diseño es **retrospectivo** (sección 3): la fecha del evento, los modelos y la ventana de M1 se definieron con conocimiento de eventos posteriores y de resultados de fases anteriores.

## 9. Compuerta de ejecución

La etapa `estimation` solo se ejecuta si:

- existe este protocolo (`docs/phase3c_protocol.md`) y los resultados de la calibración;
- la variable de aprobación explícita está definida:

```r
Sys.setenv(SEMICON_S20_STAGE    = "estimation")
Sys.setenv(SEMICON_S20_APPROVED = "yes")
```

No se utiliza verificación por MD5. La aprobación es una decisión humana que se registra en el encabezado de este documento.

Orden de ejecución: (1) completar los campos del encabezado y firmar la aprobación; (2) definir las dos variables de arriba; (3) ejecutar `source("R/20_policy_intervention_models.R", encoding = "UTF-8")`. No se realizan nuevas simulaciones ni se modifica el repositorio como parte de la aprobación.

## 10. Enmiendas

Sin enmiendas a la fecha de redacción (2026-12-10).

| Fecha | Cambio | Motivo | Aprobó |
|---|---|---|---|
| | | | |

## 11. Limitaciones generales

- Diseño retrospectivo y posibles efectos de anticipación dentro del período previo (sección 3).
- Muestra pequeña: 13 trimestres previos y 26 posteriores.
- Potencia limitada y tamaño dependiente de la autocorrelación (sección 5).
- AP Other puede verse afectado por la misma escalada comercial (por ejemplo, desvío de ensamblaje); el cociente no distingue entre caída de China y alza del resto. La descomposición ayuda, pero no resuelve esa contaminación.
- Series nominales, sin controles por precios, ciclo de producto ni demanda.
- Ventas por destino de envío, no por producción ni consumo final.
- Todos los resultados son asociaciones históricas.

## 12. Fuentes

- WSTS, *Product Classification 2021*: https://www.semiconductors.org/wp-content/uploads/2021/02/Product_Classification_2021.pdf (definición de región como lugar de envío a cliente final, distribuidor o consignatario).
- SIA, *Semiconductor Market Data*: https://www.semiconductors.org/data-resources/market-data/ (envíos por región de destino).
- USTR, aviso del 20 de junio de 2018 (83 FR 28710), acción inicial bajo la Sección 301: https://www.govinfo.gov/content/pkg/FR-2018-06-20/html/2018-13248.htm
- Federal Register, 6 de mayo de 2026, resumen de las acciones de la Sección 301 (listas 1 a 3 y modificaciones, incluida 84 FR 20459): https://www.federalregister.gov/documents/2026/05/06/2026-08806/initiation-of-second-four-year-review-process-chinas-acts-policies-and-practices-related-to
- Salidas de calibración del script 20: `output/tables/phase3/intervention20/` (`04_analytical_mde.csv`, `05_power_and_size.csv`) y tablas descriptivas `01_`–`03_`.

## 13. Lista de verificación antes de aprobar

- [x] Calibración de tamaño y potencia cerrada (sección 5).
- [x] Diagnósticos del modelo nulo registrados (sección 5.5).
- [x] Justificación de la fecha 2018Q3 completada (sección 3).
- [x] Rol de la descomposición confirmado: exclusivamente interpretativo (sección 4).
- [ ] Completar la versión/fecha del script en el encabezado.
- [ ] Firmar la aprobación en el encabezado.

Pendiente no bloqueante: explicación de la diferencia de 2025 en la reconciliación (sección 2.4).
