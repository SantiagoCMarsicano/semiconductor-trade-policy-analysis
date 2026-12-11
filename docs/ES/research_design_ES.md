# Diseño de investigación — Semiconductores II

[English](../EN/research_design.md) | **Español**

> **Estado del documento:** este archivo conserva la pregunta, las hipótesis y la secuencia empírica planteadas al inicio del proyecto. El diseño empírico finalmente aplicado y su interpretación se documentan en el protocolo y el informe de resultados de la Fase 3C, y en la síntesis de la Fase 5. Las hipótesis originales se mantienen como parte del registro de investigación; no deben interpretarse como afirmaciones causales respaldadas por las estimaciones finales.

> Traducción al español de `docs/EN/research_design.md` en la rama `main`. El original ya contenía la pregunta y las hipótesis en español; aquí se traducen los apartados restantes sin cambiar el contenido.

## Pregunta central

¿Las políticas comerciales y tecnológicas implementadas por Estados Unidos y China en el marco de la denominada guerra comercial modificaron significativamente la dinámica del mercado global de semiconductores?

## Hipótesis general

**H₀:** las políticas comerciales y tecnológicas de Estados Unidos y China no produjeron cambios estadísticamente significativos en la dinámica de las ventas de semiconductores.

**H₁:** las políticas comerciales y tecnológicas de Estados Unidos y China produjeron cambios estadísticamente significativos en la dinámica de las ventas de semiconductores.

## Cronología histórica de políticas

Los períodos de trabajo inicialmente definidos según presidencias ya no se utilizan como ventanas empíricas de intervención.

Las fechas de políticas y las etapas históricas están documentadas en:

- `docs/ES/phase3b_timeline_guide_ES.md`
- `data/manual/phase3b_source_registry.csv`

La cronología se construyó después del análisis endógeno inicial de quiebres estructurales. Por eso, las fechas de política deben seleccionarse a partir de acontecimientos institucionales documentados y no de su coincidencia con quiebres previamente estimados.

Cuando corresponda, deben distinguirse fecha de anuncio, aprobación y entrada en vigor.

La proximidad temporal entre una política y un quiebre estadístico no es, por sí sola, evidencia de causalidad.

## Secuencia empírica planteada inicialmente

1. Construir y validar la base maestra de datos.
2. Reconstruir la dinámica regional de ventas, distinguiendo a China siempre que los datos lo permitan.
3. Estudiar niveles, crecimiento, participaciones, volatilidad y propiedades de las series temporales.
4. Ejecutar pruebas de hipótesis especificadas de antemano.
5. Contrastar quiebres estructurales motivados por acontecimientos históricos.
6. Detectar quiebres estructurales endógenos.
7. Estimar modelos de intervención.
8. Incorporar datos comerciales bilaterales solo si los resultados iniciales requieren estudiar desvíos comerciales o mecanismos.

## Regla de interpretación

Rechazar H₀ cerca de la fecha de una política no basta para demostrar causalidad. Los resultados deben evaluarse frente a explicaciones competidoras como COVID-19, ciclos de semiconductores, criptomonedas, escasez de oferta, demanda vinculada a IA y condiciones macroeconómicas generales.
