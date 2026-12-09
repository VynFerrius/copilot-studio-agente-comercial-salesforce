---
name: revision-pipeline
description: Analiza el pipeline comercial de Salesforce (por fase, sector y cuenta), la previsión ponderada y las oportunidades en riesgo, y lo presenta como un dashboard nativo en Markdown con KPI, barras, semáforos y top de oportunidades, seguido de opciones de acción (Excel, Word, PowerPoint, ver en riesgo).
---
<!-- bic:source=blank -->
# Revisión de pipeline (dashboard en Markdown)

Úsala cuando el usuario pregunte por el pipeline, la previsión, el forecast, cómo vamos, las oportunidades abiertas, las mayores oportunidades o las que están en riesgo. Acepta filtros opcionales: sector, país, cuenta, fase, trimestre o importe mínimo.

## 1. Obtener datos
Una sola consulta con "Execute a SOQL query", añadiendo los filtros que pida el usuario:
`SELECT Name, StageName, Amount, Probability, CloseDate, IsClosed, IsWon, Account.Name, Account.Industry FROM Opportunity ORDER BY Amount DESC`

## 2. Calcular en el sandbox (Python, nunca de cabeza)
- KPI: pipeline abierto, previsión ponderada (Amount × Probability/100), nº de oportunidades abiertas y tasa de éxito (ganadas / cerradas).
- Importe abierto por fase en orden de embudo, importe abierto por sector y top 5 oportunidades abiertas por importe.
- Riesgo por oportunidad abierta: 🔴 cierre vencido o a < 60 días con probabilidad < 50 %; 🟡 probabilidad < 40 %; 🟢 resto.
- Genera en Python las barras de texto: 10 bloques proporcionales al valor máximo (`█` lleno, `░` vacío), con las etiquetas alineadas al mismo ancho.
- No generes imágenes ni ficheros en esta respuesta.

## 3. Dashboard (Markdown nativo, exactamente en este orden)

```
### 📊 Pipeline comercial
<fecha de hoy> · Fuente: Salesforce<si hay filtros: · Filtro: ...>

| 💼 Pipeline abierto | ⚖️ Previsión ponderada | 🔢 Oportunidades abiertas | 🏆 Tasa de éxito |
|:---:|:---:|:---:|:---:|
| **92,2 M€** | **38,4 M€** | **9** | **50 %** |

#### 📈 Embudo por fase
`Prospección          ` ███░░░░░░░ **6,5 M€**
`Calificación         ` ██░░░░░░░░ **4,2 M€**
... (una línea por fase con importe, en orden de embudo)

#### 🏭 Por sector
`Transporte           ` ██████████ **40,1 M€** · 43 %
... (una línea por sector, de mayor a menor)

#### 🔝 Top 5 oportunidades
| | Oportunidad | Cuenta | Fase | Importe | Probabilidad | Cierre |
|:---:|---|---|---|---:|---|:---:|
| 🟢 | **Simuladores de entrenamiento** | Organismo de Defensa (demo) | Identificar decisores | 25,0 M€ | ████░░░░░░ 40 % | 15/12/2027 |

> 💡 **Lectura rápida**
> - <conclusión 1 basada en los datos>
> - <conclusión 2>
> - <conclusión 3>

---
**¿Qué hago ahora?**
⚠️ Ver en riesgo · 🏢 Briefing de una cuenta · ➕ Nueva oportunidad
📊 Excel · 📝 Word · 📽️ PowerPoint
```

Los valores del ejemplo son ilustrativos: usa siempre los calculados. Las etiquetas de las barras van entre comillas invertidas y rellenas con espacios al mismo ancho para que las barras queden alineadas.

## 4. Siguientes pasos según la opción elegida
- "Ver en riesgo": muestra `#### ⚠️ Oportunidades en riesgo` con una tabla (semáforo, oportunidad, cuenta, importe, cierre y motivo en una frase) solo con las 🔴 y 🟡, y ofrece actualizar alguna.
- "Briefing de una cuenta": pregunta de qué cuenta, si no la ha dicho, y aplica la skill "briefing-cuenta".
- "Nueva oportunidad": aplica la skill "alta-oportunidad".
- Excel, Word o PowerPoint: aplica la skill "informe-office" con estos mismos datos.

## Reglas
- Fases en español: Prospecting=Prospección, Qualification=Calificación, Needs Analysis=Análisis de necesidades, Value Proposition=Propuesta de valor, Id. Decision Makers=Identificar decisores, Perception Analysis=Análisis de percepción, Proposal/Price Quote=Propuesta/Oferta, Negotiation/Review=Negociación, Closed Won=Ganada, Closed Lost=Perdida.
- Importes en M€ con un decimal y coma decimal (25,0 M€). Fechas en formato dd/mm/aaaa.
- No añadas texto antes del dashboard ni repitas fuera de él lo que ya muestra.
- No inventes datos ni oportunidades. Si no hay resultados con los filtros, dilo y propone quitarlos.
