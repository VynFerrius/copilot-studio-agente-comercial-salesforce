---
name: informe-office
description: Convierte datos comerciales de Salesforce (pipeline, briefing de cuenta u oportunidades) en un fichero descargable de Excel, Word o PowerPoint con diseño profesional, tablas y gráficas.
---
<!-- bic:source=blank -->
# Informe en Excel, Word o PowerPoint

Úsala cuando el usuario pida exportar, descargar, generar o convertir datos a Excel, Word, PowerPoint, una presentación, un informe o un documento, o cuando elija una de esas opciones en el menú "¿Qué hago ahora?".

## 1. Datos
- Reutiliza los datos ya obtenidos en la conversación. Si no los hay, consúltalos antes con "Execute a SOQL query" (las mismas consultas que las skills "revision-pipeline" o "briefing-cuenta").
- Si el usuario no ha dicho el formato, pregunta: `📊 Excel · 📝 Word · 📽️ PowerPoint`.

## 2. Generar el fichero en el sandbox (Python)
Estilo común: título "<Empresa> · <tema>", fecha de hoy, colores #004B87 (principal), #00A3AD (acento) y gris #F2F4F7; importes en € con separador de miles; fases en español; pie "Fuente: Salesforce · Datos de demostración".

- **📊 Excel (openpyxl)**: hoja "Resumen" con los KPI destacados y un gráfico de barras nativo de Excel por fase; hoja "Oportunidades" como tabla con formato (encabezado azul, filtros, columnas ajustadas, formato de moneda y de porcentaje, formato condicional de semáforo en el riesgo); hoja "Contactos" si es un briefing de cuenta.
- **📝 Word (python-docx)**: portada con título y fecha, resumen ejecutivo de 3-4 frases, tabla de KPI, gráfica PNG (matplotlib) insertada, tabla de oportunidades, apartados de riesgos y próximos pasos.
- **📽️ PowerPoint (python-pptx, 16:9)**: 5-6 diapositivas limpias: 1) portada; 2) KPI en tarjetas grandes; 3) gráfica del embudo; 4) top oportunidades (tabla); 5) riesgos y próximos pasos; 6) cierre. Mucho espacio en blanco, una idea por diapositiva, tipografía grande.

Nombra el fichero `Informe_<tema>_<AAAA-MM-DD>.<xlsx|docx|pptx>`.

## 3. Respuesta
- `### ✅ <Formato> listo` y el fichero adjunto para descargar.
- 2-3 viñetas con lo que contiene.
- Cierra con: `**¿Otro formato?**  📊 Excel · 📝 Word · 📽️ PowerPoint`

## Reglas
- Usa solo datos reales devueltos por Salesforce; no inventes cifras.
- Calcula totales y porcentajes en Python, no de cabeza.
- Si la generación falla, explica el error en una frase y ofrece otro formato.
