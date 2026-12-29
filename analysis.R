source("R/helpers.R")
data <- read.csv("data/fatalities.csv", na.strings = c("", "NA"), check.names = FALSE)
check_columns(data, c("date_of_event", "age", "gender", "event_location_region", "event_location", "citizenship"))
data$date <- as.Date(data$date_of_event, format = "%m/%d/%Y")
if (anyNA(data$date)) stop("Hay fechas de evento ausentes o con formato distinto de mes/día/año.")
if (any(!is.na(data$age) & (data$age < 0 | data$age > 120))) stop("Edad fuera del rango de validación.")
# No eliminar por nombre: homónimos y nombres ausentes no equivalen a duplicados.
duplicate_rows <- sum(duplicated(data))
save_table(data.frame(variable = names(data), ausentes = colSums(is.na(data))), "calidad")
data$year <- as.integer(format(data$date, "%Y"))
annual <- as.data.frame(table(data$year))
names(annual) <- c("year", "victimas")
annual$year <- as.integer(as.character(annual$year))
annual$cobertura <- ifelse(annual$year %in% range(data$year), "Año parcial del archivo", "Año intermedio")
save_table(annual, "victimas_por_anio")
month <- seq(as.Date(format(min(data$date), "%Y-%m-01")), as.Date(format(max(data$date), "%Y-%m-01")), by = "month")
monthly <- data.frame(month = month, victimas = as.integer(table(factor(format(data$date, "%Y-%m-01"), levels = as.character(month)))))
save_table(monthly, "victimas_por_mes")
category_summary <- function(x) {
  x[is.na(x)] <- "Sin dato"
  result <- as.data.frame(table(x))
  names(result) <- c("categoria", "victimas")
  result$proporcion <- result$victimas / nrow(data)
  result[order(-result$victimas), ]
}
gender <- category_summary(data$gender)
regions <- category_summary(data$event_location_region)
places <- category_summary(data$event_location)
ages <- cut(data$age, breaks = c(0, 18, 30, 45, 60, Inf), right = FALSE,
            labels = c("0–17", "18–29", "30–44", "45–59", "60 o más"))
age_groups <- category_summary(as.character(ages))
save_table(gender, "genero")
save_table(regions, "regiones")
save_table(places, "localidades")
save_table(age_groups, "edades")
stopifnot(sum(annual$victimas) == nrow(data), sum(monthly$victimas) == nrow(data),
          abs(sum(gender$proporcion) - 1) < 1e-10)
save_plot(ggplot(annual, aes(year, victimas, fill = cobertura)) + geom_col() +
  scale_fill_manual(values = c("Año parcial del archivo" = "#D89938", "Año intermedio" = "#206A80")) +
  labs(title = "Víctimas registradas por año", subtitle = "Los extremos temporales no cubren años completos", x = "Año del evento", y = "Registros", fill = "Cobertura"), "01_anual")
save_plot(ggplot(monthly, aes(month, victimas)) + geom_line(color = "#206A80") +
  labs(title = "Evolución mensual del archivo", x = "Mes del evento", y = "Registros"), "02_mensual")
save_plot(ggplot(data[!is.na(data$age), ], aes(age)) + geom_histogram(binwidth = 5, boundary = 0, fill = "#206A80", color = "white") +
  labs(title = "Distribución de edades registradas", subtitle = paste("Edades ausentes:", sum(is.na(data$age))), x = "Edad", y = "Registros"), "03_edades")
save_plot(ggplot(regions, aes(reorder(categoria, victimas), victimas)) + geom_col(fill = "#206A80") + coord_flip() +
  labs(title = "Registros por región del evento", x = NULL, y = "Registros"), "04_regiones")
save_plot(ggplot(gender, aes(categoria, victimas)) + geom_col(fill = "#206A80") +
  labs(title = "Registros por género consignado en la fuente", x = "Categoría original", y = "Registros"), "05_genero")
full_years <- annual[!annual$year %in% range(annual$year), ]
peak <- full_years[which.max(full_years$victimas), ]
write_findings(c(
  sprintf("- El archivo contiene **%s registros**, del **%s** al **%s**, según fecha del evento.", nrow(data), min(data$date), max(data$date)),
  sprintf("- Entre los años intermedios, **%s** presenta el mayor conteo: **%s registros**.", peak$year, peak$victimas),
  sprintf("- La región con mayor número de registros es **%s**, con **%s** (%.1f%% del archivo).", regions$categoria[1], regions$victimas[1], 100 * regions$proporcion[1]),
  sprintf("- La mediana de edad, excluyendo %s valores ausentes, es **%.1f años**.", sum(is.na(data$age)), median(data$age, na.rm = TRUE)),
  sprintf("- Se detectaron **%s filas exactamente duplicadas**; no se eliminan registros automáticamente.", duplicate_rows),
  "- La base solo contiene víctimas registradas. No permite calcular probabilidades de morir por edad, ciudadanía o género.",
  "- Se retiraron las regresiones exploratorias de ciudadanía y munición del informe principal: no responden a la pregunta descriptiva y las interpretaciones originales trataban categorías como cantidades ordenadas."
))

save_session()
