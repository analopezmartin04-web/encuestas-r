# Funciones para analizar encuestas --------------------------------------------
# Sirven para cualquier data.frame con una fila por persona.

# Lee un CSV de microdatos del CIS (versión numérica) y deja nombres cortos:
# "SEXO..Sexo.de.la.persona" pasa a ser "SEXO"
leer_cis <- function(ruta) {
  if (!file.exists(ruta)) stop("No se encuentra el fichero: ", ruta)
  datos <- read.csv(ruta, sep = ";", dec = ",")
  names(datos) <- sub("\\.\\..*$", "", names(datos))
  datos
}

# Convierte en valores perdidos los códigos indicados (NS/NC) de varias columnas
marcar_perdidos <- function(datos, columnas, codigos) {
  comprobar_columnas(datos, columnas)
  for (columna in columnas) {
    datos[[columna]][datos[[columna]] %in% codigos] <- NA
  }
  datos
}

# Media por persona de varios ítems, exigiendo un mínimo de respuestas válidas
crear_indice <- function(datos, items, minimo = ceiling(length(items) / 2)) {
  comprobar_columnas(datos, items)
  indice <- rowMeans(datos[items], na.rm = TRUE)
  indice[rowSums(!is.na(datos[items])) < minimo] <- NA
  unname(indice)
}

# Alfa de Cronbach de un grupo de ítems (fiabilidad del índice)
fiabilidad <- function(datos, items) {
  comprobar_columnas(datos, items)
  psych::alpha(datos[items], check.keys = FALSE, warnings = FALSE)$total$raw_alpha
}

# Estima modelos añadiendo bloques de variables de uno en uno.
# Todos usan los mismos casos completos, para poder compararlos.
modelos_por_bloques <- function(datos, respuesta, bloques) {
  variables <- c(respuesta, unlist(bloques, use.names = FALSE))
  comprobar_columnas(datos, variables)
  completos <- datos[complete.cases(datos[variables]), ]

  lapply(seq_along(bloques), function(i) {
    predictores <- unlist(bloques[seq_len(i)], use.names = FALSE)
    lm(reformulate(predictores, respuesta), data = completos)
  })
}

# Tabla resumen para comparar los modelos
comparar_modelos <- function(modelos) {
  data.frame(
    modelo = seq_along(modelos),
    n = sapply(modelos, nobs),
    r2_ajustado = sapply(modelos, function(m) summary(m)$adj.r.squared),
    aic = sapply(modelos, AIC)
  )
}

# Coeficientes con errores estándar robustos (HC3), p-valor e intervalo al 95 %
coeficientes_robustos <- function(modelo) {
  tabla <- lmtest::coeftest(modelo, vcov. = sandwich::vcovHC(modelo, type = "HC3"))
  margen <- qt(0.975, df.residual(modelo)) * tabla[, 2]
  data.frame(
    termino = rownames(tabla),
    estimacion = tabla[, 1],
    error = tabla[, 2],
    p = tabla[, 4],
    inferior = tabla[, 1] - margen,
    superior = tabla[, 1] + margen,
    row.names = NULL
  )
}

# Gráfico de coeficientes de un modelo
grafico_coeficientes <- function(modelo, titulo = "") {
  tabla <- coeficientes_robustos(modelo)
  tabla <- tabla[tabla$termino != "(Intercept)", ]

  ggplot2::ggplot(tabla, ggplot2::aes(estimacion, termino)) +
    ggplot2::geom_vline(xintercept = 0, linetype = "dashed", colour = "grey50") +
    ggplot2::geom_pointrange(ggplot2::aes(xmin = inferior, xmax = superior)) +
    ggplot2::labs(title = titulo, x = "Coeficiente (IC 95 %, HC3)", y = NULL) +
    ggplot2::theme_minimal(base_size = 12)
}

# Gráfico de la media de una variable según los valores de otra
grafico_medias <- function(datos, grupo, variable, titulo = "") {
  comprobar_columnas(datos, c(grupo, variable))
  completos <- datos[complete.cases(datos[c(grupo, variable)]), ]
  medias <- aggregate(completos[variable], completos[grupo], mean)

  ggplot2::ggplot(medias, ggplot2::aes(.data[[grupo]], .data[[variable]])) +
    ggplot2::geom_col(fill = "#4C72B0") +
    ggplot2::labs(title = titulo, x = grupo, y = paste("Media de", variable)) +
    ggplot2::theme_minimal(base_size = 12)
}

# Mensaje claro cuando una columna no existe
comprobar_columnas <- function(datos, columnas) {
  faltan <- setdiff(columnas, names(datos))
  if (length(faltan) > 0) {
    stop("No existen las columnas: ", paste(faltan, collapse = ", "))
  }
}
