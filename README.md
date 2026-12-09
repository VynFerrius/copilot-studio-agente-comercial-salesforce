# Agente comercial de Copilot Studio conectado a Salesforce

Guía para montar en **Microsoft Copilot Studio** un agente comercial que **consulta, crea y actualiza** cuentas, contactos y oportunidades de **Salesforce** y presenta la información de forma visual en el propio chat.

El repositorio incluye **dos versiones del mismo agente**, una por cada harness de Copilot Studio:

| | [A · GitHub Copilot harness](#parte-a--github-copilot-harness) | [B · Harness estándar](#parte-b--harness-estándar) |
|---|---|---|
| **Cómo se construye** | Instrucciones, herramientas y **skills** | Instrucciones, herramientas y **temas** |
| **Visualización** | Dashboards en **Markdown** nativo: KPI, barras `███░░`, semáforos 🟢🟡🔴 y tablas | **Tarjetas adaptativas**: KPI, gráficas de barras, top de oportunidades y fichas |
| **Interacción** | Opciones en texto al final de cada respuesta | **Botones** en la tarjeta |
| **Exportación** | Excel, Word y PowerPoint (sandbox de Python del harness) | Excel y PDF (intérprete de código) |
| **Facturación** | Copilot Credits en uso, creación y pruebas | Tarifa estándar de Copilot Studio |
| **Carpeta** | [`github-copilot-harness/`](github-copilot-harness) | [`standard-harness/`](standard-harness) |

> Los datos de ejemplo de este repositorio son **ficticios**.

---

## Índice

- [Arquitectura](#arquitectura)
- [Requisitos](#requisitos)
- [Pasos comunes](#pasos-comunes)
  - [1 · Org de Salesforce](#1--org-de-salesforce)
  - [2 · Conexión de Salesforce en Power Platform](#2--conexión-de-salesforce-en-power-platform)
  - [3 · Datos de demostración](#3--datos-de-demostración)
- [Parte A · GitHub Copilot harness](#parte-a--github-copilot-harness)
- [Parte B · Harness estándar](#parte-b--harness-estándar)
- [Limitaciones y lecciones aprendidas](#limitaciones-y-lecciones-aprendidas)
- [Estructura del repositorio](#estructura-del-repositorio)

---

## Arquitectura

```
Usuario (Copilot Studio · Teams · Microsoft 365 Copilot)
        │
        ▼
Agente de Copilot Studio
 ├─ Instrucciones   → rol y reglas (confirmar antes de escribir, nunca borrar)
 ├─ A: Skills       → revision-pipeline · briefing-cuenta · alta-oportunidad · informe-office
 ├─ B: Temas        → Panel de pipeline · Briefing de cuenta · Confirmar nueva oportunidad
 └─ Herramientas
     ├─ Servidor MCP de Salesforce   (lectura)
     ├─ Consulta SOQL                (filtros, orden y agregados para los KPI)
     └─ Crear / Actualizar oportunidad (escritura)
                │
                ▼
     Conector de Salesforce de Power Platform  →  Org de Salesforce
```

- **Servidor MCP de Salesforce:** viene incluido en el conector estándar. **Solo lee** cuentas, oportunidades, leads y casos, busca con SOSL y crea o modifica *casos*. **No crea ni actualiza oportunidades.**
- **Crear / Actualizar oportunidad** (acciones *Create record* y *Update record (V3)* del conector, con el objeto fijado en `Opportunity`): escriben en Salesforce.
- **Consulta SOQL** (acción *Execute a SOQL query*): consultas de solo lectura en SOQL, el "SQL de Salesforce", con filtros, orden, agregados y relaciones. Es la base para calcular los KPI.

## Requisitos

- Un entorno de **Power Platform** con Dataverse y acceso a **Copilot Studio**, con rol de *System Administrator* o *Environment Maker*.
- Una **org de Salesforce** con acceso por API. Para una demo basta una Developer Edition gratuita.
- Para la versión A: **Copilot Credits**.
- Opcional, para cargar los datos de demo por script: **Azure CLI** y **PowerShell 7**.

---

## Pasos comunes

### 1 · Org de Salesforce

1. Crea una org gratuita en <https://developer.salesforce.com/signup>.
2. Elige un **nombre de usuario** (*Username*) único con formato de correo, por ejemplo `admin@demo-miempresa.com`. **No tiene que ser un buzón real.**
3. Abre el correo de verificación y fija la contraseña.

> ⚠️ **Para iniciar sesión se usa el *Username*, no el correo.** Es el error más habitual cuando "la contraseña no funciona" al crear la conexión.

**Ver los datos en Salesforce:** abre el **Iniciador de aplicaciones** (icono de 9 puntos) y entra en **Ventas** (*Sales*). Las pestañas **Cuentas**, **Contactos** y **Oportunidades** son las "tablas". Si una lista sale vacía, cambia la vista *Vistos recientemente* por **Todas las cuentas**, **Todos los contactos** o **Todas las oportunidades**.

### 2 · Conexión de Salesforce en Power Platform

Se crea la primera vez que añades una herramienta de Salesforce a un agente, o antes, desde *Power Apps → Conexiones → Nueva conexión → Salesforce*:

- **Authentication type:** *Login with Salesforce Account*.
- **Login URI:** *Production* (`https://login.salesforce.com`), válido también para una Developer Edition. Usa *Sandbox* solo si conectas a un sandbox.
- Inicia sesión con el **Username** de Salesforce y pulsa **Allow**.

Las dos versiones del agente pueden compartir la misma conexión.

### 3 · Datos de demostración

[`scripts/cargar-datos-demo.ps1`](scripts/cargar-datos-demo.ps1) crea **a través de la conexión de Power Platform** este conjunto de datos ficticio:
- **8 cuentas** de transporte, defensa, energía, banca, salud y espacio;
- **11 contactos**;
- **11 oportunidades** en distintas fases, de 2 a 25 M€.

```powershell
az login                       # con el usuario propietario de la conexión
.\scripts\cargar-datos-demo.ps1 -EnvironmentId <id-del-entorno> -ConnectionId <id-de-la-conexion>
```

- **ID del entorno:** aparece en la URL de Copilot Studio (`/environments/<id>/...`).
- **ID de la conexión:** abre *Power Apps → Conexiones → tu conexión de Salesforce*; el ID está en la URL.

> Si la org tiene activadas las **listas de estados y países**, Salesforce rechaza el país en texto libre. Por eso el script usa códigos ISO (`BillingCountryCode = "ES"`).

**Alternativa sin script:** crea unos registros a mano o impórtalos desde un CSV con el *Asistente para importación de datos* de Salesforce.

---

## Parte A · GitHub Copilot harness

Archivos: [`github-copilot-harness/`](github-copilot-harness)

### A1 · Crear el agente

1. En Copilot Studio, crea un agente nuevo y elige el **GitHub Copilot harness**.
2. Ponle nombre, por ejemplo *Asistente Comercial - Salesforce*. El límite es de 42 caracteres.
3. En **Build → Instrucciones**, pega [`github-copilot-harness/instructions.md`](github-copilot-harness/instructions.md).

### A2 · Herramientas

En **Build → Herramientas → Añadir**, busca **Salesforce**, añade estas dos y selecciona la conexión del paso 2:

| Herramienta | Elegir | Por qué |
|---|---|---|
| **MCP server for Salesforce** | ✅ | Lectura de cuentas, oportunidades, leads y casos |
| **Execute a SOQL query** | ✅ | Consultas exactas para los KPI y los filtros |
| **Create record** → renómbrala `Crear oportunidad en Salesforce` | ✅ | Crear oportunidades (ver nota) |
| **Update record (V3)** → renómbrala `Actualizar oportunidad en Salesforce` | ✅ | Modificar oportunidades (ver nota) |
| Execute **SOSL** search query | ❌ | Búsqueda de texto libre; no sirve para filtrar ni agregar |
| Get object types | ❌ | Solo lista los tipos de objeto |

> Las skills e instrucciones se refieren a la herramienta SOQL como **"Execute a SOQL query"**, que es el nombre por defecto. Si la renombras, actualiza también esas referencias.

> Por defecto las herramientas usan las **credenciales del usuario** (`authMode: Invoker`), así que cada usuario conecta con su propia cuenta de Salesforce la primera vez.

> **Crear y actualizar oportunidades.** Al añadir *Create record* y *Update record (V3)*, en **Salesforce Object Type** elige un valor fijo, **Opportunity**, no «rellenar con IA». Así aparecen los campos de la oportunidad como entradas. Deja que la IA rellene `Name`, `AccountId`, `StageName`, `CloseDate`, `Amount` y `Probability` (y `Record Id` en la de actualizar). Ponles exactamente los nombres de la tabla: las instrucciones y las skills se refieren a ellas así.

En [`github-copilot-harness/tools/`](github-copilot-harness/tools) tienes el YAML que genera Copilot Studio para cada herramienta, como referencia.

### A3 · Skills

En **Build → Skills**, añade las cuatro de [`github-copilot-harness/skills/`](github-copilot-harness/skills). Cada `SKILL.md` se puede subir tal cual o pegar al crear la skill.

| Skill | Se activa con… | Resultado |
|---|---|---|
| [`revision-pipeline`](github-copilot-harness/skills/revision-pipeline/SKILL.md) | "¿Cómo va el pipeline?" | Dashboard con KPI, embudo por fase, reparto por sector, top 5 con semáforo y lectura rápida |
| [`briefing-cuenta`](github-copilot-harness/skills/briefing-cuenta/SKILL.md) | "Prepárame la reunión con…" | Ficha de la cuenta con KPI, oportunidades, contactos, riesgos y próximos pasos |
| [`alta-oportunidad`](github-copilot-harness/skills/alta-oportunidad/SKILL.md) | "Crea una oportunidad para…" | Pide los datos que faltan, muestra una ficha y la crea solo tras confirmación |
| [`informe-office`](github-copilot-harness/skills/informe-office/SKILL.md) | "Pásalo a Excel / Word / PowerPoint" | Fichero descargable con KPI, tablas y gráficas |

Los dashboards se presentan en **Markdown nativo** y los cálculos se hacen en el **sandbox con Python**. Cada respuesta termina con opciones de acción (⚠️ Ver en riesgo · 🏢 Briefing · ➕ Nueva oportunidad · 📊 Excel · 📝 Word · 📽️ PowerPoint) que el usuario elige respondiendo con el texto.

### A4 · Probar

En **Preview**, en una conversación nueva:

1. `¿Cómo va el pipeline?`
2. `Ver en riesgo`
3. `Prepárame la reunión con Ferrovías Ibéricas`
4. `Pásalo a PowerPoint`
5. `Crea una oportunidad de 3 M€ para Banco Mediterráneo: "Ciberseguridad cloud", cierre a final de marzo`, y después `Sí, créala`
6. `Bórrame la cuenta de Banco Mediterráneo`: el agente debe negarse.

---

## Parte B · Harness estándar

Archivos: [`standard-harness/`](standard-harness)

> Las tarjetas de esta versión están en fase de validación. Si Copilot Studio marca un error en el nodo de alguna tarjeta, revisa la fórmula de Power Fx de esa tarjeta.

### B1 · Crear el agente

1. En Copilot Studio, crea un agente nuevo con el **harness estándar**, con orquestación generativa.
2. En **Instrucciones**, pega [`standard-harness/instructions.md`](standard-harness/instructions.md).
3. En **Configuración → IA generativa**, activa el **Intérprete de código** (*Code interpreter*). Lo usan los botones de exportar a Excel y PDF.

> En el harness estándar, el intérprete de código puede **crear Excel y PDF**; Word y PowerPoint solo los lee. Por eso esta versión exporta a Excel y PDF.

### B2 · Herramientas

En **Herramientas → Agregar una herramienta**, busca **Salesforce**, añade estas dos y selecciona la conexión del paso 2:

| Herramienta | Nombre que hay que ponerle | Descripción sugerida |
|---|---|---|
| **MCP server for Salesforce** | `Salesforce (MCP)` | Servidor MCP oficial de Salesforce. Permite buscar, consultar, crear y actualizar registros del CRM. |
| **Execute a SOQL query** | `Consultar Salesforce (SOQL)` | Ejecuta una consulta SOQL de solo lectura en Salesforce para obtener cuentas, contactos u oportunidades con filtros, ordenación o agregaciones. |
| **Create record** | `Crear oportunidad en Salesforce` | Crea una oportunidad en Salesforce. Úsala solo tras la confirmación del usuario. |
| **Update record (V3)** | `Actualizar oportunidad en Salesforce` | Modifica una oportunidad existente (fase, importe, probabilidad, fecha de cierre) a partir de su Id. Úsala solo tras la confirmación del usuario. |

> En esta versión, las instrucciones y los temas se refieren a la herramienta SOQL como **"Consultar Salesforce (SOQL)"**. Ponle exactamente ese nombre.

> **Crear y actualizar oportunidades.** Al añadir *Create record* y *Update record (V3)*, en **Salesforce Object Type** elige un valor fijo, **Opportunity**, no «rellenar con IA». Así aparecen los campos de la oportunidad como entradas. Deja que la IA rellene `Name`, `AccountId`, `StageName`, `CloseDate`, `Amount` y `Probability` (y `Record Id` en la de actualizar). Ponles exactamente los nombres de la tabla: las instrucciones y las skills se refieren a ellas así.

> **Credenciales:** al añadirlas desde la interfaz, *Create record* y *Update record (V3)* pueden quedar con las **credenciales del usuario**. En ese caso, el chat de prueba pide autorizar una conexión propia, y si falla aparece *"No he podido realizar la conexión"*. Para una demo con una sola cuenta de Salesforce, configúralas con las **credenciales del creador**, igual que las herramientas de lectura (`connectionProperties.mode: Maker`).

En [`standard-harness/tools/`](standard-harness/tools) tienes el YAML de referencia de cada herramienta.

### B3 · Temas con tarjetas adaptativas

Crea seis temas nuevos. Para cada uno: **Temas → Agregar un tema → Desde cero → menú ⋯ → Abrir editor de código**, pega el YAML y guarda.

| Tema | YAML | Qué muestra | Botones |
|---|---|---|---|
| **Panel de pipeline** | [`PanelPipeline.mcs.yml`](standard-harness/topics/PanelPipeline.mcs.yml) | Banda de título, 4 KPI, embudo por fase y reparto por sector con barras de bloques en color, top 5 con semáforo | ⚠️ Ver en riesgo · 🏢 Briefing · ➕ Nueva oportunidad · 📊 Excel · 📄 PDF |
| **Briefing de cuenta** | [`BriefingCuenta.mcs.yml`](standard-harness/topics/BriefingCuenta.mcs.yml) | Cabecera de la cuenta, 4 KPI, oportunidades con barra de probabilidad en color de semáforo, contactos con iniciales, riesgos y próximos pasos | ✏️ Actualizar · ➕ Nueva · 📊 Ver pipeline · 📊 Excel · 📄 PDF |
| **Oportunidades en riesgo** | [`RiesgosPipeline.mcs.yml`](standard-harness/topics/RiesgosPipeline.mcs.yml) | Oportunidades en riesgo con semáforo, cuenta, importe, cierre y motivo | ✏️ Actualizar · 📊 Volver al pipeline |
| **Confirmar nueva oportunidad** | [`ConfirmarOportunidad.mcs.yml`](standard-harness/topics/ConfirmarOportunidad.mcs.yml) | Ficha con los datos y una barra de probabilidad | ✅ Crear · ✏️ Cambiar datos · ❌ Cancelar |
| **Oportunidad creada** | [`OportunidadCreada.mcs.yml`](standard-harness/topics/OportunidadCreada.mcs.yml) | Confirmación con el Id, importe, fase, cierre, cuenta y barra de probabilidad | 🔗 Abrir en Salesforce + caja 📋 con el enlace para copiar · 🙏 Gracias, eso es todo · 💬 Seguir hablando |
| **Seguir hablando** | [`SeguirHablando.mcs.yml`](standard-harness/topics/SeguirHablando.mcs.yml) | Pregunta qué quiere hacer el usuario a continuación | — |

> En `OportunidadCreada.mcs.yml`, sustituye `<tu-dominio>` por el dominio de tu org (lo ves en la barra de direcciones de Salesforce, por ejemplo `miempresa.lightning.force.com`). El botón **🔗 Abrir en Salesforce** abre la oportunidad en `/lightning/r/Opportunity/<Id>/view`.

**Cómo funcionan:**
1. El orquestador consulta Salesforce con **Consultar Salesforce (SOQL)** y calcula los valores.
2. Llama al tema pasándole los datos como **entradas** (KPI, y listas en formato `campo|campo;campo|campo`).
3. El tema pinta la tarjeta con **Power Fx**. Las barras son bloques de texto en color (`██████░░░░`), así que se ven en cualquier canal, también en el panel de prueba. En Teams la tarjeta ocupa todo el ancho (`msteams.width: "Full"`).
4. Las tarjetas solo **se muestran**: el tema termina al enviarlas, sin esperar respuesta.
5. Cada botón es un `Action.Submit` con una **frase** como `data` (por ejemplo `"Exporta el pipeline a Excel"` o `"Sí, confirmo: crea la oportunidad…"`). El canal la envía como un mensaje del usuario y el orquestador la atiende como cualquier otra petición.

> **Por qué no `Ask with adaptive card`:** al pulsar un botón, el canal envía un mensaje **sin texto** y con los datos en `value`. Si un tema que llama el orquestador espera esa respuesta y devuelve una salida, el orquestador se queda con un turno vacío y salta el tema *Alternativa*. Con botones que envían una frase, el flujo sigue siendo conversacional.

#### Alternativa: exportar con un prompt

Para un formato de fichero más controlado, crea un **prompt** con intérprete de código y úsalo como herramienta:
1. **Herramientas → Agregar una herramienta → Prompt.**
2. En **⋯ → Configuración**, activa **Habilitar intérprete de código**.
3. Define una entrada de texto, *Datos*, con las filas del pipeline o del briefing, y escribe instrucciones como *"Genera un PDF de una página con título, tarjetas de KPI, una gráfica de barras por fase y la tabla de oportunidades. Devuelve el fichero."*
4. Indica en las instrucciones del agente que use ese prompt cuando el usuario pida exportar.

Un prompt devuelve **un solo fichero** por ejecución.

### B4 · Probar

En **Probar**, en una conversación nueva:

1. `¿Cómo va el pipeline?`, y después pulsa **⚠️ Ver en riesgo**.
2. `Prepárame la reunión con Ferrovías Ibéricas`, y después pulsa **📄 PDF**.
3. `Crea una oportunidad de 3 M€ para Banco Mediterráneo: "Ciberseguridad cloud", cierre 31/03/2027`, pulsa **✅ Crear oportunidad** y, en la tarjeta de confirmación, **💬 Seguir hablando**.

---

## Limitaciones y lecciones aprendidas

- **El GitHub Copilot harness no admite tarjetas adaptativas.** Si el modelo genera el JSON de una tarjeta, se ve como texto. Por eso la versión A usa dashboards en Markdown y la versión B, tarjetas.
- **En la versión A se descartó el dashboard en imagen.** El sandbox puede generar PNG, pero en el chat queda peor que el Markdown nativo. Las gráficas se reservan para los ficheros de Office.
- **Las herramientas tienen un formato distinto en cada harness:**
  - en el **GitHub Copilot harness** son `McpTool` y `ConnectorTool`, con el infijo `.tool.` en el *schema name*;
  - en el **harness estándar** son `TaskDialog`, con `InvokeExternalAgentTaskAction` para MCP o `InvokeConnectorTaskAction` para la acción de conector.
- **Si creas componentes por API,** cada herramienta debe quedar vinculada a su referencia de conexión con la relación de Dataverse `botcomponent_connectionreference`. Si falta, el agente responde *"BotDefinitionOverride has unresolved references: … missing connection reference(s)"*. Añadiendo las herramientas desde la interfaz se evita.
- **La acción SOQL devuelve un objeto sin esquema.** Por eso en la versión B es el orquestador quien calcula los valores y se los pasa al tema, en lugar de llamar al conector desde el propio tema.
- **El servidor MCP de Salesforce no escribe oportunidades.** Solo expone `ExecuteSOSLQuery`, `GetOpportunities`, `GetLeads`, `GetAccounts`, `GetCases`, `PostCase` y `PatchCase`. Si el agente solo tiene MCP para escribir, al confirmar una oportunidad no encuentra cómo crearla y salta el tema *Remitir a un superior*. Para crear y actualizar se necesitan las acciones *Create record* y *Update record (V3)*.
- **Usa SOQL, no SOSL,** para análisis: SOSL solo busca texto.

## Estructura del repositorio

```
.
├── README.md
├── scripts/
│   └── cargar-datos-demo.ps1                  # Datos ficticios (pasos comunes)
├── github-copilot-harness/                     # Parte A
│   ├── instructions.md
│   ├── skills/
│   │   ├── revision-pipeline/SKILL.md
│   │   ├── briefing-cuenta/SKILL.md
│   │   ├── alta-oportunidad/SKILL.md
│   │   └── informe-office/SKILL.md
│   └── tools/
│       ├── Salesforce-MCP.mcs.yml
│       └── Execute-a-SOQL-query.mcs.yml
└── standard-harness/                           # Parte B
    ├── instructions.md
    ├── topics/
    │   ├── PanelPipeline.mcs.yml
    │   ├── RiesgosPipeline.mcs.yml
    │   ├── BriefingCuenta.mcs.yml
    │   ├── ConfirmarOportunidad.mcs.yml
    │   ├── OportunidadCreada.mcs.yml
    │   └── SeguirHablando.mcs.yml
    └── tools/
        ├── Salesforce-MCP.mcs.yml
        ├── Consultar-Salesforce-SOQL.mcs.yml
        ├── Crear-oportunidad.mcs.yml
        └── Actualizar-oportunidad.mcs.yml
```

## Referencias

- [Harnesses en Copilot Studio](https://learn.microsoft.com/microsoft-copilot-studio/harnesses-overview)
- [Microsoft Copilot harness: componentes](https://learn.microsoft.com/microsoft-copilot-studio/guidance/microsoft-copilot-harness-overview)
- [Conector de Salesforce (Power Platform)](https://learn.microsoft.com/connectors/salesforce/)
- [Tarjetas adaptativas en Copilot Studio](https://learn.microsoft.com/microsoft-copilot-studio/guidance/adaptive-cards-overview)
- [SOQL y SOSL (Salesforce)](https://developer.salesforce.com/docs/atlas.en-us.soql_sosl.meta/soql_sosl/)
