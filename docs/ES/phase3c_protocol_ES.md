# Protocolo Fase 3C: modelos de intervención (script 20)

[English](../EN/phase3c_protocol.md) | **Español**

**Proyecto:** Semiconductores II
**Script:** `R/20_policy_intervention_models.R` (versión corregida)
**Estado:** Documento de cierre; especificaciones de la versión de trabajo conservadas.
**Fecha de redacción:** 2026-12-10
**Calibración y diagnósticos del modelo nulo:** ejecución local entre el 9 y el 10 de diciembre de 2026; los resultados se presentan en la sección 5.
**Versión de referencia:** script 20 incorporado en el commit `5913c09`, según la revisión del repositorio comunicada por Claudio. No se conserva un identificador de versión asociado a la ejecución original.
**Registro de ejecución y aprobación:** la estimación se ejecutó localmente el 10 de diciembre de 2026, con la compuerta habilitada. No se conserva una constancia de aprobación fechada antes de esa ejecución; véase la sección 9.

> Todos los resultados de esta fase son **asociaciones entre períodos históricos, no efectos causales**.

---

## 0. Decisiones incorporadas en este protocolo

| # | Decisión | Sección |
|---|---|---|
| 1 | M0 es el modelo principal; M1 es complementario | 4 |
| 2 | Lectura descriptiva en tres momentos: cambio del crecimiento relativo a partir de 2018; participación casi estable hasta 2021 y debilitamiento desde 2022 | 7.2 |
| 3 | 2025 se interpreta como expansión de ambos mercados, especialmente de AP Other, con distinto horizonte de revisión | 7.3 |
| 4 | El crecimiento de AP Other no se atribuye todavía a memoria ni a IA | 7.3 |
| 5 | WSTS asigna las ventas por destino del envío, no por domicilio de facturación ni lugar de producción | 2.2 |
| 6 | Se incorporan los resultados de la calibración del tamaño y la potencia, junto con las limitaciones de HAC(1) | 5 |
| 7 | HAC(1) se mantiene como inferencia principal, con las sensibilidades acordadas | 6.1 |
| 8 | La falta de rechazo no implica que el cambio económico sea nulo; siempre se informan los intervalos de confianza | 6.3 |
| 9 | Se registra qué se conocía antes de congelar el protocolo | 8 |
| 10 | Compuerta de ejecución con `SEMICON_S20_APPROVED = "yes"`; no verifica una huella MD5 | 9 |
| 11 | Estimación por MCO sin términos autorregresivos; la dependencia temporal se trata solo con errores estándar Newey-West HAC(1) | 6.1 |
| 12 | Antes de ejecutar `estimation`, se cerraron la calibración y los diagnósticos: no se harían nuevas simulaciones ni se agregarían especificaciones | 6.1, 9 |
| 13 | El residuo más negativo (2018Q4) se registra solo como observación descriptiva; no modifica la fecha principal (2018Q3) | 5.5 |
| 14 | 2018Q3 se justifica por la entrada en vigor de la primera ronda de aranceles de la Sección 301 (6 de julio de 2018, 83 FR 28710); el diseño es retrospectivo | 3, 8 |
| 15 | La descomposición usa primeras diferencias logarítmicas de las ventas de China y AP Other; es exclusivamente interpretativa, sin contrastes confirmatorios | 4 |
| 16 | Los diagnósticos residuales no permiten descartar con certeza autocorrelaciones grandes ni identificar el proceso generador; respaldan mantener la especificación | 5.5 |
| 17 | El caso extremo del Monte Carlo se describe como límite de un MA(1) no invertible | 5.4 |
| 18 | La ventana de M1 se justifica por la escalada arancelaria de 2018–2019, como representación estilizada | 4 |
| 19 | "China" incluye Hong Kong y Macao, conforme al marco económico aprobado | 2.2 |
| 20 | Los escenarios ilustrativos usan un modelo estacional estimado solo con las observaciones previas; se distingue de la trayectoria de referencia implícita en M0 | 4 |

---

## 1. Propósito y alcance

Evaluar si, a partir de 2018Q3, cambió el crecimiento de las ventas de semiconductores destinadas a China en relación con las destinadas al resto de Asia Pacific, y cuantificar la magnitud de ese cambio junto con su incertidumbre.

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
- "AP Other" es el resto de la región Asia Pacific de WSTS, es decir, excluye a China en el sentido anterior; no es una región homogénea.
- Las ventas de una región no equivalen a producción industrial localizada allí.
- "Americas" es una región comercial de WSTS, no solo Estados Unidos.

Fuentes: WSTS *Product Classification 2021* (definición de regiones) y la página de datos de mercado de SIA; ver sección 12.

### 2.3 Versión de los datos

- Para 2015–2024 se utiliza la versión de los datos revisada a 12 meses, identificada como `plus_12_months`.
- Para 2025 se utiliza la primera publicación, identificada como `first_release`, cuyo horizonte de revisión difiere del resto de la serie.
- La muestra principal termina en 2024Q4. El dato de 2025 solo se incorpora en el análisis de sensibilidad que extiende la muestra.
- El primer cambio de 2025 (2025Q1) coincide con el paso de una versión de los datos a otra; por eso, se interpreta con cautela.

### 2.4 Reconciliación de datos

La suma de China y Asia Pacific Other coincide con el total de la región Asia Pacific de WSTS, con diferencias inferiores a ±0,05 mil millones de USD, en 2015–2022 y 2024. Las excepciones son:

| Año | China + AP Other | WSTS Asia Pacific | Diferencia |
|---|---|---|---|
| 2023 | 290,43 | 289,99 | +0,44 |
| 2025 | 437,73 | 439,75 | −2,02 (−0,46%) |

La causa de estas diferencias no está identificada. Una posible explicación —que no se ha verificado— es que las fuentes utilicen distintos plazos de revisión. El total mundial 2025 de la serie (795,64) coincide con el valor publicado por WSTS (≈795,6).

## 3. Resultado y muestra principal

- `y = log(China / AP Other)`. Equivale al logit de la participación de China dentro de China + AP Other.
- `dy` es la primera diferencia trimestral de `y`.
- Muestra principal: 39 cambios trimestrales, 2015Q2–2024Q4, con **13 trimestres previos** (hasta 2018Q2) y **26 posteriores** (desde 2018Q3).
- `D = 1` desde 2018Q3.
- Estacionalidad: tres variables indicadoras trimestrales en todos los modelos.

**Justificación de 2018Q3.** Es el trimestre en que entró en vigor la primera ronda de aranceles de la Sección 301 sobre las importaciones procedentes de China: el 6 de julio de 2018 (lista 1; aviso del USTR del 20 de junio de 2018, 83 FR 28710). La fecha se fija por un acontecimiento institucional concreto; no se estima a partir de las series.

**Carácter retrospectivo del diseño.** La fecha del evento, los modelos y la ventana de M1 se definieron retrospectivamente, con conocimiento de acontecimientos posteriores y de los resultados de fases anteriores (sección 8). Anuncios previos —como la determinación y la lista propuesta en el aviso del 6 de abril de 2018 (83 FR 14906)— pudieron generar efectos de anticipación durante el período previo. Por eso, los resultados se interpretan como asociaciones históricas, no como los de un experimento diseñado antes de observar los datos.

## 4. Modelos

| Modelo | Rol | Especificación | Interpretación |
|---|---|---|---|
| **M0** | **Principal** | `dy ~ season + D` | Cambio sostenido en el crecimiento trimestral del cociente. Expresión anualizada: `100·expm1(4β)` |
| **M1** | Complementario | `dy ~ season + transition` (0,25 en 2018Q3–2019Q2) | Desplazamiento total y permanente del nivel del logaritmo del cociente, distribuido en cuatro trimestres. Expresión: `100·expm1(b)` |
| Descomposición | **Exclusivamente interpretativo** | Regresiones separadas de las **primeras diferencias logarítmicas** de las ventas de China (Δlog China) y de AP Other (Δlog AP Other) con la especificación M0. Como `dy = Δlog China − Δlog AP Other` y los regresores son los mismos, la resta de los coeficientes de ambas regresiones reproduce los coeficientes de M0 (comprobación algebraica en el script) | Indica si el cambio proviene de China o de AP Other. No se realizan contrastes confirmatorios adicionales con estas regresiones |

**Ventana de M1.** El período 2018Q3–2019Q2 representa la etapa inicial de la escalada arancelaria de 2018–2019: la entrada en vigor de las listas 1 (6 de julio de 2018) y 2 (23 de agosto de 2018) de la Sección 301, el anuncio de la lista 3 el 21 de septiembre de 2018 (83 FR 47974) y su modificación, publicada el 9 de mayo de 2019 (84 FR 20459). Asignar un peso de 0,25 a cada uno de los cuatro trimestres es una **representación estilizada**: no supone que el ajuste haya sido uniforme ni que haya terminado en 2019Q2.

**Verificación del script.** Para el cierre se examinó la copia adjunta del script 20 y se contrastaron sus resultados con las salidas de consola compartidas por el autor. Claudio también informó que había revisado el código y las tablas incluidas en el commit `5913c09`. Estas comprobaciones no equivalen a reproducir de forma independiente la ejecución local.

### Análisis de sensibilidad (para evaluar la robustez, no como pruebas adicionales de significación estadística)

- Inferencia alternativa para M0: clásica, HC3 y HAC(4).
- M1 con HAC(1), clásica, HC3 y HAC(4).
- Primer trimestre plenamente expuesto: 2018Q4.
- Indicador para 2020Q1 y 2020Q2, asociados a la pandemia de COVID-19. Es un análisis de sensibilidad, no un control: 2020 también incluye la acumulación de inventarios vinculada a las restricciones impuestas a Huawei.
- Extensión hasta 2025 con datos de primera publicación.

### Análisis exploratorios (sin p-valor)

- Intervención desde 2022Q4, comparada con todo el período anterior.
- Análisis de 24 fechas candidatas (2017Q2–2023Q1). Para las fechas posteriores a 2018Q3, la ventana «previa» ya incluye el evento real. Por eso, este ejercicio se interpreta como una **búsqueda exploratoria de posibles fechas de quiebre**, no como una prueba placebo limpia.
- **Escenarios ilustrativos.** La trayectoria de continuación se calcula con un modelo estacional **estimado exclusivamente con las 13 observaciones previas** y se extrapola a los 26 trimestres posteriores. Extrapola 13 trimestres de crecimiento previo a 26 trimestres y se presenta como ilustración.
- **Trayectoria de referencia implícita en M0.** Se obtiene a partir de M0 al fijar D = 0 y utilizar los coeficientes estacionales estimados con las 39 observaciones. Es distinta de la extrapolación anterior y se presenta por separado para traducir el coeficiente β a participaciones.
- Ninguna de las dos es un contrafactual causal.

## 5. Calibración de tamaño y potencia (resultados definitivos)

**Configuración:** semilla 20261128, 5.000 repeticiones, nivel de significación bilateral α = 0,05 y 39 observaciones. Se consideraron procesos con ρ₁ = 0 (AR1_0), −0,10 (AR1_negative), +0,30 (AR1_positive) y −0,5 (MA1_diff_noise). Cada proceso se evaluó con σ del modelo nulo estacional estimado para la muestra completa (σ_full) y para la submuestra previa al evento (σ_pre). No se estimó ningún coeficiente de intervención.

### 5.1 Efecto mínimo detectable (80% de potencia, prueba clásica)

| σ | Valor | MDE (β por trimestre) | Cambio anual del cociente |
|---|---|---|---|
| Completa | 0,04942 | 0,04858 | −17,66% |
| Previa | 0,04253 | 0,04181 | −15,40% |

Acumulado durante 26 trimestres (β·26 respecto de la trayectoria sin cambio y sin estacionalidad), el efecto mínimo detectable equivale a una caída del cociente de aproximadamente 72% con σ de la muestra completa y 66% con σ de la submuestra previa.

### 5.2 Tasa de rechazo bajo la hipótesis nula (H₀: β = 0)

| σ | Proceso | ρ₁ | Prueba clásica | HAC(1) | Error Monte Carlo de HAC(1) |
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

| β (por trimestre) | Cambio anual del cociente | Prueba clásica | HAC(1) | Error Monte Carlo de HAC(1) |
|---|---|---|---|---|
| −0,05 | −18,13% | 82,30% | 83,26% | 0,0053 |
| −0,04 | −14,79% | 62,94% | 65,46% | 0,0067 |
| −0,03 | −11,31% | 39,92% | 43,02% | 0,0070 |
| −0,02 | −7,69% | 20,90% | 23,76% | 0,0060 |

La salida de consola mostró únicamente estas filas. Los demás escenarios están disponibles en `output/tables/phase3/intervention20/05_power_and_size.csv`.

### 5.4 Lectura de la calibración

1. **HAC(1) presenta una tasa de rechazo superior a la nominal cuando ρ = 0**: 6,1% y 6,5%, más de tres errores de Monte Carlo por encima del 5% esperado. La potencia algo mayor que muestra la tabla 5.3 refleja, en parte, esa distorsión; no constituye una ventaja real.
2. **HAC(1) ofrece resultados razonables con ρ = −0,1** (5,1% y 5,5%). En ese escenario, la prueba clásica es conservadora (3,2% y 3,8%).
3. **Con ρ = +0,3, ninguno de los dos métodos mantiene un tamaño aceptable**: las tasas de rechazo se ubican entre 12% y 15%.
4. **El caso MA(1) con ρ₁ = −0,5 arroja una tasa de rechazo de 0% con ambos métodos de cálculo del error estándar.** Corresponde al **caso límite de un MA(1) no invertible**: cuando el ruido está en niveles, los cambios sucesivos tienden a cancelarse al sumarlos y la varianza resultante puede ser mucho menor que la estimada. Esta es la interpretación adoptada en el protocolo; no se verificó por separado. Los diagnósticos de la sección 5.5 no apuntan a este comportamiento, aunque tampoco permiten descartarlo con certeza. No se incorpora un modelo en niveles.
5. **Potencia limitada.** Solo los cambios de gran magnitud pueden detectarse con una potencia del 80% (sección 5.1).

### 5.5 Diagnóstico de los residuos del modelo nulo (`dy ~ season`, sin D)

Resultados ya obtenidos:

- n = 39 (13 observaciones previas y 26 posteriores), desviación estándar residual = 0,04942008 con 35 gl (coincide con `sigma_full`), R² = 0,348, R² ajustado = 0,2921.
- Coeficientes: intercepto −0,04224 (EE 0,01647; p = 0,0148); season2 +0,09753 (EE 0,02271; p = 0,000132); season3 +0,05180 (p = 0,0287); season4 +0,04270 (p = 0,0684).
- Residuos: mín. −0,107542; 1.er cuartil −0,035116; mediana −0,000913; 3.er cuartil 0,040043; máx. 0,071282.

**Autocorrelación de los residuos.** La función de autocorrelación (ACF) en los rezagos 1 a 12 toma los siguientes valores: −0,103; −0,091; −0,031; −0,145; +0,172; −0,065; +0,053; +0,050; +0,132; −0,061; +0,119; −0,154. Ninguno supera las bandas del 95% (≈ ±0,32 con n = 39), y la función de autocorrelación parcial (PACF) tampoco presenta valores fuera de esas bandas.

| Diagnóstico | Resultado |
|---|---|
| ACF, rezago 1 | −0,103 |
| ACF, rezagos 2 a 4 | −0,091; −0,031; −0,145 |
| Ljung-Box, rezago 4 | X² = 1,8038; gl = 4; p = 0,7718 |
| Ljung-Box, rezago 8 | X² = 3,6696; gl = 8; p = 0,8856 |
| Trimestre del residuo más negativo (−0,1075) | 2018Q4 |

Los contrastes de Ljung–Box se calcularon sin ajustar los grados de libertad por los regresores del modelo; por eso, sus resultados son aproximados.

**Lectura.**

- **No se encontró evidencia clara de dependencia en los residuos**: ninguna autocorrelación supera las bandas del 95% y la prueba de Ljung–Box no permite rechazar la hipótesis nula de ausencia de autocorrelación.
- Con ρ₁ ≈ −0,10, el punto estimado queda entre las filas ρ = 0 y ρ = −0,1 de la tabla 5.2. Allí HAC(1) tiene un tamaño empírico de la prueba de 5,1% a 6,5% y el contraste clásico de 3,2% a 4,9%.
- **Alcance limitado del diagnóstico.** Con n = 39, el error estándar de cada autocorrelación es de aproximadamente 0,16. Por tanto, un intervalo orientativo para ρ₁ se extiende unos ±0,3 alrededor de la estimación puntual. Los diagnósticos **no permiten descartar con certeza autocorrelaciones importantes ni identificar el verdadero proceso generador de los residuos**.
- **Estos diagnósticos respaldan mantener la especificación acordada** (MCO sin términos autorregresivos y HAC(1) como inferencia principal, sección 6.1) y no motivan una enmienda ni un modelo en niveles.
- **Residuo más negativo.** Se observa en **2018Q4** (−0,1075, unas 2,2 desviaciones estándar), el primer trimestre plenamente expuesto y el segundo con `D = 1`. Se registra **solo como observación descriptiva**: no cambia la fecha principal, 2018Q3, ni justifica agregar nuevas especificaciones.

## 6. Método de inferencia y reglas de interpretación

### 6.1 Inferencia principal

- Estimación por **MCO, sin términos autorregresivos**. La posible dependencia temporal se trata únicamente mediante errores estándar.
- Para M0 se utilizan errores estándar **Newey–West HAC(1)** (ponderación de Bartlett, sin preblanqueo y con el ajuste de muestra finita n/(n−k)); la inferencia se basa en una distribución t con n−k grados de libertad y una prueba bilateral al 5%.
- El p-valor de HAC(1) se considera **nominal**, dadas las distorsiones en el tamaño de la prueba documentadas en la sección 5: la tasa de rechazo supera levemente el nivel nominal con ρ ≈ 0 y lo supera en mayor medida cuando ρ es positivo. Los diagnósticos no sugieren este último caso, pero tampoco permiten descartarlo con certeza.
- Sensibilidades acordadas: errores clásicos, HC3 y HAC(4) para M0; los mismos más HAC(1) para M1; el resto de la sección 4.
- **Alcance fijado antes de la estimación.** Antes de ejecutar `estimation`, se cerró el diseño: no se harían nuevas simulaciones ni se agregarían especificaciones. Cualquier cambio previo a la ejecución habría debido registrarse como **enmienda fechada** en la sección 10. Una vez realizada la estimación, el método principal se mantuvo y se informaron las especificaciones alternativas acordadas.

### 6.2 Información que debe reportarse

Para cada modelo deben informarse la estimación, el error estándar y el intervalo de confianza del 95%, tanto en la escala del coeficiente como en la escala económica anualizada (M0) o de desplazamiento total (M1). También deben presentarse los análisis de sensibilidad descritos en la sección 4.

### 6.3 Lectura de resultados

- **La falta de rechazo no implica que el cambio económico sea nulo.** A la luz del efecto mínimo detectable de la sección 5.1, la prueba puede no rechazar la hipótesis nula incluso si existe un efecto moderado. Por eso, la interpretación debe considerar el intervalo de confianza.
- El rechazo de la hipótesis nula tampoco demostraría una relación causal; además, el p-valor es nominal.
- Orden de magnitud descriptivo (no corresponde a la estimación de M0 ni constituye evidencia del modelo): con los datos anuales, el cociente China/AP Other creció alrededor de 9,8% por año entre 2015 y 2018 y cayó cerca de 0,8% por año entre 2018 y 2024. La diferencia equivale a β ≈ −0,025 por trimestre, aproximadamente la mitad del MDE, con potencia de referencia de entre ≈21% (β = −0,02) y ≈40% (β = −0,03). Se registra para que un resultado no significativo no se lea como sorpresa ni como prueba de ausencia de cambio.
- La conclusión debe basarse en la estimación y en su intervalo de confianza, no únicamente en que el p-valor quede por encima o por debajo de un umbral.

## 7. Contexto descriptivo previo (no son resultados de los modelos)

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
- Participación de Americas: 21,85% (2021) → 30,94% (2024); Asia Pacific: 61,70% → 53,51%.
- Por la definición de la sección 2.2, estas cifras describen destinos de envío; no deben leerse como localización de la producción ni como efecto de políticas industriales.

## 8. Registro de divulgación de la versión de trabajo: qué se conocía antes de estimar

1. Se conocían los resultados de los análisis de quiebres de fases anteriores.
2. Se conocían las tablas descriptivas 01–03 (contexto mundial y regional, contexto de China y serie trimestral). Se generan en la etapa de calibración y la 03 contiene la serie trimestral de resultado, por lo que **la calibración no fue ciega** respecto de los datos.
3. σ se calibró con los residuos del modelo nulo estacional (sin D) de la muestra observada.
4. **M0 ya había sido seleccionado como modelo principal antes de las últimas tablas descriptivas.** Posteriormente, esas tablas reforzaron su plausibilidad económica. Eso no constituye evidencia a favor de M0 y no altera su rol.
5. La lectura en tres momentos (sección 7.2) se formuló después de ver las series anuales.
6. Antes de habilitar la etapa de estimación no se había ajustado ningún modelo de intervención sobre la serie observada. Sí se había estimado el modelo nulo estacional (sin D) para calibrar σ.
7. Antes de habilitar la etapa de estimación ya se conocían los diagnósticos residuales del modelo nulo (ACF, Ljung–Box y el residuo más negativo, observado en 2018Q4; sección 5.5). No modificaron el método de inferencia, los modelos ni la fecha principal del evento.
8. El diseño es **retrospectivo** (sección 3): la fecha del evento, los modelos y la ventana de M1 se definieron con conocimiento de eventos posteriores y de resultados de fases anteriores.

## 9. Compuerta de ejecución

La etapa `estimation` solo se ejecuta si:

- existe este protocolo (`docs/EN/phase3c_protocol.md`) y los resultados de la calibración;
- la variable de aprobación explícita está definida:

```r
Sys.setenv(SEMICON_S20_STAGE    = "estimation")
Sys.setenv(SEMICON_S20_APPROVED = "yes")
```

La compuerta comprueba la existencia del protocolo y de `05_power_and_size.csv`, además del valor de la variable de aprobación. No verifica el contenido, la versión, la firma ni la fecha del protocolo.

La secuencia prevista era: (1) dejar constancia de la aprobación del protocolo; (2) definir las dos variables indicadas arriba; y (3) ejecutar `source("R/20_policy_intervention_models.R", encoding = "UTF-8")`.

**Registro de procedencia incorporado al cierre (2026-12-10).** Según las marcas de tiempo de los archivos locales comunicadas por Claudio, la calibración se ejecutó el 9 de diciembre a las 23:25 y la estimación, el día 10 a las 02:08 (hora de Montevideo). Estas marcas son indicios, no constancias formales de aprobación. La consola compartida por el autor confirma que la estimación terminó correctamente. La copia del código examinada contiene la compuerta descrita arriba. El protocolo no se encontraba en `docs/` cuando se preparó el commit de consolidación y se incorporó a Git después de la estimación. Por ello, no es posible establecer qué versión exacta del documento estaba disponible durante la ejecución ni cuándo se habría aprobado formalmente. Esta nota deja constancia de esa limitación: no reconstruye una aprobación retroactiva ni modifica los modelos o las reglas de inferencia.

## 10. Enmiendas

La versión de trabajo no registraba enmiendas metodológicas. En el cierre del 10 de diciembre de 2026 se incorporaron las aclaraciones sobre procedencia y verificación de las secciones 0–9 y 13. No se modificaron los modelos, la muestra ni el método de inferencia. Tampoco se reconstruyó una constancia de aprobación anterior a la ejecución.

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

## 13. Lista de verificación y registro al cierre

- [x] Calibración de tamaño y potencia cerrada (sección 5).
- [x] Diagnósticos del modelo nulo registrados (sección 5.5).
- [x] Justificación de la fecha 2018Q3 completada (sección 3).
- [x] Rol de la descomposición confirmado: exclusivamente interpretativo (sección 4).
- [x] Registrar la versión de referencia disponible y los límites de la identificación de la ejecución.
- [x] Documentar la aprobación operativa sin inventar una firma anterior.
- **Limitación histórica:** no se dispone de firma fechada ni de huella del protocolo al momento de estimar.

Limitación no resuelta, no bloqueante para las conclusiones: la causa de la diferencia de 2025 en la reconciliación no está identificada (sección 2.4).
