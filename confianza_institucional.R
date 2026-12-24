# Ejemplo: confianza institucional en España (CIS, estudio 3570)
# Ejecutar desde la carpeta principal del proyecto.

library(ggplot2)
source("R/funciones.R", encoding = "UTF-8")

datos <- leer_cis("datos/3570_num.csv")

politica <- c("P10GR_2", "P10GR_3", "P10GR_5")  # Gobierno, Parlamento, partidos
estatal  <- c("P10GR_4", "P10GR_6", "P10GR_7")  # T. Constitucional, tribunales, FF. AA.

# 1. Limpiar
datos <- marcar_perdidos(datos, c(politica, estatal, "ESCIDEOL"), c(98, 99))
datos <- marcar_perdidos(datos, "INGRESHOG", c(8, 9))
datos <- marcar_perdidos(datos, "EDAD", 999)

datos$sexo <- factor(datos$SEXO, levels = 1:2, labels = c("Hombre", "Mujer"))
datos$edad <- datos$EDAD
datos$ideologia <- datos$ESCIDEOL
# En el cuestionario 1 es el tramo más alto: se invierte el orden
datos$ingresos <- factor(
  7 - datos$INGRESHOG, levels = 1:6,
  labels = c("Más bajos", "Bajos", "Medio-bajos",
             "Medio-altos", "Altos", "Más altos")
)
datos$estudios <- cut(
  replace(datos$NIVELESTENTREV, datos$NIVELESTENTREV > 15, NA),
  breaks = c(0, 1, 2, 7, 12, 15),
  labels = c("Sin estudios", "Primarios", "Secundarios y FP",
             "Universitarios", "Posgrado")
)

# 2. Índices y fiabilidad
datos$conf_politica <- crear_indice(datos, politica, minimo = 2)
datos$conf_estatal  <- crear_indice(datos, estatal, minimo = 2)

cat("Alfa político-representativa:", round(fiabilidad(datos, politica), 2), "\n")
cat("Alfa institucional-estatal:", round(fiabilidad(datos, estatal), 2), "\n")

# 3. Modelos por bloques
bloques <- list(c("sexo", "edad", "estudios", "ingresos"), "ideologia")

dir.create("figuras", showWarnings = FALSE)

for (respuesta in c("conf_politica", "conf_estatal")) {
  modelos <- modelos_por_bloques(datos, respuesta, bloques)

  cat("\n=====", respuesta, "=====\n")
  print(comparar_modelos(modelos))
  print(coeficientes_robustos(modelos[[2]]), digits = 3)

  ggsave(paste0("figuras/coeficientes_", respuesta, ".png"),
         grafico_coeficientes(modelos[[2]], paste("Modelo:", respuesta)),
         width = 8, height = 5, dpi = 150, bg = "white")

  ggsave(paste0("figuras/medias_", respuesta, ".png"),
         grafico_medias(datos, "ideologia", respuesta,
                        "Media según ideología (1 = izquierda, 10 = derecha)") +
           scale_x_continuous(breaks = 1:10),
         width = 8, height = 5, dpi = 150, bg = "white")
}
