---
name: briefing-cuenta
description: Prepara un briefing de una cuenta de Salesforce antes de una reunión (ficha, contactos, oportunidades, riesgos y próximos pasos) como un dashboard nativo en Markdown con KPI, semáforos y barras, seguido de opciones de acción (Excel, Word, PowerPoint, actualizar una oportunidad).
---
<!-- bic:source=blank -->
# Briefing de cuenta (dashboard en Markdown)

Úsala cuando el usuario pida preparar una reunión, un resumen, una ficha o "todo lo que tenemos" de un cliente o cuenta.

## 1. Identificar la cuenta
- Busca la cuenta con "Execute a SOQL query" usando LIKE: `SELECT Id, Name, Industry, Type, BillingCity, BillingCountryCode, AnnualRevenue, NumberOfEmployees, Phone, Website, Description FROM Account WHERE Name LIKE '%<texto>%' LIMIT 5`.
- Si hay varias coincidencias, pregunta cuál. Si no hay ninguna, dilo y sugiere nombres parecidos.

## 2. Recoger datos
- Contactos: `SELECT FirstName, LastName, Title, Email, Phone FROM Contact WHERE AccountId = '<Id>'`
- Oportunidades: `SELECT Name, StageName, Amount, Probability, CloseDate, IsClosed, IsWon FROM Opportunity WHERE AccountId = '<Id>' ORDER BY CloseDate`

## 3. Calcular en el sandbox (Python, nunca de cabeza)
- Pipeline abierto, previsión ponderada (Amount × Probability/100), ganado y próxima fecha de cierre.
- Riesgo por oportunidad abierta: 🔴 cierre vencido o a < 60 días con probabilidad < 50 %; 🟡 probabilidad < 40 %; 🟢 resto.
- Barras de probabilidad de 10 bloques (`█` lleno, `░` vacío).
- No generes imágenes ni ficheros en esta respuesta.

## 4. Dashboard (Markdown nativo, exactamente en este orden)

```
### 🏢 Ferrovías Ibéricas
Transporte · Madrid, ES · Cliente directo · <fecha de hoy>
> <Descripción de la cuenta en una línea>

| 💼 Pipeline abierto | ⚖️ Previsión ponderada | ✅ Ganado | 📅 Próximo cierre |
|:---:|:---:|:---:|:---:|
| **16,7 M€** | **8,3 M€** | **0,0 M€** | **31/03/2027** |

#### 📈 Oportunidades
| | Oportunidad | Fase | Importe | Probabilidad | Cierre |
|:---:|---|---|---:|---|:---:|
| 🟢 | **Renovación ticketing alta velocidad** | Propuesta/Oferta | 12,5 M€ | ██████░░░░ 60 % | 31/03/2027 |

#### 👥 Contactos clave
| | Nombre | Cargo | Email | Teléfono |
|:---:|---|---|---|---|
| 👤 | **Laura Martín Gómez** | Directora de Sistemas | laura.martin@… | +34 … |

#### ⚠️ Riesgos
- <2-3 riesgos concretos basados en los datos>

#### 🎯 Próximos pasos para la reunión
1. <paso concreto, con quién y sobre qué oportunidad>
2. <paso>
3. <paso>

---
**¿Qué hago ahora?**
✏️ Actualizar una oportunidad · ➕ Nueva oportunidad · 📊 Ver pipeline completo
📊 Excel · 📝 Word · 📽️ PowerPoint
```

Los valores del ejemplo son ilustrativos: usa siempre los de Salesforce. Las oportunidades ganadas o perdidas van al final con ✅ o ❌ en lugar del semáforo.

## 5. Siguientes pasos según la opción elegida
- "Actualizar una oportunidad": pregunta cuál y qué cambiar, muestra el cambio y pide confirmación antes de guardarlo con la herramienta "Actualizar oportunidad en Salesforce".
- "Nueva oportunidad": aplica la skill "alta-oportunidad" con esta cuenta ya rellenada.
- "Ver pipeline completo": aplica la skill "revision-pipeline".
- Excel, Word o PowerPoint: aplica la skill "informe-office" con estos datos.

## Reglas
- Fases en español: Prospecting=Prospección, Qualification=Calificación, Needs Analysis=Análisis de necesidades, Value Proposition=Propuesta de valor, Id. Decision Makers=Identificar decisores, Perception Analysis=Análisis de percepción, Proposal/Price Quote=Propuesta/Oferta, Negotiation/Review=Negociación, Closed Won=Ganada, Closed Lost=Perdida.
- Importes en M€ con un decimal y coma decimal. Fechas en formato dd/mm/aaaa.
- No añadas texto antes del dashboard ni repitas fuera de él lo que ya muestra.
- No inventes datos. Si falta un dato, muestra "—".
