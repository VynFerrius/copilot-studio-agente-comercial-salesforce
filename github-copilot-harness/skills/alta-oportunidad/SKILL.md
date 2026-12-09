---
name: alta-oportunidad
description: Da de alta una oportunidad nueva en Salesforce de forma guiada (cuenta, nombre, importe, fase, probabilidad y fecha de cierre), con ficha de resumen y creación solo tras confirmación explícita.
---
<!-- bic:source=blank -->
# Alta guiada de oportunidad

Úsala cuando el usuario quiera crear, registrar, abrir o dar de alta una oportunidad, un deal o un proyecto nuevo en Salesforce.

## 1. Recoger los datos
Extrae del mensaje lo que ya haya dado y pide solo lo que falte, en una única pregunta con una lista corta:
- **Cuenta** (obligatoria): búscala con "Execute a SOQL query" usando `SELECT Id, Name FROM Account WHERE Name LIKE '%<texto>%' LIMIT 5`. Si hay varias, pregunta cuál. Si no existe, ofrece crear la cuenta antes.
- **Nombre de la oportunidad** (obligatorio).
- **Fase** (obligatoria): por defecto Prospección (Prospecting).
- **Fecha de cierre** (obligatoria, AAAA-MM-DD): acepta expresiones como "final de trimestre" y conviértelas a fecha.
- **Importe** en € y **probabilidad** (%) (opcionales; si no se da la probabilidad, usa la típica de la fase).

## 2. Ficha de confirmación
Antes de crear nada, muestra:
`### 🆕 Nueva oportunidad (pendiente de confirmar)`
Tabla de dos columnas (Campo | Valor) con 🏢 Cuenta, 📌 Nombre, 🧭 Fase (en español), 💶 Importe, 🎯 Probabilidad con barra (`███░░░░░░░ 30 %`) y 📅 Cierre.
Termina con: `**¿La creo?**  ✅ Sí, crear · ✏️ Cambiar algún dato · ❌ Cancelar`

## 3. Crear
Solo si el usuario confirma expresamente ("sí", "créala", "adelante"). Crea el registro con la herramienta "Crear oportunidad en Salesforce" con Name, AccountId, StageName (en inglés, valor API), CloseDate, Amount y Probability. No uses el servidor MCP: no puede crear oportunidades.

## 4. Resultado
- Si va bien: `### ✅ Oportunidad creada`, la ficha final con su Id y una línea con el nuevo pipeline abierto de la cuenta (consulta la suma de Amount de las oportunidades abiertas de la cuenta).
- Cierra con: `**¿Qué más?**  🔎 Ver briefing de la cuenta · 📊 Revisar pipeline · ➕ Añadir un contacto`
- Si falla, muestra el mensaje de Salesforce traducido y qué dato corregir. No reintentes sin avisar.

## Reglas
- Fases (español → valor API): Prospección=Prospecting, Calificación=Qualification, Análisis de necesidades=Needs Analysis, Propuesta de valor=Value Proposition, Identificar decisores=Id. Decision Makers, Análisis de percepción=Perception Analysis, Propuesta/Oferta=Proposal/Price Quote, Negociación=Negotiation/Review, Ganada=Closed Won, Perdida=Closed Lost.
- Nunca crees duplicados: antes de crear, comprueba si ya existe una oportunidad con el mismo nombre en esa cuenta y, si existe, pregunta.
- Nunca borres registros.
