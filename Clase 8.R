# ==========================================================================
# Introducción a R - tidyr: pivot_longer y pivot_wider
# ==========================================================================
# Autor: Dr. José Juan Torres Martínez
# Docente de Ciencias Químicas
# Universidad Autónoma de San Luis Potosí (UASLP)
# México
#
# Material académico para estudiantes
# Serie "Introducción a R — Lección 08"
#
# Descripción: cómo cambiar la forma de una tabla con el paquete tidyr:
# pasar de formato ancho a formato largo con pivot_longer() y de
# formato largo a formato ancho con pivot_wider(). En el formato
# ancho cada variable medida ocupa una columna; en el formato largo
# todas las mediciones van en una sola columna y otra columna dice a
# qué variable pertenece cada valor. Se trabaja con el seguimiento de
# un reactor de tratamiento de agua residual durante 5 días: cada día
# se midieron la DQO, el nitrógeno amoniacal y el fósforo total, los
# tres en mg/L. Primero se pasa la tabla a formato largo; después se
# vuelve al formato ancho para comprobar que no se pierde nada; luego
# se calcula, en formato largo, el porcentaje de remoción de cada
# parámetro respecto al día 1; después se arma la tabla de remoción
# en formato ancho para el informe; y al final se grafica la remoción
# de los tres parámetros a lo largo de los 5 días. Todos los valores
# que se calculan en este script se derivan de las mediciones del
# archivo.
#
# Archivos que usa esta clase:
#   datos_clase_08.csv - 5 días de tratamiento con la DQO en mg/L,
#                        el nitrógeno amoniacal en mg/L y el fósforo
#                        total en mg/L
#
# Archivos que crea esta clase al correrla:
#   resultados_clase_08.csv       - remoción en % de cada parámetro
#                                   por día, en formato ancho
#   grafico_clase_08_remocion.png - remoción en % de los tres
#                                   parámetros frente al día de
#                                   tratamiento
# ==========================================================================

# La configuración regional C.UTF-8 hace que los acentos se lean y se
# escriban bien en cualquier sistema. Si el sistema no la tiene, el
# intento se ignora sin detener el script.
suppressWarnings(try(Sys.setlocale("LC_ALL", "C.UTF-8"), silent = TRUE))

# tidyr es el paquete de tidyverse para cambiar la forma de las
# tablas. dplyr ya se usó en la Clase 7 para filtrar, resumir y
# encadenar pasos con la tubería %>%, y ggplot2 dibuja los gráficos.
library(tidyr)
library(dplyr)
library(ggplot2)


# --------------------------------------------------------------------------
# 0. Leer los datos: 5 días de tratamiento en formato ancho
# --------------------------------------------------------------------------
# Las mediciones de los 5 días están en datos_clase_08.csv. Cada fila
# es un día de tratamiento y cada columna es un parámetro medido:
#   dia            : día de tratamiento (1 a 5)
#   dqo_mg_l       : demanda química de oxígeno, en mg/L
#   nitrogeno_mg_l : nitrógeno amoniacal, en mg/L
#   fosforo_mg_l   : fósforo total, en mg/L
# Esta es la forma ancha: cada variable medida tiene su propia
# columna. Es la forma en que suelen anotarse los datos en la libreta
# del laboratorio y en una hoja de cálculo. La forma larga, en cambio,
# pone todas las mediciones en una sola columna y añade otra columna
# que dice a qué variable pertenece cada valor. Muchas funciones de R,
# como ggplot2 para graficar varias series juntas o group_by() para
# resumir por grupos, trabajan mejor con la forma larga.
muestras <- read.csv("datos_clase_08.csv",
                     header = TRUE,
                     sep = ",",
                     dec = ".",
                     stringsAsFactors = FALSE)
str(muestras)
print(muestras)

# dim() dice cuántas filas y columnas tiene el data frame: 5 filas
# (un día por fila) y 4 columnas (el día y los tres parámetros).
print(dim(muestras))


# --------------------------------------------------------------------------
# 1. pivot_longer(): de formato ancho a formato largo
# --------------------------------------------------------------------------
# pivot_longer() toma varias columnas y las apila en dos columnas
# nuevas: una con los nombres de las columnas originales y otra con
# sus valores. Sus argumentos son:
#   cols      : las columnas que se apilan (las que dejan de ser
#               columnas y pasan a ser valores)
#   names_to  : el nombre de la columna nueva que guarda los nombres
#               de las columnas apiladas
#   values_to : el nombre de la columna nueva que guarda los valores
# Aquí se apilan las tres columnas de parámetros: la columna nueva
# "parametro" guarda el nombre del parámetro (dqo_mg_l,
# nitrogeno_mg_l o fosforo_mg_l) y la columna nueva "concentracion"
# guarda su valor en mg/L. La columna dia no se apila: se repite en
# cada fila para indicar a qué día pertenece cada medición.
datos_largos <- pivot_longer(muestras,
                             cols = c(dqo_mg_l, nitrogeno_mg_l,
                                      fosforo_mg_l),
                             names_to = "parametro",
                             values_to = "concentracion")
print(datos_largos)

# La tabla larga tiene 15 filas (5 días por 3 parámetros) y 3
# columnas (dia, parametro y concentracion). Cada fila es ahora una
# sola medición: un parámetro en un día. La DQO del día 1, 240 mg/L,
# es la primera fila; el fósforo total del día 5, 3.8 mg/L, es la
# última.
print(dim(datos_largos))

# Las columnas que se apilan también se pueden indicar con el signo
# menos: cols = -dia significa "todas las columnas menos dia". El
# resultado es el mismo que con la lista de los tres nombres.
datos_largos_otra_forma <- pivot_longer(muestras,
                                        cols = -dia,
                                        names_to = "parametro",
                                        values_to = "concentracion")
print(all.equal(datos_largos, datos_largos_otra_forma))


# --------------------------------------------------------------------------
# 2. pivot_wider(): de formato largo a formato ancho
# --------------------------------------------------------------------------
# pivot_wider() hace lo contrario que pivot_longer(): toma una
# columna con nombres y otra con valores, y crea una columna nueva
# por cada nombre. Sus argumentos son:
#   names_from  : la columna cuyos valores se convierten en nombres
#                 de columnas nuevas
#   values_from : la columna cuyos valores llenan esas columnas
# Las demás columnas, aquí solo dia, se quedan como están y sirven
# para identificar cada fila.
datos_ancho <- pivot_wider(datos_largos,
                           names_from = parametro,
                           values_from = concentracion)
print(datos_ancho)

# La tabla vuelve a tener 5 filas y 4 columnas, con los mismos
# valores que la tabla original. all.equal() compara las dos tablas
# y devuelve TRUE cuando son iguales: el cambio de forma no perdió
# ni alteró ningún dato. La tabla se convierte a data frame con
# as.data.frame() antes de comparar porque pivot_wider() devuelve
# una tibble y la tabla original es un data frame.
datos_ancho <- as.data.frame(datos_ancho)
print(all.equal(muestras, datos_ancho))


# --------------------------------------------------------------------------
# 3. Calcular la remoción de cada parámetro con el formato largo
# --------------------------------------------------------------------------
# Los nombres de los parámetros en la tabla larga son los nombres de
# las columnas originales. Se cambian por nombres legibles con
# case_when() (Clase 7): la primera condición verdadera decide el
# nombre nuevo.
datos_largos <- mutate(datos_largos,
                       parametro = case_when(
                         parametro == "dqo_mg_l" ~ "DQO",
                         parametro == "nitrogeno_mg_l" ~ "Nitrógeno amoniacal",
                         parametro == "fosforo_mg_l" ~ "Fósforo total"
                       ))
print(unique(datos_largos$parametro))

# La remoción de un parámetro en un día es el porcentaje de su
# concentración inicial que ya se eliminó: 100 * (inicial - actual)
# / inicial. El día 1 la remoción es 0 % para los tres parámetros,
# porque la concentración actual es la inicial. Como la tabla está
# en formato largo, el cálculo se hace para los tres parámetros a la
# vez: group_by(parametro) agrupa por parámetro y first() toma el
# primer valor del grupo, que es la concentración del día 1 porque
# la tabla se ordenó por día con arrange(). Sin el formato largo
# habría que repetir la misma cuenta tres veces, una por columna.
datos_largos <- datos_largos %>%
  arrange(parametro, dia) %>%
  group_by(parametro) %>%
  mutate(remocion = 100 * (first(concentracion) - concentracion) /
           first(concentracion)) %>%
  ungroup()
print(datos_largos)

# La remoción crece día a día en los tres parámetros. El día 2 ya se
# removió 17.5 % de la DQO, 17.1 % del nitrógeno amoniacal y 14.7 %
# del fósforo total; el día 3, 36.7 %, 36.8 % y 32.6 %; el día 4,
# 50.8 %, 51.3 % y 47.4 %; y el día 5, 64.2 %, 65.8 % y 60.0 %.

# La remoción final de cada parámetro es su remoción en el último
# día, el día 5. El nitrógeno amoniacal termina con la remoción más
# alta, 65.8 %, seguido de la DQO con 64.2 % y del fósforo total con
# 60.0 %.
remocion_final <- datos_largos %>%
  filter(dia == max(dia)) %>%
  select(parametro, remocion)
print(remocion_final)


# --------------------------------------------------------------------------
# 4. pivot_wider() otra vez: la tabla de remoción para el informe
# --------------------------------------------------------------------------
# Para el informe conviene la forma ancha: una fila por día y una
# columna por parámetro. Se eligen solo las tres columnas que hacen
# falta (dia, parametro y remocion) y se ensancha con pivot_wider().
# La columna dia identifica cada fila, los valores de parametro se
# convierten en columnas y los valores de remocion las llenan.
remocion_ancha <- datos_largos %>%
  select(dia, parametro, remocion) %>%
  pivot_wider(names_from = parametro,
              values_from = remocion)
print(remocion_ancha)


# --------------------------------------------------------------------------
# 5. Guardar la tabla de remoción en un archivo CSV
# --------------------------------------------------------------------------
# write.csv() guarda la tabla de remoción en formato ancho en un
# archivo CSV, con una fila por día y sin números de fila. Ese
# archivo es el que se entrega con el informe del tratamiento.
write.csv(remocion_ancha, "resultados_clase_08.csv",
          row.names = FALSE)


# --------------------------------------------------------------------------
# 6. Gráfico: la remoción de los tres parámetros frente al día
# --------------------------------------------------------------------------
# tema_publicacion es el tema que se aplica a los gráficos de esta
# serie: marco completo en negro, cuadrícula mayor punteada y suave,
# sin cuadrícula menor, título y subtítulo centrados y en negrita el
# título, títulos de ejes en negrita, márgenes balanceados y fondo
# blanco. Se define una vez y se suma al gráfico con +. La leyenda
# va arriba porque identifica las tres líneas por su color.
tema_publicacion <- function() {
  theme_bw(base_size = 12) +
    theme(
      plot.title = element_text(face = "bold", hjust = 0.5),
      plot.subtitle = element_text(color = "#4A4A4A", hjust = 0.5),
      plot.title.position = "plot",
      panel.border = element_rect(color = "#1A1A1A", fill = NA,
                                  linewidth = 0.9),
      panel.grid.major = element_line(color = "gray84",
                                      linetype = "dotted",
                                      linewidth = 0.45),
      panel.grid.minor = element_blank(),
      axis.title = element_text(face = "bold", color = "#1A1A1A"),
      plot.margin = margin(14, 18, 12, 14),
      plot.background = element_rect(fill = "white", color = NA),
      panel.background = element_rect(fill = "white", color = NA),
      legend.position = "top",
      legend.title = element_text(face = "bold", color = "#1A1A1A")
    )
}

# Los parámetros se convierten en factor con los niveles en el orden
# de su remoción final, de mayor a menor: nitrógeno amoniacal,
# DQO y fósforo total. Ese orden es el que sigue la leyenda.
orden_parametros <- c("Nitrógeno amoniacal", "DQO", "Fósforo total")
datos_largos$parametro <- factor(datos_largos$parametro,
                                 levels = orden_parametros)

# La etiqueta de cada entrada de la leyenda es el nombre del
# parámetro seguido de su remoción final entre paréntesis. Las
# etiquetas se arman desde los datos: se reordena la tabla de la
# remoción final en el orden de la leyenda con match() y se pega el
# valor con un decimal y el signo de porcentaje.
remocion_final <- remocion_final[match(orden_parametros,
                                       remocion_final$parametro), ]
etiquetas_leyenda <- paste0(remocion_final$parametro, " (",
                            sprintf("%.1f", remocion_final$remocion),
                            "%)")
print(etiquetas_leyenda)

# El límite superior del eje vertical se calcula desde los datos:
# la remoción máxima más 10 puntos porcentuales de espacio. El eje
# empieza en 0 porque la remoción del día 1 es 0 %.
limite_y <- max(datos_largos$remocion) + 10

# Cada línea es un parámetro y cada punto es la remoción de un día.
# El color distingue los parámetros: el nitrógeno amoniacal en
# magenta, la DQO en púrpura y el fósforo total en verde. Los puntos
# llevan contorno negro. La leyenda muestra el color de cada línea
# junto con su remoción final, así que la guía del color no se
# dibuja dos veces.
colores_parametro <- c("Nitrógeno amoniacal" = "#FF1493",
                       "DQO" = "#8E7CC3",
                       "Fósforo total" = "#90EE90")

grafico <- ggplot(datos_largos,
                  aes(x = dia, y = remocion, color = parametro,
                      fill = parametro, group = parametro)) +
  geom_line(linewidth = 0.9) +
  geom_point(shape = 21, size = 3, color = "#1A1A1A") +
  scale_color_manual(values = colores_parametro,
                     labels = etiquetas_leyenda) +
  scale_fill_manual(values = colores_parametro,
                    labels = etiquetas_leyenda) +
  scale_x_continuous(breaks = 1:5) +
  scale_y_continuous(limits = c(0, limite_y),
                     breaks = seq(0, 70, by = 10),
                     expand = expansion(mult = c(0, 0.02))) +
  labs(title = "Remoción de contaminantes durante el tratamiento",
       subtitle = "Porcentaje removido respecto al día 1; tres parámetros en mg/L",
       x = "Día de tratamiento",
       y = "Remoción (%)",
       color = "Parámetro (remoción al día 5)",
       fill = "Parámetro (remoción al día 5)",
       caption = expression(italic("n") == 5 ~ "días de muestreo")) +
  guides(color = "none") +
  tema_publicacion()

print(grafico)

# ggsave() guarda el gráfico como imagen PNG, a 300 dpi.
ggsave("grafico_clase_08_remocion.png", plot = grafico,
       width = 8, height = 5, dpi = 300, bg = "white")

# Interpretación:
# El gráfico muestra la remoción de tres contaminantes del agua
# residual durante 5 días de tratamiento en un reactor: cada línea
# es un parámetro y cada punto es la remoción medida en un día.
# El eje horizontal (x) es el día de tratamiento, del 1 al 5. El
# eje vertical (y) es la remoción, en porcentaje (%), de 0 a 75.8 %.
# La remoción es una cantidad adimensional, sin unidades, porque es
# el cociente entre dos concentraciones medidas en las mismas
# unidades (mg/L) multiplicado por 100. El color distingue los
# parámetros: magenta para el nitrógeno amoniacal, púrpura para la
# DQO y verde para el fósforo total; la leyenda indica además la
# remoción final de cada uno al día 5.
# Las tres líneas suben de forma parecida y sin saltos: la remoción
# crece todos los días, lo que indica que el tratamiento sigue
# eliminando contaminantes durante los 5 días. Al día 5 el
# nitrógeno amoniacal llega a 65.8 %, la DQO a 64.2 % y el fósforo
# total a 60.0 %: en 5 días el reactor elimina alrededor de dos
# terceras partes de cada contaminante. El fósforo total queda un
# poco por debajo de los otros dos desde el día 2, cuando su
# remoción es 14.7 % frente a 17.5 % de la DQO y 17.1 % del
# nitrógeno amoniacal, y esa diferencia se mantiene hasta el final.


# --------------------------------------------------------------------------
# 7. Qué aprendimos
# --------------------------------------------------------------------------
# - En el formato ancho cada variable medida ocupa una columna; en el
#   formato largo todas las mediciones van en una sola columna y otra
#   columna dice a qué variable pertenece cada valor.
# - pivot_longer() pasa de formato ancho a formato largo: con cols se
#   eligen las columnas que se apilan, con names_to se nombra la
#   columna que guarda sus nombres y con values_to la que guarda sus
#   valores. Con cols = -dia se apilan todas las columnas menos dia.
# - pivot_wider() pasa de formato largo a formato ancho: con
#   names_from se elige la columna cuyos valores se convierten en
#   columnas nuevas y con values_from la columna que las llena.
# - Cambiar de forma no pierde datos: al ensanchar la tabla larga se
#   recupera la tabla original, y all.equal() lo comprueba
#   devolviendo TRUE.
# - El formato largo permite calcular lo mismo para varias variables
#   a la vez: con group_by() y first() se calcula la remoción de los
#   tres parámetros en un solo paso, sin repetir la cuenta por
#   columna.
# - La remoción en % es adimensional: es el cociente entre dos
#   concentraciones en las mismas unidades, multiplicado por 100.
# - Las etiquetas de la leyenda también se calculan desde los datos:
#   con match() se ordenan los valores finales y con paste0() y
#   sprintf() se arman las etiquetas con el valor y el signo %.
# - Cada resultado de esta clase se derivó de las mediciones del
#   archivo CSV: nada se escribió a mano como valor final.
