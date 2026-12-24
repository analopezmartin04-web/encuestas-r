# Herramientas en R para analizar encuestas

Funciones para pasar de los microdatos de una encuesta a modelos y gráficos.
Pensadas para los estudios del CIS, aunque casi todas sirven para cualquier
`data.frame` con una fila por persona.

| Función | Para qué sirve |
|---|---|
| `leer_cis()` | Leer el CSV del CIS con nombres de columna cortos |
| `marcar_perdidos()` | Convertir NS/NC en valores perdidos |
| `crear_indice()` | Resumir varias preguntas en un índice |
| `fiabilidad()` | Calcular el alfa de Cronbach |
| `modelos_por_bloques()` | Estimar regresiones lineales añadiendo variables |
| `comparar_modelos()` | Comparar N, R² ajustado y AIC |
| `coeficientes_robustos()` | Coeficientes con errores HC3 |
| `grafico_coeficientes()`, `grafico_medias()` | Gráficos con `ggplot2` |

## Instalación

```r
install.packages(c("ggplot2", "psych", "lmtest", "sandwich"))
```

## Uso

```r
source("R/funciones.R", encoding = "UTF-8")

datos <- leer_cis("datos/mi_estudio.csv")
datos <- marcar_perdidos(datos, c("P1", "P2", "P3"), c(98, 99))
datos$indice <- crear_indice(datos, c("P1", "P2", "P3"), minimo = 2)

modelos <- modelos_por_bloques(datos, "indice", list(c("SEXO", "EDAD"), "ESCIDEOL"))
comparar_modelos(modelos)
grafico_coeficientes(modelos[[2]])
```

`P1`, `P2` y `P3` son nombres de ejemplo: cada estudio tiene los suyos.
Recuerda limpiar también las variables explicativas antes de modelar.

## Ejemplo completo

[`ejemplos/confianza_institucional.R`](ejemplos/confianza_institucional.R):
confianza institucional e ideología (CIS, estudio 3570).

![Confianza político-representativa según ideología](figuras/medias_conf_politica.png)

El ejemplo parte de un trabajo del Máster en Ciencia de Datos aplicada a las
Ciencias Sociales (Universidad de Granada). Código de Ana López Martín,
elaborado con ayuda de IA.

## Limitaciones

Regresión lineal y análisis descriptivo. No aplica la ponderación de la
encuesta. El ejemplo se ha probado con el estudio 3570.
