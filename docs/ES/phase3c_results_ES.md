# Fase 3C — Análisis de intervención: resultados

[English](../EN/phase3c_results.md) | **Español**

**Proyecto:** Semiconductores II — Rivalidad comercial y tecnológica entre Estados Unidos y China y mercado mundial de semiconductores  
**Estado:** informe final de resultados — 10 de diciembre de 2026  
**Documentos relacionados:** `docs/ES/phase3c_protocol_ES.md` (decisiones metodológicas y procedencia), `docs/ES/phase3c_economic_framework_ES.md`  
**Código y salidas:** `R/20_policy_intervention_models.R` → `output/tables/phase3/intervention20/`; figuras generadas por `R/21_policy_intervention_visualizations.R`.

> **Todos los resultados de este informe describen asociaciones entre períodos históricos. No son efectos causales de políticas comerciales o industriales.**

---

## Resumen

- El mercado mundial de semiconductores siguió expandiéndose después de la entrada en vigor de los primeros aranceles estadounidenses de la Sección 301: las ventas nominales pasaron de USD 468,8 mil millones en 2018 a USD 795,6 mil millones en 2025 (+69,7%), con ciclos pronunciados.
- La participación anual de China dentro de China + AP Other se mantuvo relativamente estable hasta 2021 y luego se debilitó moderadamente hasta 2024. Esta evolución de la participación es distinta del cambio en el crecimiento relativo que M0 estima a partir de 2018Q3.
- El modelo principal (M0) estima que, desde 2018Q3, el crecimiento trimestral del cociente China/AP Other se redujo en 0,0280 unidades logarítmicas. Esto equivale a que su **factor de crecimiento anual sea 10,6% menor** que en el régimen previo (intervalo de confianza nominal del 95%: −20,7% a +0,8%; p-valor con errores HAC(1) = 0,067). **No se rechaza la hipótesis nula de ausencia de cambio al 5%; la evidencia es inconclusa.**
- Las estimaciones puntuales indican que la desaceleración relativa proviene principalmente del menor crecimiento de las ventas destinadas a China, no de una aceleración de AP Other. Las estimaciones de los componentes son imprecisas.
- El signo y la magnitud aproximada se mantienen en los principales análisis de sensibilidad de 2018, aunque la significación estadística no es estable.

---

## 1. Objetivo de investigación

**Pregunta.** ¿Cambió el crecimiento de las ventas de semiconductores destinadas a China, en relación con las destinadas al resto de Asia Pacific, después del inicio del conflicto comercial entre Estados Unidos y China?

**Fecha del evento.** 2018Q3, trimestre en que entró en vigor la primera ronda de aranceles de la Sección 301 sobre importaciones chinas (6 de julio de 2018). La fecha se fija a partir de un acontecimiento institucional y no se estima a partir de las series. El diseño es retrospectivo: la fecha, los modelos y la ventana de M1 se definieron con conocimiento de acontecimientos posteriores y de los resultados de fases anteriores (véase la sección 8 del protocolo).

**Hipótesis principal.** La hipótesis nula establece que la tasa de crecimiento trimestral del cociente entre las ventas destinadas a China y las destinadas a AP Other no cambió a partir de 2018Q3. La hipótesis alternativa plantea que sí hubo un cambio; la expectativa económica inicial era que se produjera una desaceleración.

**Contexto más amplio.** El proyecto también examina, en términos descriptivos, si la rivalidad comercial y tecnológica coincide en el tiempo con cambios en el mercado mundial. Este informe no prueba que las políticas hayan causado esos cambios.

## 2. Datos y metodología

### 2.1 Datos

- **Series analizadas:** ventas trimestrales de China y Asia Pacific Other de la serie armonizada de SIA (`SIA_vintage12m`), en miles de millones de USD corrientes. «China» sigue el marco económico del proyecto e incluye China continental, Hong Kong y Macao; «AP Other» corresponde al resto de la región Asia Pacific de WSTS.
- **Definición regional:** WSTS asigna las ventas al lugar al que el fabricante envía el producto (cliente final, distribuidor o consignatario). La clasificación no se basa en la dirección de facturación ni en el lugar de producción, y tampoco identifica necesariamente el lugar de uso final.
- **Versión de los datos:** para 2015–2024 se utiliza la versión revisada a 12 meses (`plus_12_months`). El dato de 2025 corresponde a una primera publicación, con un horizonte de revisión diferente, y queda fuera de la muestra principal.
- **Series de contexto:** ventas anuales mundiales y regionales de WSTS, 2010–2025.
- **Reconciliación:** China + AP Other coincide con la región Asia Pacific de WSTS dentro de ±0,05 en 2015–2022 y 2024. Persisten diferencias en 2023 (+0,44) y 2025 (−2,02); su causa no está resuelta.

### 2.2 Especificación

- `y = log(China / AP Other)`, equivalente al logit de la participación de China dentro de China + AP Other; `dy` es su primera diferencia trimestral.
- Muestra principal: 39 cambios trimestrales (2015Q2–2024Q4), 13 anteriores y 26 desde 2018Q3.
- **M0 (principal):** `dy ~ season + D`, con `D = 1` a partir de 2018Q3. El coeficiente representa un cambio sostenido en el crecimiento trimestral. La variación proporcional del factor de crecimiento anual se calcula como `100·expm1(4β)`.
- **M1 (secundario):** `dy ~ season + transition`, con un peso de 0,25 en cada trimestre entre 2018Q3 y 2019Q2. El coeficiente representa un desplazamiento permanente del nivel del logaritmo del cociente, distribuido a lo largo de cuatro trimestres. El efecto se calcula como `100·expm1(b)`. Esta ventana es una representación estilizada de la escalada arancelaria de 2018–2019.
- **Descomposición del crecimiento (solo interpretativa):** se aplica la especificación de M0 por separado a las primeras diferencias logarítmicas de las ventas destinadas a China y a AP Other. Como `dy = Δlog China − Δlog AP Other` y los regresores son idénticos, los coeficientes se restan exactamente para reproducir los de M0. Estas regresiones no se utilizan para realizar pruebas confirmatorias.
- **Estimación e inferencia:** MCO sin términos autorregresivos; errores estándar Newey–West HAC(1) y distribución t como método principal. Análisis de sensibilidad: errores estándar clásicos, HC3 y HAC(4); inicio en 2018Q4; indicador para los trimestres 2020Q1–Q2, asociados a la pandemia de COVID-19; extensión a 2025 con datos de primera publicación; y análisis exploratorio de un posible cambio a partir de 2022Q4 (sin p-valor).

### 2.3 Calibración de tamaño y potencia (script 20, etapa 1)

- Bajo inferencia clásica y errores gaussianos independientes, el efecto mínimo detectable negativo (80% de potencia) es β = −0,0486 por trimestre (aproximadamente −17,7% anual) con la variabilidad residual de toda la muestra, y β = −0,0418 (−15,4% anual) con la variabilidad previa al evento.
- HAC(1) presenta una tasa de rechazo ligeramente superior a la nominal cuando los errores no están correlacionados (6,1–6,5% de rechazos con un nivel nominal del 5%), se aproxima al nivel nominal con ρ = −0,1 (5,1–5,5%) y sobrerrechaza con claridad con ρ = +0,3 (11,9–12,8%). La prueba clásica se aproxima al nivel nominal con errores no correlacionados (4,8–4,9%), es conservadora con ρ = −0,1 (3,2–3,8%) y también sobrerrechaza con ρ = +0,3 (13,2–14,7%). Por tanto, los p-valores informados son nominales.
- Antes de la estimación, el protocolo de trabajo ya registraba un cambio descriptivo de aproximadamente −0,025 unidades logarítmicas por trimestre, menor que este efecto mínimo detectable. Por eso, la falta de rechazo es compatible con la existencia de cambios económicamente relevantes.

### 2.4 Registro de procedencia

- Las marcas de tiempo de archivos locales comunicadas por Claudio sugieren que la calibración se ejecutó el 9 de diciembre de 2026 a las 23:25 y la estimación el 10 de diciembre a las 02:08 (hora de Montevideo). Son indicios, no registros formales de aprobación.
- La consola del autor confirma que la estimación terminó correctamente. El script inspeccionado exige `SEMICON_S20_APPROVED = "yes"`, la existencia del protocolo y `05_power_and_size.csv`.
- El protocolo no se encontraba en la ruta prevista del repositorio cuando se preparó el commit de consolidación y se incorporó al control de versiones después de la estimación. No se conserva una aprobación fechada en ese momento, una huella digital del documento ni constancia de cuál era la versión exacta disponible durante la ejecución. El registro de cierre no presenta como previa una aprobación que no puede documentarse; véase la sección 9 del protocolo.
- La información registrada en el protocolo de trabajo antes de la estimación —resultados previos de quiebres, tablas descriptivas 01–03, diagnósticos residuales y la selección de M0 como modelo principal antes de las últimas tablas descriptivas— se detalla en la sección 8 del protocolo.

## 3. Evidencia descriptiva

### 3.1 El mercado mundial continuó creciendo

| Año | Ventas mundiales (USD miles de millones) | Crecimiento anual |
|---|---:|---:|
| 2018 | 468,78 | +13,72% |
| 2019 | 412,31 | −12,05% |
| 2020 | 440,39 | +6,81% |
| 2021 | 555,89 | +26,23% |
| 2022 | 574,08 | +3,27% |
| 2023 | 526,89 | −8,22% |
| 2024 | 630,55 | +19,67% |
| 2025 | 795,64 | +26,18% |

Las ventas nominales aumentaron aproximadamente 69,7% entre 2018 y 2025, aunque el recorrido incluyó contracciones pronunciadas en 2019 y 2023. Como la serie está expresada en dólares corrientes, sus variaciones también reflejan cambios de precios y de composición de los productos. (Figura 1).

![Mercado mundial de semiconductores](../../output/figures/ES/phase3/intervention21/fig01_global_market.png)

### 3.2 Redistribución regional

La participación de **Asia Pacific** en las ventas mundiales alcanzó un máximo de aproximadamente 62,5% en 2019. Entre 2021 y 2024, bajó de 61,70% a 53,51% (−8,19 puntos porcentuales), mientras que la participación de **Americas** aumentó de 21,85% a 30,94% (+9,09 puntos porcentuales); Europa pasó de 8,59% a 8,13% (−0,46 puntos) y Japón, de 7,86% a 7,41% (−0,45 puntos). Dado que WSTS clasifica las ventas según el destino del envío, estas cifras indican a qué regiones se enviaron los chips. No muestran dónde se fabricaron ni permiten evaluar los efectos de políticas industriales. (Figura 2).

![Participaciones regionales](../../output/figures/ES/phase3/intervention21/fig02_regional_shares.png)

### 3.3 Posición de China dentro de China + AP Other

| Año | China (USD miles de millones) | AP Other (USD miles de millones) | Participación de China |
|---|---:|---:|---:|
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

\* Primera publicación; el horizonte de revisión difiere del de los demás años.

Los datos permiten distinguir tres etapas descriptivas. No son quiebres estructurales demostrados y esta periodización se formuló después de examinar la serie anual:

1. **2015–2018, expansión relativa.** La participación de China aumentó 7,00 pp. El crecimiento acumulado fue +60,7% para China y +21,4% para AP Other (tasas anuales compuestas de aproximadamente 17,1% y 6,7%).
2. **2018–2021, estabilización.** La participación pasó de 56,02% a 56,12%. Las tasas anuales compuestas fueron aproximadamente 6,7% para China y 6,6% para AP Other.
3. **Desde 2022, debilitamiento relativo.** El máximo anual de la participación de China se registró en 2021; luego bajó a 54,54% en 2022 y se situó en 54,85% en 2024 (−1,26 pp respecto de 2021).

En el conjunto del período 2018–2024, las ventas destinadas a China aumentaron 16,8% (aproximadamente 2,6% anual), mientras que las destinadas a AP Other crecieron 22,5% (aproximadamente 3,4% anual). La diferencia de crecimiento se concentra principalmente en 2022–2024, por lo que la lectura depende del año que se tome como cierre.

El cambio en el crecimiento relativo estimado por M0, en cambio, comienza alrededor de 2018Q3: la tasa anual implícita de crecimiento del cociente pasa de aproximadamente +10,3% antes del evento a −1,4% después. Por eso, no debe describirse como un cambio que solo se hizo visible después de 2021.

**2025.** Las ventas destinadas a ambas regiones aumentaron: 17,7% en China y 44,3% en AP Other. Como AP Other creció más rápido, la participación de China bajó 5,08 pp, hasta 49,78%. Esto no se debió a una caída absoluta de las ventas destinadas a China. El dato de 2025 corresponde a una primera publicación. **No se atribuye** el crecimiento de AP Other a la memoria, la inteligencia artificial ni a otro factor específico: para evaluar esas explicaciones se necesitarían datos por categoría de producto, que esta fase no utiliza. (Figura 3).

![Posición relativa de China](../../output/figures/ES/phase3/intervention21/fig03_china_relative_position.png)

## 4. Modelo principal de intervención (M0)

| | Estimación | Error estándar (HAC(1)) | t (34 gl) | p-valor | IC del 95% |
|---|---:|---:|---:|---:|---:|
| β (cambio en el crecimiento trimestral) | −0,02803 | 0,01479 | −1,895 | 0,0667 | [−0,0581; +0,0020] |
| Variación del factor de crecimiento anual del cociente | −10,61% | | | | [−20,73%; +0,82%] |

**Interpretación.**

- En comparación con el régimen previo al evento, el factor de crecimiento anual del cociente China/AP Other se estima 10,6% menor (4β = −0,112 en logaritmos; factor aproximado de 0,894). El intervalo de confianza del 95% comprende valores negativos y también valores positivos pequeños; por tanto, incluye la posibilidad de que no haya habido cambio.
- Si se expresa el resultado como tasas de crecimiento y se asigna el mismo peso a cada trimestre, el modelo implica que el cociente crecía aproximadamente **10,3% anual antes de 2018Q3 y disminuía alrededor de 1,4% anual a partir de ese trimestre**. Esta lectura es coherente con las tasas descriptivas de la sección 3.
- El p-valor debe considerarse nominal: HAC(1) presenta una tasa de rechazo algo superior a la nominal cuando los errores no están correlacionados (sección 2.3). La hipótesis nula **no se rechaza al 5%**.
- La falta de rechazo no demuestra que el cambio sea nulo. De acuerdo con el protocolo, la conclusión debe considerar tanto la estimación puntual como su intervalo de confianza. La magnitud estimada es similar a la diferencia descriptiva registrada antes de la estimación (aproximadamente −0,025 por trimestre) y menor que el efecto mínimo detectable.

## 5. Modelo secundario de intervención (M1)

| Inferencia | Desplazamiento de nivel b | Error estándar | p-valor | Desplazamiento total (IC del 95%) |
|---|---:|---:|---:|---:|
| HAC(1) | −0,0372 | 0,1045 | 0,724 | −3,65% [−22,09%; +19,14%] |
| Clásica | −0,0372 | 0,1057 | 0,727 | [−22,27%; +19,43%] |
| HC3 | −0,0372 | 0,1759 | 0,834 | [−32,62%; +37,75%] |
| HAC(4) | −0,0372 | 0,0693 | 0,595 | [−16,31%; +10,91%] |

M1 no aporta evidencia concluyente de un desplazamiento del nivel concentrado entre 2018Q3 y 2019Q2. Sus intervalos de confianza son amplios y admiten desplazamientos importantes en ambas direcciones. La muestra tampoco permite distinguir de manera concluyente entre el cambio sostenido del crecimiento que plantea M0 y el desplazamiento concentrado que plantea M1. No se realizó una comparación formal entre ambos modelos.

## 6. Descomposición del crecimiento

| Serie | β | Error estándar (HAC(1)) | IC del 95% | Cambio anualizado |
|---|---:|---:|---:|---:|
| Cociente (= M0) | −0,02803 | 0,01479 | [−0,0581; +0,0020] | −10,61% [−20,73%; +0,82%] |
| China | −0,03431 | 0,02156 | [−0,0781; +0,0095] | −12,83% [−26,84%; +3,87%] |
| AP Other | −0,00629 | 0,01868 | [−0,0443; +0,0317] | −2,48% [−16,22%; +13,51%] |

Al restar los coeficientes de los dos componentes se obtienen exactamente los coeficientes de M0, término por término: intercepto, tres efectos estacionales y coeficiente correspondiente al período iniciado en 2018Q3.

Tasas de crecimiento implícitas en el modelo, con ponderaciones estacionales iguales y calculadas a partir de los coeficientes almacenados:

| Serie | Antes de 2018Q3 | Desde 2018Q3 |
|---|---:|---:|
| Cociente China / AP Other | ≈ +10,3% anual | ≈ −1,4% anual |
| China | ≈ +17,0% anual | ≈ +2,0% anual |
| AP Other | ≈ +6,1% anual | ≈ +3,5% anual |

**Lectura.** Según las estimaciones puntuales, la mayor parte de la desaceleración relativa corresponde a China. Las ventas destinadas a AP Other tampoco se aceleraron; su crecimiento se habría moderado levemente. Sin embargo, los intervalos de confianza de ambos componentes incluyen el cero, por lo que esta descomposición orienta la interpretación, pero no permite una conclusión firme. Las dos series pueden reflejar tanto el ciclo mundial como factores propios de cada región; el cociente solo elimina los movimientos proporcionales que comparten. (Figura 4).

![Descomposición del crecimiento](../../output/figures/ES/phase3/intervention21/fig04_growth_decomposition.png)

## 7. Robustez y diagnósticos

### 7.1 Sensibilidades de M0

| Variante | β | p-valor | Cambio anualizado (IC del 95%) |
|---|---:|---:|---:|
| HAC(1), principal | −0,0280 | 0,067 | −10,6% [−20,7%; +0,8%] |
| Clásica | −0,0280 | 0,097 | −10,6% [−21,8%; +2,2%] |
| HC3 | −0,0280 | 0,110 | −10,6% [−22,2%; +2,7%] |
| HAC(4) | −0,0280 | 0,013 | −10,6% [−18,1%; −2,5%] |
| Inicio en 2018Q4 (`M0_2018Q4`) | −0,0304 | 0,045 | −11,5% [−21,4%; −0,3%] |
| Indicador COVID (`M0_COVID_block`; 33 gl) | −0,0292 | 0,062 | −11,0% [−21,3%; +0,6%] |
| Extensión a 2025 (`M0_extension_2025_mixed_boundary`; n = 43) | −0,0369 | 0,023 | −13,7% [−23,9%; −2,2%] |
| Quiebre exploratorio desde 2022Q4 (intervalo descriptivo nominal; sin prueba) | −0,0070 | NA | −2,7% [−14,9%; +11,2%] |

- El signo y la magnitud aproximada de la estimación se mantienen en los principales análisis de sensibilidad de 2018 (β entre −0,028 y −0,037). Sin embargo, la significación estadística depende del método utilizado para calcular los errores estándar y de pequeñas variaciones en la muestra: los p-valores van de 0,013 a 0,110.
- En esta especificación, HAC(4) produce un error estándar menor. Como no se calibró el comportamiento de esta prueba en muestras pequeñas, se conserva únicamente como análisis de sensibilidad y no como método principal de inferencia.
- La extensión a 2025 incorpora un horizonte de revisión distinto y un año en que AP Other creció 44% (sección 3.3).
- La especificación principal no se modificó a partir de los resultados de las variantes: se mantiene M0 desde 2018Q3 con errores estándar HAC(1).
- (Figura 5).

![Estimaciones de intervención](../../output/figures/ES/phase3/intervention21/fig05_intervention_estimates.png)

### 7.2 Sensibilidad a la fecha del quiebre (exploratoria)

| Rango | Trimestre | β | \|t\| |
|---:|---|---:|---:|
| 1 | 2018Q4 | −0,0304 | 2,08 |
| 2 | **2018Q3 (evento)** | −0,0280 | 1,89 |
| 3 | 2020Q3 | −0,0229 | 1,58 |
| 4 | 2020Q1 | −0,0224 | 1,52 |
| 5 | 2017Q2 | −0,0241 | 1,49 |

- El análisis abarca 24 fechas (2017Q2–2023Q1). La fecha del evento ocupa el segundo lugar; el valor máximo corresponde al trimestre siguiente, que también contiene el residuo más negativo del modelo nulo estacional.
- 23 de los 24 coeficientes son negativos. El último candidato, 2023Q1, tiene un coeficiente positivo cercano a cero. El perfil no sigue una tendencia monotónica y no permite identificar una fecha de quiebre con precisión estadística.
- Para las fechas distintas de 2018Q3, las ventanas de comparación incluyen el evento real. Por eso, el ejercicio es una búsqueda exploratoria de posibles fechas de quiebre y no una prueba placebo limpia. Como no se calibró la distribución del valor máximo de |t| entre estos cortes superpuestos, no corresponde aplicar al máximo seleccionado los valores críticos de cada fecha por separado.
- El p-valor nominal de 0,045 para `M0_2018Q4` corresponde al mayor valor absoluto de t del perfil. No debe interpretarse como un resultado ajustado por la búsqueda de la fecha de quiebre. (Figura 6).

![Sensibilidad de fechas con signo](../../output/figures/ES/phase3/intervention21/fig06_date_sensitivity.png)

### 7.3 Diagnósticos residuales

- **Modelo nulo estacional (sin D):** R² = 0,348; desviación estándar residual = 0,04942; autocorrelaciones en rezagos 1–12 entre −0,154 y +0,172, todas dentro de las bandas del 95%; p de Ljung–Box = 0,772 (4 rezagos) y 0,886 (8 rezagos).
- **M0:** R² = 0,400; desviación estándar residual = 0,0481; autocorrelación de primer rezago = −0,207 (dentro de la banda); p-valor de Ljung–Box = 0,662 (8 rezagos); apalancamiento máximo = 0,163. Este último indicador, por sí solo, no permite descartar observaciones influyentes.
- No se encontró evidencia clara de dependencia residual. Sin embargo, con 39 observaciones, los diagnósticos no permiten descartar con certeza autocorrelaciones grandes ni identificar el verdadero proceso generador de los errores. El residuo más negativo del modelo nulo se registró en 2018Q4; se consigna únicamente como observación descriptiva.

## 8. Escenarios ilustrativos

Participación trimestral de China dentro de China + AP Other en 2024Q4:

| Escenario | Participación final | Diferencia respecto de la observada |
|---|---:|---:|
| Extrapolación estacional previa al evento (modelo estimado solo con los 13 cambios previos) | 73,68% | +19,13 pp |
| Crecimiento relativo nulo después de 2018Q2 | 56,84% | +2,28 pp |
| Referencia de M0 (D = 0) | 71,33% | +16,77 pp |
| Observada | 54,55% | 0,00 pp |

**Trayectoria de referencia implícita en M0.** Al anclar ambas trayectorias en la participación observada de 2018Q2, la diferencia acumulada del logaritmo del cociente durante 26 trimestres es −0,7287078. La referencia de M0 (D = 0) termina en 71,32881%, frente a 54,55483% para la trayectoria ajustada; la diferencia entre la trayectoria ajustada y la referencia es **−16,77398 puntos porcentuales**. La participación final de la trayectoria ajustada coincide con la observada por una propiedad de MCO: como D es una variable explicativa, los residuos suman cero en el período posterior al evento. Esta coincidencia no demuestra capacidad predictiva. La extrapolación basada solo en el período previo y la trayectoria de referencia de M0 son construcciones distintas, pero ninguna constituye una verificación independiente de la otra.

**Estos escenarios no son contrafactuales causales identificados ni pérdidas atribuibles a una política.** El primer escenario prolonga durante 26 trimestres el crecimiento estimado a partir de solo 13 cambios previos. Su plausibilidad económica es incierta. La transformación logística mantiene las participaciones dentro del intervalo de 0% a 100%. El segundo escenario muestra la diferencia respecto de una trayectoria en la que el cociente permanece constante desde 2018Q2. Todas las trayectorias son ilustraciones basadas en estimaciones puntuales, sin bandas de incertidumbre. (Figuras 7a–7b).

![Trayectorias trimestrales ilustrativas](../../output/figures/ES/phase3/intervention21/fig07a_scenario_paths.png)

![Participaciones finales de los escenarios](../../output/figures/ES/phase3/intervention21/fig07b_scenario_final_shares.png)

## 9. Interpretación económica

1. **La desaceleración del crecimiento relativo de China se asocia con el período posterior a 2018Q3.** El cociente entre las ventas destinadas a China y las destinadas al resto de Asia Pacific pasó de un crecimiento rápido a una dinámica aproximadamente plana. El cambio proporcional estimado en el factor de crecimiento anual (alrededor de −10,6%) es económicamente relevante, pero no es estadísticamente concluyente.
2. **La mayor parte de la desaceleración puntual proviene de China.** Las estimaciones puntuales muestran una desaceleración más marcada de las ventas destinadas a China y un cambio menor en AP Other. Como AP Other también refleja el ciclo global y posibles desvíos de ensamblaje, la descomposición es sugestiva y no causal.
3. **El mercado mundial no se contrajo en el conjunto del período.** Las ventas nominales mundiales aumentaron alrededor de 70% entre 2018 y 2025. Esa expansión coexistió con cambios en la composición geográfica de los destinos de envío.
4. **El aumento de la participación de Americas es un resultado descriptivo independiente.** Las regiones de WSTS corresponden a destinos de envío. Este informe no atribuye sus cambios a una causa concreta; pueden intervenir ciclos de demanda y composición de productos. Con estas series no puede determinarse si las políticas industriales contribuyeron.
5. **Los resultados no permiten descartar otras explicaciones.** Entre ellas se encuentran los ciclos mundiales de memoria y demanda, el período COVID, el acopio de 2020 vinculado a las restricciones sobre Huawei, el desvío comercial dentro de Asia Pacific, los efectos de precios en las series nominales y las revisiones de datos de primera publicación.

## 10. Limitaciones y conclusiones

**Limitaciones**

- Muestra pequeña: 13 variaciones trimestrales previas y 26 posteriores al evento. La potencia es limitada; bajo el contraste clásico y suponiendo errores independientes e idénticamente distribuidos (i.i.d.), el efecto mínimo detectable equivale a una reducción aproximada de entre 15% y 18% en el factor de crecimiento anual.
- Diseño retrospectivo y posibles efectos de anticipación dentro del período previo.
- La fecha no está identificada con precisión (sección 7.2) y la significación depende del método de inferencia.
- AP Other no es un grupo de comparación limpio: puede verse afectado por la misma escalada comercial y por el ciclo global.
- Series nominales; regiones definidas por destino del envío, no por producción ni consumo final.
- Una observación (2018Q4) corresponde al residuo más negativo del modelo nulo; se consigna únicamente como tal.
- Todos los resultados son asociaciones históricas y no deben interpretarse como causales.

**Conclusiones**

La rivalidad comercial y tecnológica entre Estados Unidos y China coincide en el tiempo con una desaceleración del crecimiento relativo de las ventas de semiconductores destinadas a China, mientras el mercado mundial continuó expandiéndose en términos nominales. Según las estimaciones puntuales, el factor de crecimiento anual del cociente China/AP Other se redujo aproximadamente 10,6%, principalmente por el menor crecimiento de las ventas destinadas a China. Sin embargo, la evidencia estadística del modelo principal no es concluyente (p-valor = 0,067; intervalo nominal del 95%: −20,7% a +0,8%). La significación cambia según el método de inferencia y el diseño no permite atribuir causalmente el resultado a una política determinada.

---

## Reproducibilidad

- Script: `R/20_policy_intervention_models.R`, etapas `calibration` y `estimation` (semilla 20261128 para las simulaciones).
- Salidas: `output/tables/phase3/intervention20/`: `01_world_regional_context.csv`, `02_china_annual_context.csv`, `03_quarterly_china_series.csv`, `04_analytical_mde.csv`, `05_power_and_size.csv`, `06_growth_decomposition.csv`, `07_intervention_results.csv`, `08_date_sensitivity_profile.csv`, `09_residual_diagnostics.csv`, `10_illustrative_share_paths.csv`, `11_economic_scenarios.csv`, `12_m0_share_translation.csv` y `13_model_coefficients.csv`.
- Figuras: `R/21_policy_intervention_visualizations.R` → `output/figures/ES/phase3/intervention21/`. El script lee las tablas del script 20 y no estima modelos.

## Fuentes

- WSTS, *Product Classification 2021* (definición de regiones): https://www.semiconductors.org/wp-content/uploads/2021/02/Product_Classification_2021.pdf
- SIA, *Semiconductor Market Data*: https://www.semiconductors.org/data-resources/market-data/
- USTR, aviso de acción del 20 de junio de 2018, 83 FR 28710, Lista 1 de la Sección 301, efectiva desde el 6 de julio de 2018: https://www.govinfo.gov/content/pkg/FR-2018-06-20/html/2018-13248.htm
- USTR, acciones de la Sección 301 del 23 de agosto de 2018 (83 FR 40823), 21 de septiembre de 2018 (83 FR 47974) y modificación del 9 de mayo de 2019 (84 FR 20459), resumidas por el *Federal Register* el 6 de mayo de 2026: https://www.federalregister.gov/documents/2026/05/06/2026-08806/initiation-of-second-four-year-review-process-chinas-acts-policies-and-practices-related-to
