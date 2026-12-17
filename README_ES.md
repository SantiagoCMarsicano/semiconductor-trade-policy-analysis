[English](README.md) | **Español**

# Semiconductores II

**Guerra comercial, política tecnológica y mercado mundial de semiconductores (2010–2025)**

Proyecto de investigación econométrica aplicada sobre la evolución del mercado mundial de semiconductores, la distribución geográfica de las ventas y la posición relativa de China en el contexto de la rivalidad comercial y tecnológica entre Estados Unidos y China.

El trabajo reúne la construcción y validación de datos, el análisis de series temporales, la revisión de fuentes institucionales y la aplicación de métodos econométricos en R.

[Informe final en español (PDF)](reports/ES/Semiconductores_II_Informe_Final.pdf) · [Full report in English (PDF)](reports/EN/Semiconductors_II_Final_Report.pdf)

## Pregunta de investigación

¿En qué medida la rivalidad comercial y tecnológica entre Estados Unidos y China coincide con cambios en el crecimiento y en la distribución geográfica de las ventas mundiales de semiconductores?

El diseño identifica patrones descriptivos y asociaciones históricas. No estima los efectos causales de políticas individuales.

## Hallazgos principales

| Dimensión | Resultado |
|---|---|
| Mercado mundial | Las ventas nominales aumentaron de USD 468,8 mil millones en 2018 a USD 795,6 mil millones en 2025 (+69,7%). |
| Distribución regional | Asia Pacific alcanzó una participación máxima de 62,5% en 2019. Luego bajó de 61,7% en 2021 a 53,5% en 2024. En ese intervalo, Americas ganó 9,1 puntos porcentuales. |
| Posición relativa de China | La participación de China dentro de China + Asia Pacific Other pasó de 49,0% en 2015 a 56,0% en 2018 y 56,1% en 2021; en 2024 fue de 54,9%. El 49,8% de 2025 corresponde a una primera publicación, con un horizonte de revisión distinto. |
| Quiebres estructurales | La búsqueda trimestral con controles estacionales y dinámica autorregresiva no confirmó los indicios iniciales de un quiebre del crecimiento a fines de 2018. |
| Modelo de intervención | M0 estima que, desde 2018Q3, el factor de crecimiento anual del cociente China/AP Other fue 10,6% menor (IC nominal del 95%: −20,7% a +0,8%; p-valor HAC(1) = 0,0667). La hipótesis nula no se rechaza al 5%. |
| Cointegración | Con 40 trimestres, no se encontró evidencia suficiente de cointegración, ni con el vector fijo (1, −1) ni con un vector estimado mediante Engle–Granger (p-valor obtenido mediante bootstrap = 0,4265). |

WSTS asigna las ventas regionales según el **destino del envío** (cliente, distribuidor o consignatario), no según la dirección de facturación ni el lugar de producción. La categoría «China» incluye China continental, Hong Kong y Macao. Asia Pacific Other (AP Other) comprende el resto de la región Asia Pacific de WSTS.

## Datos y metodología

| Fuente | Cobertura y uso |
|---|---|
| [WSTS](https://www.wsts.org/) | Ventas mundiales y regionales de semiconductores, 2010–2025. |
| [SIA](https://www.semiconductors.org/data-resources/market-data/) | Series de China y Asia Pacific Other, 2015–2025. La muestra principal hasta 2024 utiliza la versión de los datos revisada a 12 meses (`plus_12_months`). |
| Fuentes oficiales | Cronología documentada de medidas comerciales, industriales y tecnológicas, principalmente entre 2014 y 2026. |

**Herramientas:** R, `ggplot2`, `strucchange`, `tseries`, `sandwich`, Git y GitHub.

La muestra principal de China y AP Other abarca 40 trimestres (2015Q1–2024Q4). Para construir los totales trimestrales multipliqué por tres las medias móviles de cierre de cada trimestre. Así obtuve 39 variaciones trimestrales sin solapamiento.

- **Quiebres estructurales.** Busqué posibles cambios en el crecimiento con una prueba supF, bootstrap iid y wild (399 réplicas por esquema) y ajuste de Holm para los tres contrastes principales.
- **Intervención.** Tomé 2018Q3 como referencia por la entrada en vigor de los primeros aranceles de la Sección 301. Usé simulaciones de Monte Carlo para evaluar el tamaño y la potencia de las pruebas, y errores estándar HAC de Newey–West con un rezago para la inferencia principal.
- **Relación de largo plazo.** Apliqué pruebas ADF estacionales con bootstrap de residuos (999 réplicas) y una prueba de Engle–Granger con bootstrap VAR-sieve de innovaciones emparejadas (1.999 réplicas).

## Fases del proyecto

| Fase | Alcance | Estado |
|---|---|---|
| 1 — Construcción de datos | Extracción, armonización y validación de series | Completada |
| 2 — Análisis exploratorio | Crecimiento, participaciones regionales, estacionalidad y diagnósticos | Completada |
| 3A — Quiebres estructurales | Modelos de quiebres, simulaciones y bootstrap | Completada; la reevaluación trimestral no corroboró los quiebres iniciales |
| 3B — Cronología de políticas | Cronología institucional documentada y registro de fuentes | Completada |
| 3C — Análisis de intervención | Calibración de potencia, modelos, descomposición y análisis de sensibilidad | Completada; la evidencia estadística es inconclusa |
| 4 — Integración y cointegración | Diagnósticos de integración, vector fijo y prueba de Engle–Granger | Completada; no se encontró evidencia suficiente de cointegración |
| 5 — Síntesis final | Integración de hallazgos, limitaciones y conclusiones | Completada |

La Fase 3C utiliza una fecha institucional dentro de un diseño retrospectivo. Sus resultados no confirman de manera independiente los quiebres de la Fase 3A ni identifican efectos causales.

## Documentación principal

- [Diseño de investigación](docs/ES/research_design_ES.md)
- [Cronología de políticas — Fase 3B](docs/ES/phase3b_timeline_guide_ES.md)
- [Marco económico — Fase 3C](docs/ES/phase3c_economic_framework_ES.md)
- [Protocolo de intervención — Fase 3C](docs/ES/phase3c_protocol_ES.md)
- [Resultados de intervención — Fase 3C](docs/ES/phase3c_results_ES.md)
- [Síntesis de resultados y conclusiones — Fase 5](docs/ES/phase5_synthesis_ES.md)
- [Registro de fuentes de la cronología](data/manual/phase3b_source_registry.csv)
- [Fuentes potenciales de datos externos de comercio](docs/ES/trade_data_sources_backlog_ES.md)
- [Informe preliminar — Fases 1–2 (español)](docs/ES/Semiconductores_II_Informe_Preliminar_Fases_1_y_2.pdf) · [English version](docs/EN/Semiconductors_II_Preliminary_Report_Phases_1_and_2.pdf)

## Código y reproducibilidad

```text
R/                  Scripts de procesamiento, análisis y visualización
data/processed/     Series de mercado armonizadas para el análisis
data/manual/        Registro de eventos y fuentes
docs/               Diseño, cronología, protocolos e informes preliminares
output/tables/      Validaciones, diagnósticos y resultados de los modelos
output/figures/     Figuras exploratorias y de investigación
reports/            Informes finales en español (ES/) e inglés (EN/)
```

Scripts principales de las etapas finales:

- `R/20_policy_intervention_models.R`: calibración y estimación de la Fase 3C.
- `R/21_policy_intervention_visualizations.R`: figuras de la Fase 3C. Lee las tablas guardadas y no vuelve a estimar los modelos.
- `R/22_integration_diagnostics.R`: diagnósticos de integración de la Fase 4.
- `R/23_engle_granger_cointegration.R`: prueba residual de cointegración de Engle–Granger con bootstrap.

Las tablas, figuras y registros de sesión disponibles se conservan en `output/`. Los scripts deben ejecutarse desde la raíz del repositorio. La reproducción integral desde un clon limpio no se ha comprobado de principio a fin; los documentos metodológicos registran las decisiones y limitaciones de cada etapa.

## Limitaciones

El análisis utiliza ventas nominales agregadas, una muestra trimestral corta y un diseño retrospectivo de intervención. Asia Pacific Other no es un grupo de control no expuesto. Las estadísticas regionales describen destinos de envío, no localizaciones productivas. Los resultados de la Fase 4 son compatibles con series I(1), pero no permiten establecer una relación estable de equilibrio de largo plazo. Por tanto, los resultados describen asociaciones históricas y no identifican efectos causales de políticas.

---

**Autor:** Santiago Castillo Marsicano  
**Estado:** proyecto completado en diciembre de 2026. Informes y figuras disponibles en español e inglés.
