# Pruebas con datos inventados (no hace falta descargar nada)
source("R/funciones.R", encoding = "UTF-8")

d <- data.frame(a = c(1, 99, 3), b = c(3, 99, NA))
d <- marcar_perdidos(d, c("a", "b"), 99)
stopifnot(is.na(d$a[2]), is.na(d$b[2]))
stopifnot(identical(crear_indice(d, c("a", "b"), minimo = 2), c(2, NA, NA)))

set.seed(1)
e <- data.frame(y = rnorm(50), x = rnorm(50), z = rnorm(50))
m <- modelos_por_bloques(e, "y", list("x", "z"))
stopifnot(length(m) == 2, nrow(comparar_modelos(m)) == 2)
stopifnot(nrow(coeficientes_robustos(m[[2]])) == 3)

cat("Todas las pruebas superadas\n")
