# Víctimas registradas del conflicto Israel–Palestina

Análisis exploratorio de la evolución temporal y el perfil demográfico de las víctimas registradas en el archivo histórico aportado. No representa una actualización del conflicto actual.

**Autoría:** Omar Andrés Gordillo y Andrés Salazar. Proyecto de portafolio revisado a partir de ejercicios de Análisis de Datos de 2023; revisión en diciembre de 2026 con asistencia de Codex. Los ejemplos y simulaciones del curso se reconocen como material de partida.

## Vista previa

![Gráfico del proyecto](figures/01_anual.png)

## Hallazgos de esta ejecución

- El archivo contiene **11124 registros**, del **2000-10-02** al **2023-09-24**, según fecha del evento.
- Entre los años intermedios, **2014** presenta el mayor conteo: **2332 registros**.
- La región con mayor número de registros es **Gaza Strip**, con **7733** (69.5% del archivo).
- La mediana de edad, excluyendo 129 valores ausentes, es **23.0 años**.
- Se detectaron **7 filas exactamente duplicadas**; no se eliminan registros automáticamente.
- La base solo contiene víctimas registradas. No permite calcular probabilidades de morir por edad, ciudadanía o género.
- Se retiraron las regresiones exploratorias de ciudadanía y munición del informe principal: no responden a la pregunta descriptiva y las interpretaciones originales trataban categorías como cantidades ordenadas.

## Qué demuestra

Lectura y validación de datos; fechas explícitas; conteos anuales y mensuales; tratamiento de valores faltantes; distribución por edad, género y región; visualización con ggplot2.

## Ejecutar

Requiere R 4.4 o posterior. Desde la carpeta de este proyecto:

```sh
Rscript install.R
Rscript analysis.R
Rscript -e 'rmarkdown::render("report.Rmd")'
```

El último paso es opcional y requiere Pandoc, incluido con RStudio. En RStudio también se puede abrir `report.Rmd` y usar **Knit**. La ejecución usa rutas relativas y no descarga datos ni instala paquetes automáticamente.

## Resultados

Las tablas se generan en `results/`, las figuras en `figures/` y las conclusiones en [results/conclusiones.md](results/conclusiones.md). El informe HTML reúne el método, los resultados y los gráficos. `results/session-info.txt` registra las versiones utilizadas.

## Alcance y límites

La unidad es un registro de víctima, no un evento. Las proporciones describen este archivo y no estiman el riesgo de morir de una población. Los años inicial y final son parciales. La cobertura y las omisiones dependen de la fuente. No se infiere causalidad ni se combinan estos registros con eventos de otra base.

## Origen y créditos

Trabajo universitario conjunto de Omar Andrés Gordillo y Andrés Salazar. Archivos de partida: `Proyecto#1OAGG.Rmd`, `Proyecto Análisis.Rmd` y `ProyectoPt2.Rmd`. CSV local: `fatalities_isr_pse_conflict_2000_to_2023.csv`. Fuente probable, por nombre y esquema: [Kaggle / asaniczka](https://www.kaggle.com/datasets/asaniczka/fatalities-in-the-israeli-palestinian-conflict); referencia institucional: [B’Tselem](https://statistics.btselem.org/en/intro/fatalities). El enlace exacto de la descarga original no se conserva. El archivo de eventos de 2020–2023 no se mezcla: tiene otra unidad de observación.

Consulta [SOURCES.md](SOURCES.md) para la procedencia. No se asigna una licencia nueva a los datos ni al material docente de terceros.

## Verificación

El análisis y el informe HTML se ejecutaron correctamente con R 4.4.3, ggplot2 4.0.5, rmarkdown 2.32 y Pandoc 3.15. Se comprobaron los conteos, denominadores o particiones dentro del análisis, según el caso.

Para recrear el entorno probado con Conda:

```sh
conda env create -f environment.yml
conda activate israel-palestine-data-analysis
```

[Detalle de correcciones](CHANGES.md) · [Huella de los archivos originales](original-manifest.json)
