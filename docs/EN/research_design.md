# Research Design — Semiconductors II

**English** | [Español](../ES/research_design_ES.md)

> **Document status:** This file preserves the project's initial research question, hypotheses and empirical workflow. The completed empirical design and final interpretation are documented in the Phase 3C protocol and results report, and in the Phase 5 synthesis. The original hypotheses are retained as part of the research record; they should not be read as causal claims supported by the final estimates.

## Core question

Did the trade and technology policies implemented by the United States and China in the context of the so-called trade war significantly change the dynamics of the global semiconductor market?

## General hypothesis

**H0:** U.S. and Chinese trade and technology policies did not produce statistically significant changes in the dynamics of semiconductor sales.

**H1:** U.S. and Chinese trade and technology policies produced statistically significant changes in the dynamics of semiconductor sales.

## Historical policy chronology

The initial presidency-based working periods are no longer used as empirical intervention windows.

Policy dates and historical stages are documented in:

- docs/EN/phase3b_timeline_guide.md
- data/manual/phase3b_source_registry.csv

The chronology was constructed after the initial endogenous structural-break analysis. Policy dates must therefore be selected from documented institutional events rather than chosen to match estimated breakpoints.

Announcement, enactment and effective dates should be distinguished whenever relevant.

Temporal proximity between a policy event and a statistical breakpoint is not, by itself, evidence of causality.

## Initial empirical workflow

1. Build and validate the master dataset.
2. Reconstruct regional sales dynamics with China separated where available.
3. Study levels, growth, shares, volatility, and time-series properties.
4. Run pre-specified hypothesis tests.
5. Test historically motivated structural breaks.
6. Detect endogenous structural breaks.
7. Estimate intervention models.
8. Add bilateral trade data only if the initial results require analysis of trade diversion or mechanisms.

## Interpretation rule

Rejecting H0 around a policy date is not, by itself, sufficient evidence of causality. Results must be evaluated against competing shocks such as COVID-19, semiconductor cycles, crypto, supply shortages, AI demand, and broader macroeconomic conditions.
