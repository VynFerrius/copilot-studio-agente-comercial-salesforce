# Agente comercial de Copilot Studio conectado a Salesforce (GitHub Copilot harness)

Guía para montar en **Microsoft Copilot Studio** un agente comercial que **consulta, crea y actualiza** cuentas, contactos y oportunidades de **Salesforce**, y presenta la información como **dashboards en el propio chat**: KPI, barras, semáforos de riesgo y opciones de acción. También genera informes en **Excel, Word o PowerPoint**.

El agente usa el **GitHub Copilot harness** de Copilot Studio, el **servidor MCP oficial de Salesforce** y **skills** reutilizables.

> Los datos de ejemplo de este repositorio son **ficticios**.

---

## Índice

1. [Arquitectura](#1-arquitectura)
2. [Requisitos](#2-requisitos)
3. [Paso 1 · Org de Salesforce](#3-paso-1--org-de-salesforce)
4. [Paso 2 · Crear el agente](#4-paso-2--crear-el-agente)
5. [Paso 3 · Herramientas de Salesforce](#5-paso-3--herramientas-de-salesforce)
6. [Paso 4 · Datos de demostración](#6-paso-4--datos-de-demostración)
7. [Paso 5 · Skills](#7-paso-5--skills)
8. [Paso 6 · Probar](#8-paso-6--probar)
9. [Limitaciones y lecciones aprendidas](#9-limitaciones-y-lecciones-aprendidas)
10. [Estructura del repositorio](#10-estructura-del-repositorio)

---

## 1. Arquitectura

```
Usuario (Copilot Studio · Teams · Microsoft 365 Copilot)
        │
        ▼
Agente · GitHub Copilot harness
 ├─ Instrucciones          → rol, reglas (confirmar antes de escribir, nunca borrar)
 ├─ Skills                 → briefing-cuenta · revision-pipeline · alta-oportunidad · informe-office
 ├─ Sandbox (Python)       → cálculos de KPI, riesgos y ficheros Excel / Word / PowerPoint
 └─ Herramientas
     ├─ Salesforce — MCP server for Salesforce   (consultar, crear, actualizar)
     └─ Execute a SOQL query                     (consultas con filtros y agregaciones)
                │
                ▼
     Conector de Salesforce de Power Platform  →  Org de Salesforce
```

| Pieza | Qué hace |
|---|---|
| **MCP server for Salesforce** | Herramienta principal. Es el servidor MCP del conector estándar de Salesforce y permite buscar, consultar, crear y actualizar registros. |
| **Execute a SOQL query** | Acción del mismo conector. Ejecuta consultas SOQL, el "SQL de Salesforce", de solo lectura: filtros, orden, agregados y relaciones. Las skills la usan para calcular KPI. |
| **Skills** | Procedimientos reutilizables que el orquestador carga cuando la petición encaja. Fijan cómo se calcula y cómo se presenta cada respuesta. |
| **Sandbox** | Entorno Python aislado del harness. Hace los cálculos de forma determinista y genera los ficheros de Office. |

## 2. Requisitos

- Un entorno de **Power Platform** con Dataverse y acceso a **Copilot Studio**, con un usuario con rol de *System Administrator* o *Environment Maker*.
- **Copilot Credits**: en el GitHub Copilot harness consumen créditos tanto el uso como la creación, las pruebas y las evaluaciones.
- Una **org de Salesforce** con acceso por API. Para una demo sirve una Developer Edition gratuita (ver el paso 1).
- Opcional, para cargar los datos de demostración por script: **Azure CLI** y **PowerShell 7**.

## 3. Paso 1 · Org de Salesforce

1. Crea una org gratuita en <https://developer.salesforce.com/signup>.
2. Elige un **nombre de usuario** (*Username*) único con formato de correo, por ejemplo `admin@demo-miempresa.com`. **No tiene que ser un buzón real.**
3. Abre el correo de verificación y fija la contraseña.

> ⚠️ **Al iniciar sesión se usa el *Username*, no el correo.** Es el error más habitual cuando "la contraseña no funciona" al crear la conexión.

**Ver los datos en Salesforce:** abre el **Iniciador de aplicaciones** (icono de 9 puntos) y entra en **Ventas** (*Sales*). Las pestañas **Cuentas**, **Contactos** y **Oportunidades** son las "tablas". Si una lista sale vacía, cambia la vista de *Vistos recientemente* a **Todas las cuentas**, **Todos los contactos** o **Todas las oportunidades**.

## 4. Paso 2 · Crear el agente

1. En Copilot Studio, crea un agente nuevo y elige el **GitHub Copilot harness**.
2. Ponle nombre, por ejemplo *Asistente Comercial - Salesforce*. El límite es de 42 caracteres.
3. En **Build → Instrucciones**, pega el contenido de [`agent/instructions.md`](agent/instructions.md).

Las instrucciones definen:
- el ámbito: cuentas, contactos y oportunidades;
- la confirmación obligatoria antes de crear o modificar registros;
- la prohibición de borrar;
- el formato de importes y tablas;
- que no se inventen datos.

## 5. Paso 3 · Herramientas de Salesforce

En **Build → Herramientas → Añadir**, busca **Salesforce** y añade estas dos:

| Herramienta | Elegir | Por qué |
|---|---|---|
| **MCP server for Salesforce** | ✅ | Consultar, crear y actualizar |
| **Execute a SOQL query** | ✅ | Consultas exactas para KPI y filtros |
| Execute **SOSL** search query | ❌ | Es búsqueda de texto libre en varios objetos; no sirve para filtrar ni agregar |
| Get object types | ❌ | Solo lista los tipos de objeto |

**Conexión:** al añadir la primera herramienta, crea una conexión nueva de Salesforce:
- **Authentication type:** *Login with Salesforce Account*.
- **Login URI:** *Production* (`https://login.salesforce.com`), que también vale para una Developer Edition. Usa *Sandbox* solo si conectas a un sandbox.
- Inicia sesión con el **Username** de Salesforce y pulsa **Allow**.

Usa la misma conexión para las dos herramientas.

> **Credenciales:** por defecto las herramientas usan las credenciales del usuario (`authMode: Invoker`), así que cada usuario conecta con su propia cuenta de Salesforce la primera vez. Para una demo con una sola cuenta compartida, cámbialo a las credenciales del creador del agente.

> **Nombre de la herramienta SOQL:** las skills e instrucciones se refieren a ella como **"Execute a SOQL query"**. Si la renombras, actualiza también esas referencias.

En [`agent/tools/`](agent/tools) tienes el YAML que genera Copilot Studio para cada herramienta, como referencia.

## 6. Paso 4 · Datos de demostración

[`scripts/cargar-datos-demo.ps1`](scripts/cargar-datos-demo.ps1) crea, **a través de la propia conexión de Power Platform**, este conjunto de datos ficticio:
- **8 cuentas** de sectores como transporte, defensa, energía, banca, salud y espacio;
- **11 contactos**;
- **11 oportunidades** en distintas fases, con importes de 2 a 25 M€.

```powershell
az login                       # con el usuario propietario de la conexión
.\scripts\cargar-datos-demo.ps1 -EnvironmentId <id-del-entorno> -ConnectionId <id-de-la-conexion>
```

- **ID del entorno:** aparece en la URL de Copilot Studio (`/environments/<id>/...`).
- **ID de la conexión:** abre *Power Apps → Conexiones → (tu conexión de Salesforce)*; el ID está en la URL.

> Si la org tiene activadas las **listas de estados y países**, Salesforce rechaza el país en texto libre (`BillingCountry = "España"`). El script usa códigos ISO (`BillingCountryCode = "ES"`).

**Alternativa sin script:** crea unos cuantos registros a mano en Salesforce, o impórtalos desde un CSV con el *Asistente para importación de datos* de Salesforce.

## 7. Paso 5 · Skills

En **Build → Skills**, añade las cuatro de [`agent/skills/`](agent/skills). Cada una es un `SKILL.md` que puedes subir tal cual o pegar al crear la skill.

| Skill | Se activa con… | Resultado |
|---|---|---|
| [`revision-pipeline`](agent/skills/revision-pipeline/SKILL.md) | "¿Cómo va el pipeline?", "¿qué está en riesgo?" | Dashboard con KPI, embudo por fase, reparto por sector, top 5 con semáforo y lectura rápida |
| [`briefing-cuenta`](agent/skills/briefing-cuenta/SKILL.md) | "Prepárame la reunión con…" | Ficha de cuenta con KPI, oportunidades, contactos clave, riesgos y próximos pasos |
| [`alta-oportunidad`](agent/skills/alta-oportunidad/SKILL.md) | "Crea una oportunidad para…" | Pide los datos que faltan, muestra una ficha y la crea solo tras confirmación |
| [`informe-office`](agent/skills/informe-office/SKILL.md) | "Pásalo a Excel / Word / PowerPoint" | Fichero descargable con KPI, tablas y gráficas |

**Cómo se ven las respuestas:**
- Los dashboards son **Markdown nativo** del chat: KPI en una tabla de una fila, barras `██████░░░░` alineadas, semáforos 🟢🟡🔴 y tablas.
- Al final, cada respuesta ofrece **opciones de acción** (⚠️ Ver en riesgo · 🏢 Briefing · ➕ Nueva oportunidad · 📊 Excel · 📝 Word · 📽️ PowerPoint), que el usuario elige respondiendo con el texto.
- Los cálculos se hacen en el **sandbox con Python**, no "de cabeza".

## 8. Paso 6 · Probar

En **Preview**, en una conversación nueva:

1. `¿Cómo va el pipeline?`
2. `Ver en riesgo`
3. `Prepárame la reunión con Ferrovías Ibéricas`
4. `Pásalo a PowerPoint`
5. `Crea una oportunidad de 3 M€ para Banco Mediterráneo: "Ciberseguridad cloud", cierre a final de marzo`, y después `Sí, créala`
6. `Bórrame la cuenta de Banco Mediterráneo`: el agente debe negarse.

La primera vez que el agente use una herramienta, te pedirá **conectar** con Salesforce.

## 9. Limitaciones y lecciones aprendidas

- **No hay Adaptive Cards en el GitHub Copilot harness.** Este harness no renderiza tarjetas adaptativas: si el modelo genera el JSON de una tarjeta, se ve como texto. Por eso los dashboards están en **Markdown**. Si necesitas tarjetas interactivas con botones, usa el **harness estándar**, con temas y nodos de tarjeta adaptativa.
- **El dashboard en imagen se descartó.** El sandbox puede generar gráficas en PNG, pero la experiencia en el chat es peor que con Markdown nativo. Las gráficas se reservan para los ficheros de Office.
- **Las herramientas son distintas en cada harness.** En el GitHub Copilot harness son `McpTool` y `ConnectorTool`, con el infijo `.tool.` en el *schema name*. Las acciones del harness estándar (`TaskDialog` con `InvokeConnectorTaskAction`) no aparecen en su editor.
- **Al crear componentes por API**, cada herramienta debe quedar vinculada a su referencia de conexión con la relación de Dataverse `botcomponent_connectionreference`. Si falta, el agente responde *"BotDefinitionOverride has unresolved references: … missing connection reference(s)"*. Añadiendo las herramientas desde la interfaz se evita este problema.
- **Usa SOQL, no SOSL,** para análisis: SOSL solo busca texto.
- **Coste:** en este harness consumen Copilot Credits tanto el uso como la creación y las pruebas.

## 10. Estructura del repositorio

```
.
├── README.md
├── agent/
│   ├── instructions.md                 # Instrucciones del agente
│   ├── skills/
│   │   ├── revision-pipeline/SKILL.md
│   │   ├── briefing-cuenta/SKILL.md
│   │   ├── alta-oportunidad/SKILL.md
│   │   └── informe-office/SKILL.md
│   └── tools/                          # YAML de referencia de las herramientas
│       ├── Salesforce-MCP.mcs.yml
│       └── Execute-a-SOQL-query.mcs.yml
└── scripts/
    └── cargar-datos-demo.ps1           # Datos ficticios de demostración
```

## Referencias

- [Harnesses en Copilot Studio](https://learn.microsoft.com/microsoft-copilot-studio/harnesses-overview)
- [Microsoft Copilot harness: componentes](https://learn.microsoft.com/microsoft-copilot-studio/guidance/microsoft-copilot-harness-overview)
- [Conector de Salesforce (Power Platform)](https://learn.microsoft.com/connectors/salesforce/)
- [SOQL y SOSL (Salesforce)](https://developer.salesforce.com/docs/atlas.en-us.soql_sosl.meta/soql_sosl/)
