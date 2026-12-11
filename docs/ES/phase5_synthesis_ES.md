# Fase 5 — Síntesis de resultados y conclusiones finales

[English](../EN/phase5_synthesis.md) | **Español**

**Proyecto:** Semiconductores II  
**Período de análisis:** 2010–2025  
**Estado:** síntesis final para el cierre analítico del proyecto

> **Alcance:** el proyecto documenta patrones históricos y asociaciones temporales. No identifica efectos causales de políticas comerciales o industriales individuales.

## 1. Pregunta y estrategia de investigación

El proyecto examina la evolución del mercado mundial de semiconductores entre 2010 y 2025, con especial atención a la distribución regional de las ventas y a la posición relativa de China dentro de Asia Pacific durante la rivalidad comercial y tecnológica entre Estados Unidos y China.

La estrategia empírica combina la construcción y validación de datos; el análisis descriptivo y de series temporales; el estudio de posibles quiebres estructurales; la elaboración de una cronología institucional de políticas; y la estimación de modelos de intervención y pruebas de integración y cointegración.

La pregunta central es en qué medida la rivalidad comercial y tecnológica coincide, en el tiempo, con cambios en el crecimiento y en la distribución geográfica de las ventas de semiconductores. La unidad de análisis son las ventas regionales, clasificadas según el **destino del envío** (cliente, distribuidor o consignatario), no según la dirección de facturación, el lugar de producción ni necesariamente el lugar de uso final. La categoría «China» incluye China continental, Hong Kong y Macao; «Asia Pacific Other» comprende el resto de Asia Pacific según la clasificación utilizada.

## 2. Evolución del mercado mundial, 2010–2025

Las ventas mundiales nominales aumentaron de aproximadamente USD 298,3 mil millones en 2010 a USD 795,6 mil millones en 2025. La trayectoria no fue lineal: hubo una fuerte expansión en 2017–2018, una contracción en 2019, una recuperación hasta 2022, otra contracción en 2023 y una expansión pronunciada en 2024–2025.

Entre 2018 y 2025, las ventas mundiales aumentaron 69,7% en dólares corrientes. Esta variación combina cambios de volumen, precios y composición de productos; no equivale a crecimiento real ajustado por precios.

La participación de Asia Pacific en las ventas mundiales alcanzó un máximo de aproximadamente **62,5% en 2019**. La caída posterior no comenzó en 2016: se concentró entre 2021 y 2024, cuando la participación pasó de **61,7% a 53,5%**. En ese mismo período, **Americas** aumentó su participación de 21,9% a 30,9%, una ganancia de aproximadamente 9,1 puntos porcentuales.

Estos movimientos describen los destinos a los que se enviaron los semiconductores. No demuestran una redistribución equivalente de la capacidad productiva ni permiten atribuir los cambios a políticas industriales como la CHIPS and Science Act. Una serie regional clasificada por destino del envío no permite evaluar directamente políticas cuyo objetivo es modificar el lugar de producción.

## 3. Posición relativa de China dentro de Asia Pacific

La comparación entre China y Asia Pacific Other muestra tres momentos descriptivos. No deben confundirse con quiebres estructurales formalmente demostrados.

### 3.1 Expansión relativa, 2015–2018

La participación de China dentro de China + Asia Pacific Other aumentó de 49,0% en 2015 a 56,0% en 2018. En ese período, las tasas anuales compuestas de crecimiento fueron aproximadamente 17,1% para China y 6,7% para Asia Pacific Other.

### 3.2 Estabilización de la participación, 2018–2021

La participación de China se mantuvo prácticamente estable: pasó de 56,0% en 2018 a 56,1% en 2021. Las tasas anuales compuestas de crecimiento fueron aproximadamente 6,7% para China y 6,6% para Asia Pacific Other.

La estabilidad de la participación no implica que el crecimiento relativo estimado por el modelo de intervención se haya mantenido sin cambios. En la especificación M0, la tasa anual implícita de crecimiento del cociente China/AP Other pasa de aproximadamente **+10,3% antes de 2018Q3 a −1,4% a partir de 2018Q3**. Por tanto, el cambio estimado en el crecimiento relativo se sitúa en 2018–2019; no corresponde describirlo como un cambio que recién se hizo visible después de 2021.

### 3.3 Debilitamiento moderado de la participación, 2021–2024

El máximo anual de la participación de China dentro de China + Asia Pacific Other fue 56,1% en 2021. En 2024 se situó en 54,9%, una reducción de aproximadamente 1,3 puntos porcentuales. Para todo el intervalo 2018–2024, las tasas anuales compuestas fueron aproximadamente 2,6% para China y 3,4% para Asia Pacific Other; la diferencia se concentra principalmente en 2022–2024 y depende del año final elegido.

### 3.4 La observación de 2025

En 2025, las ventas destinadas a China aumentaron aproximadamente 17,7%, mientras que Asia Pacific Other creció 44,3%. La caída de la participación de China a 49,8% refleja el crecimiento más rápido de Asia Pacific Other, no una contracción absoluta de las ventas a China.

Este dato corresponde a una primera publicación (`first_release`), cuyo plazo de revisión difiere del de la versión de los datos revisada a 12 meses (`plus_12_months`) utilizada para 2015–2024. Por esa razón, 2025 no forma parte de la muestra trimestral principal. Tampoco se atribuye el crecimiento de Asia Pacific Other a memoria, inteligencia artificial u otro mecanismo específico: para hacerlo se necesitarían datos por producto que esta investigación no utiliza.

## 4. Rivalidad comercial y tecnológica: análisis de intervención

La Fase 3C evaluó si el crecimiento trimestral del cociente entre las ventas destinadas a China y a Asia Pacific Other cambió alrededor de 2018Q3, trimestre en que entró en vigor la primera ronda de aranceles de la Sección 301.

La especificación principal M0 estimó un coeficiente de aproximadamente **−0,0280 unidades logarítmicas por trimestre**. Esto equivale a que el factor de crecimiento anual del cociente China/AP Other sea **10,6% menor** que el del régimen previo. El intervalo de confianza nominal del 95% fue aproximadamente −20,7% a +0,8%, con un p-valor HAC(1) de 0,0667.

Por tanto, M0 **no permite rechazar la hipótesis nula al 5%**. El signo y la magnitud aproximada de la estimación se mantienen en varios análisis de sensibilidad, pero la significación estadística depende del método de inferencia y de algunas decisiones sobre la muestra. La calibración mostró potencia limitada para detectar cambios moderados.

La descomposición del crecimiento sugiere que el cambio relativo estimado se explica principalmente por el menor crecimiento de las ventas destinadas a China, y no por una aceleración de Asia Pacific Other. Sin embargo, los intervalos de los componentes son amplios y no permiten una atribución concluyente.

El diseño es retrospectivo: la fecha institucional, los modelos y las ventanas se definieron con conocimiento de eventos posteriores y de resultados de fases previas. El coeficiente resume una diferencia entre períodos históricos que incluyen, además de la escalada arancelaria, controles tecnológicos, pandemia, escasez de chips, ciclos de memoria, cambios de demanda y variaciones de composición de productos. No identifica el efecto causal de una política particular.

## 5. Integración y cointegración

La Fase 4 examinó si las ventas de China y Asia Pacific Other mantienen una relación estable de largo plazo. La muestra principal abarca 40 trimestres, desde 2015Q1 hasta 2024Q4, y utiliza la versión de los datos de SIA revisada a 12 meses.

### 5.1 Orden de integración

En conjunto, las pruebas ADF con variables indicadoras estacionales y bootstrap, PP y KPSS son compatibles con un comportamiento I(1) de ambas series de ventas. En niveles no se obtiene evidencia sólida de estacionariedad, mientras que en primeras diferencias la evidencia de estacionariedad es más clara. Los resultados de las distintas pruebas no son totalmente uniformes. Por ejemplo, el contraste KPSS aplicado a AP Other en niveles no permite rechazar su hipótesis nula. Por eso, la conclusión debe formularse como **compatibilidad con I(1)** y no como una clasificación definitiva.

En la prueba ADF con variables indicadoras estacionales y valores p calculados mediante bootstrap, los resultados en niveles fueron 0,180 para China y 0,111 para AP Other; y, para las primeras diferencias, 0,013 y 0,009, respectivamente. Los resultados complementarios PP/KPSS se reportan en `output/tables/phase4/integration22/02_pp_kpss_seasonally_adjusted.csv`.

### 5.2 Vector fijo (1, −1)

Se examinó la estacionariedad del logaritmo del cociente China/AP Other, que corresponde al vector fijo (1, −1), es decir, a una relación de largo plazo con elasticidad unitaria. La especificación ADF principal, que incluye variables indicadoras estacionales, obtuvo un p-valor de 0,093 mediante bootstrap. No permite rechazar la hipótesis nula al 5%, aunque el resultado queda cerca del umbral del 10%. Las especificaciones de sensibilidad que incorporan una tendencia lineal y un cambio fijo en la deriva desde 2018Q3 obtuvieron p-valores de 0,316 y 0,346, respectivamente. Las pruebas complementarias PP y KPSS tampoco aportan evidencia conjunta sólida de que el logaritmo del cociente sea estacionario.

En consecuencia, los resultados no sostienen una relación de equilibrio de largo plazo con elasticidad unitaria.

### 5.3 Vector estimado: Engle–Granger

En la prueba final de Engle–Granger se fijó de antemano la normalización: China como variable dependiente y Asia Pacific Other como variable explicativa. El coeficiente estimado fue 1,3239, pero es descriptivo: sin evidencia de cointegración, no debe interpretarse como una elasticidad de largo plazo.

El estadístico ADF de los residuos fue −2,0948, frente a un valor crítico bootstrap de −3,5215 al 5%. El p-valor obtenido mediante bootstrap fue **0,4265**, con un error estándar Monte Carlo de aproximadamente 0,0111. No se rechaza la hipótesis nula de ausencia de cointegración.

El procedimiento VAR-sieve seleccionado mediante el criterio BIC fue VAR(0). Las innovaciones de China muestran indicios de autocorrelación (ACF(1) = 0,411; p-valor de Ljung–Box = 0,021). En cambio, para Asia Pacific Other el diagnóstico no permite rechazar, al 5%, la hipótesis nula de ausencia de autocorrelación (ACF(1) = 0,299; p-valor = 0,270). El p-valor obtenido mediante bootstrap debe interpretarse teniendo en cuenta tanto esta especificación como la advertencia que surge del diagnóstico. No se volvió a estimar un VAR(1): se decidió dejar constancia de esta limitación, sin abrir una nueva ronda de especificaciones.

La primera ejecución del script 22 se interrumpió durante la exportación de los resultados de PP y KPSS por un error de alineación: el código intentó combinar objetos con 39, 1 y 40 filas. El código se corrigió y las ejecuciones posteriores completaron el bloque sin modificar la especificación econométrica. No se conservó un archivo independiente `session_info_script22.txt`, por lo que ese registro no se reconstruye a posteriori.

Como no se encontró evidencia suficiente de cointegración, no se estimó un modelo de corrección del error (ECM) ni un modelo vectorial de corrección del error (VECM). No rechazar la hipótesis nula no demuestra que las series carezcan de una relación de largo plazo. Con solo 40 trimestres, las pruebas tienen una capacidad limitada para detectar esa relación.

## 6. Conclusiones integradas

1. El mercado mundial de semiconductores creció sustancialmente en términos nominales entre 2010 y 2025, con ciclos pronunciados y cambios en la distribución regional de los destinos de envío.
2. La participación de Asia Pacific alcanzó su máximo en 2019 y su descenso se concentró entre 2021 y 2024. En paralelo, Americas aumentó su participación. Estas estadísticas no miden directamente la localización de la producción.
3. China fortaleció su posición relativa entre 2015 y 2018. El modelo M0 estima un cambio en el crecimiento relativo a partir de 2018Q3, pero no permite rechazar la hipótesis nula al 5% ni atribuir causalmente ese cambio a una política. La participación de China se mantuvo cerca del 56% hasta 2021 y luego bajó moderadamente hasta 2024.
4. Las pruebas de Fase 4 no encuentran evidencia suficiente de cointegración, ni con elasticidad unitaria ni con un vector estimado. Este resultado tampoco demuestra que los mercados sean económicamente independientes.
5. La contribución del proyecto consiste en reconstruir y validar series regionales, evaluar las relaciones con herramientas econométricas y presentar una interpretación transparente que distingue entre resultados descriptivos, asociaciones históricas y afirmaciones causales.

## 7. Limitaciones

- Las ventas son nominales y reflejan destinos de envío, no producción ni consumo final.
- China incluye Hong Kong y Macao; los datos agregados no permiten separar cambios de producción, distribución o intermediación.
- Asia Pacific Other no constituye un grupo de control no expuesto y también puede verse afectado por las mismas perturbaciones y por la reorganización de las cadenas de suministro.
- La intervención se evalúa con un diseño retrospectivo y una muestra trimestral pequeña; los resultados son sensibles al método de inferencia.
- La muestra de integración contiene 40 observaciones y la prueba de cointegración presenta una advertencia de autocorrelación en las innovaciones de China.
- La observación de 2025 es una primera publicación y no es directamente comparable con la versión homogénea de los datos utilizada para 2015–2024. Además, la reconciliación China + AP Other frente a WSTS Asia Pacific mantiene diferencias de 0,44 en 2023 y −2,02 en 2025, cuya causa no está resuelta.
- El diseño no permite identificar los efectos causales de aranceles, controles de exportación, subsidios ni otras políticas individuales.

## 8. Estado final del proyecto

Las fases analíticas 1–4 están completas y sus scripts y resultados se encuentran versionados. Esta Fase 5 reúne los principales hallazgos y deja documentadas las conclusiones y limitaciones. No quedan pruebas econométricas adicionales dentro del alcance acordado. El trabajo restante es editorial: consolidar la documentación bilingüe, adaptar las figuras y tablas a ambos idiomas y completar la presentación en el portfolio.

## Referencias de datos y documentación

- WSTS, *Product Classification 2021* (definición de regiones y destino de envío): https://www.semiconductors.org/wp-content/uploads/2021/02/Product_Classification_2021.pdf
- SIA, *Semiconductor Market Data*: https://www.semiconductors.org/data-resources/market-data/
- USTR, aviso de acción del 20 de junio de 2018, 83 FR 28710: https://www.govinfo.gov/content/pkg/FR-2018-06-20/html/2018-13248.htm
- Protocolo y resultados de la Fase 3C: `docs/ES/phase3c_protocol_ES.md` y `docs/ES/phase3c_results_ES.md`.
- Tablas de integración y cointegración: `output/tables/phase4/integration22/` y `output/tables/phase4/integration23/`.
