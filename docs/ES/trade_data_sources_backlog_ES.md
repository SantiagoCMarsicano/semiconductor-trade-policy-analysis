# Fuentes potenciales de datos externos de comercio (pendientes)

[English](../EN/trade_data_sources_backlog.md) | **Español**

> Traducción de `docs/EN/trade_data_sources_backlog.md` en `main`.

**Estado:** documentadas para estudiar su viabilidad futura; **todavía no se descargaron, procesaron ni utilizaron en ninguna estimación**. **Registro original:** 17/11/2026.

El análisis empírico actual continúa utilizando únicamente WSTS Historical Billings y SIA 3MMA. Esta nota registra dos posibles fuentes complementarias sin iniciar otra cadena de procesamiento ni modificar el alcance de las fases 3A/3C.

## 1. UN Comtrade — División de Estadística de las Naciones Unidas

- **Portal oficial:** https://comtradeplus.un.org/en/
- **Documentación API:** https://comtradeplus.un.org/en/api-docs
- **Proveedor:** División de Estadística de la ONU (UNSD); las autoridades nacionales aportan los registros de comercio de mercancías.
- **Variables potenciales:** país informante y socio, importaciones y exportaciones, clasificación y código HS, período, valor comercial en USD, cantidades cuando existan y metadatos pertinentes.
- **Productos candidatos:** HS 8542 (circuitos integrados electrónicos); HS 8541 y 8486 necesitan evaluar por separado sus alcances.
- **Uso futuro:** dinámica bilateral de semiconductores, redes comerciales, participaciones de mercado e hipótesis de desvío comercial.
- **Verificaciones necesarias:** cobertura 2010–2025, revisiones y armonización HS, discrepancias informante–socio, reexportaciones, valoración CIF/FOB, unidades, datos faltantes y límites de API.

## 2. U.S. Census Bureau — Series temporales de comercio internacional

- **Resumen oficial:** https://www.census.gov/data/developers/data-sets/international-trade.html
- **API de exportaciones HS:** https://api.census.gov/data/timeseries/intltrade/exports/hs.html
- **API de importaciones HS:** https://api.census.gov/data/timeseries/intltrade/imports/hs.html
- **Proveedor:** Oficina del Censo de Estados Unidos, estadísticas internacionales de comercio de mercancías.
- **Variables potenciales:** importaciones y exportaciones mensuales de Estados Unidos por país socio y producto HS, valores y otras medidas disponibles.
- **Uso futuro:** contraste bilateral con datos declarados por Estados Unidos y fechas mensuales de políticas comerciales.
- **Verificaciones necesarias:** convenciones de importación/exportación, concordancias entre clasificaciones, fechas iniciales de las series, datos faltantes y cambios de declaración.

## Reglas de medición e interpretación

1. **No tratar los flujos aduaneros y las ventas WSTS como totales equivalentes:** difieren en geografía, universo de productos, valoración y recuento.
2. Una correlación en crecimiento, giros cíclicos o participaciones es una **hipótesis contrastable**, no un supuesto permanente ni una identidad.
3. Sumar exportaciones/importaciones bilaterales puede duplicar movimientos y reexportaciones.
4. HS 8542 es un punto de partida práctico, pero no cubre todo el universo WSTS; HS 8541 y 8486 tienen ámbitos diferentes.
5. No se afirmará evidencia de redes, efectos bilaterales de políticas o concordancia de datos antes de reunir y auditar los datos y especificar los modelos.

## Decisión de alcance

Esta revisión metodológica no incluye llamadas a API, descargas, scripts de extracción, regresiones ni análisis de redes. Cualquier uso futuro de estas fuentes sería una extensión con alcance independiente, sujeta a una auditoría de datos y a un diseño de investigación propios. Este registro no inicia el trabajo con SEMI ni con otros proveedores.
