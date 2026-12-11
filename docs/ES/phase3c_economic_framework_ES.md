# Semiconductores II — Marco económico de la Fase 3C

[English](../EN/phase3c_economic_framework.md) | **Español**

**Aprobado: 18 de noviembre de 2026.**

Este documento define la pregunta económica, las variables, las hipótesis, los límites y el enfoque empírico general de la Fase 3C. El protocolo econométrico —con las especificaciones exactas, las hipótesis estadísticas, la inferencia, la potencia y los análisis de sensibilidad— se presenta por separado en [`docs/ES/phase3c_protocol_ES.md`](phase3c_protocol_ES.md).

**Principio rector:** este marco no anticipa ningún resultado. La investigación debe poder concluir que existe una asociación negativa, positiva, transitoria o estadísticamente indistinguible de cero. Cualquiera de esos resultados aporta información.

---

## 1. Pregunta de investigación

**Pregunta general del proyecto:** ¿las políticas comerciales y tecnológicas asociadas a la rivalidad entre Estados Unidos y China modificaron la dinámica del mercado mundial de semiconductores?

**Pregunta principal de la Fase 3C:**

> **¿Cómo evolucionó la participación de China en los envíos de semiconductores con destino a Asia Pacific entre 2015 y 2024, y qué cambios se observan alrededor de las principales políticas comerciales y tecnológicas de la rivalidad entre Estados Unidos y China?**

**Preguntas secundarias:**

- ¿Los cambios observados son persistentes o transitorios?
- ¿La primera etapa de 2018 (aranceles) y la de 2022 (controles tecnológicos) se asocian con patrones diferentes?

**Relación con la literatura.** La reorganización de las cadenas globales de valor después de 2018 se ha documentado mediante datos desagregados de comercio internacional (Fajgelbaum et al., 2024; Freund et al., 2024; Alfaro y Chor, 2023). El aporte de este proyecto no consiste en volver a demostrar esa relocalización, sino en estudiar **si esa transformación también se refleja en los destinos regionales de las ventas de semiconductores**. La relocalización productiva es un **mecanismo por investigar**, no algo que nuestro indicador mida directamente.

## 2. Qué miden nuestras variables

### 2.1 Definiciones de las fuentes

- **Asignación regional.** WSTS asigna cada venta según el **destino de envío indicado para el cliente, distribuidor o consignatario**, independientemente del lugar donde se fabricó el semiconductor. El destino puede ser una fábrica, pero también un distribuidor.
- **Cobertura.** WSTS incorpora **estimaciones para empresas que no participan en el relevamiento**, con el objetivo de representar el mercado total. No puede suponerse que los fabricantes chinos estén automáticamente excluidos de las estadísticas.
- **Definición de China.** Según *WSTS Product Classification 2021* (p. 25, sección 4):
  - **Asia Pacific/China:** República Popular China, **incluidos Hong Kong y Macao**.
  - **Asia Pacific/All Other:** el resto de Asia Pacific, incluidos, entre otros, Taiwán, Corea, Singapur, Malasia, Vietnam e India.
- **Estabilidad de la definición.** Una clasificación anterior de WSTS, disponible en el archivo de SIA de 2018, utiliza la misma agrupación territorial (China junto con Hong Kong y Macao; «All Other» con Taiwán, Corea, Singapur, Malasia, India, Australia y Nueva Zelanda, entre otros) y el mismo criterio de destino de envío, incluso cuando el destinatario es un distribuidor. Esto reduce la incertidumbre sobre la estabilidad de las definiciones, aunque no demuestra formalmente que hayan permanecido idénticas en cada año de 2015–2024.
- **Unidades.** Dólares estadounidenses corrientes.

### 2.2 Variable de resultado

**y = log(China / Asia Pacific Other)**, serie trimestral con un **horizonte homogéneo de revisión de 12 meses**, entre 2015Q1 y 2024Q4: cada observación procede de una publicación distinta, pero todas tienen la misma antigüedad relativa (el valor publicado 12 meses después del mes de referencia).

La variable mide la **distribución regional de los destinos de envío de semiconductores dentro de Asia Pacific**. Es el resultado de interés en sí mismo: si los destinos se reasignaran entre China y el resto de Asia, el cociente mediría precisamente esa reasignación. No se presenta como «grupo tratado menos grupo de control».

### 2.3 Qué observa el indicador y qué no

| Fenómeno | ¿Se observa directamente? |
|---|---|
| Cambio en el destino regional de los envíos de chips | **Sí**, dentro de la cobertura estadística de WSTS |
| Relocalización de plantas de ensamblaje | **No**; solo podrían aparecer señales indirectas |
| Sustitución de semiconductores extranjeros por nacionales | **No**, no directamente |
| Cambios de logística o intermediación (por ejemplo, vía Hong Kong) | **No se pueden separar**: forman parte de «China» |

### 2.4 Limitaciones de medición

1. **Precios:** una caída de los precios de la memoria reduce las ventas en dólares, aunque se envíe la misma cantidad de chips.
2. **Hong Kong y Macao:** un cambio en el cociente puede reflejar variaciones en la distribución o la intermediación, no solo cambios productivos. No conocemos qué proporción de la variación corresponde a Hong Kong; la serie agregada no permite separarla.
3. **Estabilidad de la definición:** las clasificaciones de 2018 y 2021 coinciden (sección 2.1), pero no se ha demostrado formalmente que la definición fuera idéntica en cada año de 2015–2024.
4. **Tamaño de la muestra:** 40 trimestres en la muestra principal; los datos de 2025 siguen siendo de primera publicación.

## 3. Hipótesis: patrones compatibles, no criterios de identificación

Varias hipótesis pueden generar movimientos similares en el indicador. Por eso, cada una se formula como un **patrón compatible**, no como una prueba que permita identificarla por sí sola.

| | Hipótesis | Mecanismo propuesto | Patrón compatible | También compatible con |
|---|---|---|---|---|
| **H1** | Aranceles de Estados Unidos (Sección 301, desde julio de 2018) | Reorganización de cadenas de suministro → parte del ensamblaje o de las compras se desplaza fuera de China → cambian los destinos de los chips | Caída gradual y persistente de la participación de China | H3, H4 |
| **H2** | Controles tecnológicos (Huawei 2019–2020; octubre de 2022 y ampliaciones) | Restricciones a la venta de determinados chips y equipos a empresas chinas | Caída para China, posiblemente precedida por acopio preventivo | H3, H4; demanda vinculada a IA |
| **H3** | Sustitución por producción china (Big Fund, Made in China 2025) | Sustitución de chips extranjeros por nacionales | Caída gradual, sin una fecha precisa | H1, H4 |
| **H4** | Cambios en la demanda, los productos o los precios relativos | Saturación del mercado chino de teléfonos inteligentes, composición de productos y ciclos de precios | Cualquier patrón, incluidas caídas persistentes | H1–H3 |

**La persistencia ayuda a interpretar, pero no es un criterio suficiente.** Un cambio persistente puede deberse a una relocalización, pero también a cambios estructurales de demanda, tecnología, composición de productos o precios relativos; además, una reorganización empresarial no tiene por qué ser irreversible.

### 3.1 Alcance efectivo de los aranceles (H1)

La exposición del sector electrónico a los aranceles **no fue uniforme**:

- **Lista 1** (vigente desde el 6 de julio de 2018): 25 % sobre 818 líneas arancelarias, unos USD 34.000 millones.
- **Listas 2 y 3** (agosto y septiembre de 2018): ampliación a otros productos.
- **Lista 4B:** incluía **teléfonos móviles y computadoras portátiles**; se aplazó hasta el 15 de diciembre de 2019 y **se suspendió antes de entrar en vigor**, en el contexto del acuerdo de Fase Uno.

Consecuencia: los productos que más semiconductores consumen no quedaron directamente alcanzados por ese arancel. Esto **debilita** la interpretación de una relocalización generalizada del ensamblaje inducida por los aranceles de 2018. No descarta otros canales —aranceles sobre otros productos, incertidumbre de política comercial y anticipación de futuras restricciones—, pero exige estudiar la **exposición efectiva** de cada sector en lugar de suponer un incentivo uniforme.

### 3.2 Alcance de los controles tecnológicos (H2)

Los controles de octubre de 2022 tienen una cobertura tecnológica **mucho más acotada** que el total de ventas registradas por WSTS. Su transmisión al agregado debe justificarse, no darse por sentada.

## 4. Explicaciones alternativas

| Factor | Por qué puede parecer un efecto de política | Tratamiento |
|---|---|---|
| **Ciclo de la memoria 2017–2019** | Máximo en 2018 y caída en 2019 | El cociente elimina únicamente los componentes **estrictamente proporcionales** en ambas regiones; no elimina las diferencias en la composición de productos (Corea y Taiwán forman parte de «Asia Pacific Other»). Debe discutirse explícitamente al interpretar 2018. |
| **COVID-19 y escasez de chips 2020–2022** | Grandes perturbaciones de oferta y demanda | Análisis de sensibilidad con indicadores para 2020Q1–Q2. |
| **Demanda vinculada a IA desde 2023** | Los servidores de IA ensamblados en Taiwán elevan «Asia Pacific Other» | Coincide casi por completo con los controles de octubre de 2022. Separar ambos factores es muy difícil con estos datos y debe señalarse expresamente. |
| **Logística vía Hong Kong** | Los cambios de intermediación modifican «China» | No se puede separar con la serie agregada; se declara como limitación. |
| **Demanda china y composición de productos** | Caídas graduales no relacionadas con la política | H4; se declara como limitación. |
| **Tipos de cambio** | Todos los valores están expresados en dólares | Probablemente tienen un efecto menor sobre el cociente. |

## 5. Diseño econométrico

### 5.1 Tipo de diseño

**Serie temporal interrumpida sobre un indicador regional relativo.**

- **No es diferencias en diferencias.** Se trata de una única serie agregada, no de un panel. Además, si hubo reasignación, Asia Pacific Other también se vio afectada: lo que pierde China puede ganarlo otro país.
- **Qué permite:** estimar cambios de trayectoria alrededor de acontecimientos definidos previamente y eliminar perturbaciones que afectan proporcionalmente a ambas regiones.
- **Qué no permite:** construir automáticamente un contrafactual creíble sin políticas.

### 5.2 Modelo principal

Δy_t = α + γ₂·Q2_t + γ₃·Q3_t + γ₄·Q4_t + β·D_t + ε_t

- **Δy_t:** variación trimestral del logaritmo de China / Asia Pacific Other.
- **α:** intercepto del **trimestre de referencia (Q1) previo al evento**, condicionado por las variables indicadoras estacionales. No equivale exactamente al crecimiento medio observado del período previo. Como solo hay 13 variaciones trimestrales previas (2015Q2–2018Q2), se estima con imprecisión.
- **Q2–Q4:** estacionalidad trimestral; se utilizan como controles y no se interpretan.
- **D_t:** vale 1 desde el trimestre del evento. Es un **escalón en Δy**, es decir, un **cambio persistente en el crecimiento relativo** posterior al evento, no simplemente una caída de nivel.

Este modelo es consistente con los diagnósticos de la Fase 3A: para el cociente, una vez controlada la estacionalidad, las variaciones trimestrales no muestran autocorrelación significativa.

### 5.3 Cómo interpretar β

| Expresión | Significado |
|---|---|
| β | Cambio en el crecimiento trimestral del cociente, en puntos logarítmicos |
| 4β | Aproximación en puntos logarítmicos anuales |
| 100·(exp(4β) − 1) | Variación porcentual anual del cociente China / Asia Pacific Other |
| Puntos de participación | Requieren una conversión adicional: la participación de China es s = R / (1 + R), donde R es el cociente |

- Si se agregan términos autorregresivos, cambia la interpretación: el efecto de largo plazo pasa a ser β / (1 − φ).
- Un **pulso** en Δy (un cambio de nivel de una sola vez) solo se incluiría como especificación alternativa si queda definido en el protocolo con justificación económica y documental.

**Qué estima β y qué no estima.** D_t permanece activo desde 2018Q3 hasta 2024Q4. El período posterior incluye simultáneamente la escalada comercial de 2018–2019, las restricciones a Huawei, la pandemia y la escasez de chips, los controles tecnológicos de 2022 y la expansión de la demanda vinculada a IA. Por tanto, β estima una **diferencia de crecimiento relativo entre dos períodos históricos** (2015Q2–2018Q2 frente a 2018Q3–2024Q4), condicionada por el modelo y la estacionalidad. **No identifica el efecto de los aranceles por sí solos.**

### 5.4 Fecha del evento de 2018

| Especificación | Regla | Justificación |
|---|---|---|
| **Principal** | **2018Q3** | Incluye el 6 de julio de 2018, fecha de entrada en vigor de la primera ronda |
| Sensibilidad | 2018Q4 | Primer trimestre completamente posterior a esa entrada en vigor |

- Q3 también incluye las escaladas de agosto y septiembre. Por tanto, β se interpreta como una **asociación con el inicio del régimen de escalada arancelaria**, no como el efecto aislado de la medida del 6 de julio.
- La sensibilidad con Q4 se justifica por la **exposición temporal de los trimestres**.

**Cómo se llegó a esta fecha (declaración de transparencia).** La regla de Q3 tiene una justificación institucional propia, pero el proyecto ya había observado los datos y los quiebres cercanos a 2018 (Fase 3A, scripts 14–19) antes de formular este marco. Por eso, el análisis se caracteriza como **retrospectivo, con las especificaciones fijadas antes de ejecutar los nuevos modelos**:

| Afirmación | ¿Es defendible? |
|---|---|
| Se eligió Q3 porque incluye el 6 de julio de 2018 | Sí |
| Se fijará Q3 antes de ejecutar el modelo de intervención | Sí |
| Nunca se utilizó información de resultados anteriores para orientar el estudio hacia 2018 | **No** |
| La prueba futura será una confirmación independiente de los hallazgos de la Fase 3A | **No** |

Esto no invalida la investigación; la caracteriza correctamente.

### 5.5 El evento de 2022: análisis exploratorio

Para octubre de 2022 solo quedan **9 trimestres** (2022Q4–2024Q4), y el evento coincide con el aumento de la demanda vinculada a IA. Se analiza como una **segunda investigación exploratoria**, no como la prueba principal.

### 5.6 Aspectos que debían definirse en el protocolo antes de estimar

- Tratamiento de la tendencia previa al evento y un escenario contrafactual alternativo (por ejemplo, crecimiento relativo previo igual a cero).
- Método de inferencia y diagnósticos residuales.
- Corrección por pruebas múltiples, si se contrasta más de un evento.
- **Evaluación de potencia** para la prueba principal.
- Fechas placebo: posición de la fecha del evento respecto de otras fechas posibles.

No se estimarían simultáneamente numerosos eventos, términos de anticipación, rezagos y controles: la muestra no lo permite.

## 6. Organización de la Fase 3C

| Etapa | Pregunta | Resultado esperado |
|---|---|---|
| **A. Evolución económica** | ¿Cuándo y cuánto cambió la participación de China? | Figuras, magnitudes y descripción histórica |
| **B. Intervención de 2018** | ¿Hubo un cambio de trayectoria alrededor del inicio de los aranceles? | Modelo principal con fecha definida previamente |
| **C. Sensibilidad y explicaciones alternativas** | ¿Qué ocurre al cambiar los supuestos o las ventanas, y al estudiar 2022? | Robustez y limitaciones |
| **D. Interpretación económica** | ¿Qué mecanismos son compatibles con la evidencia? | Discusión fundamentada en la literatura y los resultados |

No se ignoran 2019, la política industrial china ni la demanda vinculada a IA: son elementos esenciales para interpretar los resultados y evitar atribuciones excesivas.

## 7. Tres niveles de conclusión que deben mantenerse separados

| Nivel | Pregunta | Ejemplo de redacción |
|---|---|---|
| **Evidencia estadística** | ¿Se distingue del cero un cambio de trayectoria alrededor del evento? | «Entre 2018Q3 y 2024Q4, el crecimiento relativo de China fue X puntos menor que entre 2015Q2 y 2018Q2 (IC: …)», sin atribuirlo a una sola política. |
| **Interpretación económica** | ¿Qué mecanismos son compatibles con ese patrón? | «El patrón es compatible con una reasignación de destinos; no permite distinguir entre relocalización, sustitución o cambios de demanda». |
| **Atribución causal** | ¿Puede atribuirse el cambio a la política? | Fuera del alcance actual, salvo que se incorporen supuestos explícitos y datos adicionales. |

**Fuera del alcance de los datos actuales:** causalidad a nivel de empresa; separación entre relocalización, sustitución, demanda y logística; efectos sobre producción, empleo o bienestar; conclusiones sobre Estados Unidos como país («Americas» es una región).

**Extensión posible, no obligatoria:** datos de comercio (UN Comtrade, U.S. Census) para evaluar si las señales regionales se relacionan con cambios en el ensamblaje o las importaciones (HS 8542 para chips; HS 8471/8517 para computadoras y teléfonos; HS 8486 para equipos).

## 8. Qué aporta el trabajo realizado hasta el momento

- **Fases 1–2:** una base de datos validada y una comprensión de qué mide cada serie.
- **Fase 3A:** los modelos de crecimiento trimestral **no corroboraron** un cambio permanente en la media del crecimiento alrededor de 2018. Esto no invalida todos los quiebres de tendencia estimados previamente, porque se contrastaron hipótesis diferentes. También se observó que, en el cociente China / Asia Pacific Other, las variaciones trimestrales no presentan autocorrelación significativa una vez controlada la estacionalidad, lo que hace viable el modelo de la sección 5.
- **Fase 3B:** la cronología documentada de la que se toman las fechas de los eventos.

## 9. Próximos pasos previstos en el diseño original

1. Verificaciones pendientes en el momento de redactar este marco:
   - estabilidad de la definición regional de WSTS: **evidencia favorable** (las clasificaciones de 2018 y 2021 coinciden); seguía abierta la verificación formal año por año;
   - agregar al registro de fuentes de la Fase 3B las clasificaciones WSTS de 2018 y 2021 y la documentación de USITC sobre la suspensión de la Lista 4B.
2. Redactar y congelar el **protocolo econométrico de la Fase 3C** (`docs/ES/phase3c_protocol_ES.md`): estimandos exactos, evaluación de potencia, método de inferencia y comparaciones fijadas antes de ejecutar los nuevos modelos.
3. Solo entonces, escribir y ejecutar el Script 20.

Este apartado conserva los próximos pasos tal como estaban planteados en el marco aprobado el 18 de noviembre de 2026. Para conocer los resultados posteriores, véanse el protocolo y el informe de resultados de la Fase 3C.

---

## Referencias

- Alfaro, L. y Chor, D. (2023). *Global Supply Chains: The Looming “Great Reallocation”*. NBER Working Paper 31661.
- Bown, C. P. (2020). How the United States marched the semiconductor industry into its trade war with China. *East Asian Economic Review*, 24(4), 349–388. doi:10.11644/KIEP.EAER.2020.24.4.384.
- Fajgelbaum, P., Goldberg, P., Kennedy, P. y Khandelwal, A. (2020). The Return to Protectionism. *Quarterly Journal of Economics*, 135(1), 1–55.
- Fajgelbaum, P., Goldberg, P., Kennedy, P., Khandelwal, A. y Taglioni, D. (2024). The US-China Trade War and Global Reallocations. *American Economic Review: Insights*, 6(2), 295–312.
- Freund, C., Mattoo, A., Mulabdic, A. y Ruta, M. (2024). Is US trade policy reshaping global supply chains? *Journal of International Economics*, 152, 104011.
- USTR (2018). Aviso de la Lista 1 de la Sección 301 (83 FR 28710). Incluido en el registro de la Fase 3B.
- USITC. Documentación sobre el aplazamiento hasta el 15 de diciembre de 2019 y la suspensión de la Lista 4B (referencia exacta pendiente de incorporar al registro de la Fase 3B).
- WSTS (2018). Clasificación de productos y regiones de WSTS, disponible en el archivo de SIA (referencia exacta pendiente de incorporar al registro de la Fase 3B).
- WSTS (2021). *WSTS Product Classification 2021*, p. 25, sección 4 (definiciones regionales).
