# ==========================================================================
# Introducción a R - Control de flujo (if, for)
# ==========================================================================
# Autor: Dr. José Juan Torres Martínez
# Docente de Ciencias Químicas
# Universidad Autónoma de San Luis Potosí (UASLP)
# México
#
# Material académico para estudiantes
# Serie "Introducción a R — Lección 06"
#
# Descripción: cómo tomar decisiones en R con if, else if y else, cómo
# aplicar una decisión a todo un vector con ifelse(), y cómo repetir un
# cálculo con for, con contadores, acumuladores, break y next. Se trabaja
# con el control de calidad de 12 muestras de agua residual tratada:
# primero se clasifica una muestra según su DQO frente al límite de
# referencia del laboratorio; después se clasifica cada muestra en
# categorías de calidad y de pH; luego se recorren todas las muestras
# con un bucle for para contar cuántas cumplen el límite; se calcula la
# media de la DQO y de la turbidez sumando a mano dentro de un bucle;
# se busca la primera muestra que no cumple y se salta la muestra sin
# medición de turbidez; y al final se combinan los dos criterios (DQO
# y pH) en una tabla de resultados y se grafica la DQO de cada muestra
# frente al límite. Todos los valores que se calculan en este script se
# derivan de las mediciones del archivo.
#
# Archivos que usa esta clase:
#   datos_clase_06.csv - 12 muestras de agua tratada con su DQO en
#                        mg/L, su pH y su turbidez en NTU; la muestra
#                        M6 no tiene medición de turbidez
#
# Archivos que crea esta clase al correrla:
#   resultados_clase_06.csv     - clasificación de cada muestra según
#                                 su DQO y su pH
#   grafico_clase_06_dqo.png    - DQO de cada muestra frente al límite
#                                 de referencia
# ==========================================================================


# --------------------------------------------------------------------------
# 1. Decidir con if: una muestra frente al límite
# --------------------------------------------------------------------------
# if ejecuta un bloque de código solo cuando la condición entre
# paréntesis es verdadera (TRUE). La condición se escribe con un
# operador de comparación: == (igual), != (distinto), < (menor),
# <= (menor o igual), > (mayor), >= (mayor o igual).
#
# El laboratorio usa como límite de referencia para la descarga una
# DQO de 100 mg/L: una muestra cumple cuando su DQO es menor o igual
# que 100 mg/L.
limite_dqo <- 100

# La muestra M1 tiene una DQO de 48 mg/L. Como 48 es menor o igual que
# 100, la condición es verdadera y se imprime el mensaje.
dqo_m1 <- 48
if (dqo_m1 <= limite_dqo) {
  print("La muestra M1 cumple el límite de DQO")
}

# La muestra M7 tiene una DQO de 118 mg/L. Como 118 no es menor o
# igual que 100, la condición es falsa y el bloque no se ejecuta: no
# se imprime nada.
dqo_m7 <- 118
if (dqo_m7 <= limite_dqo) {
  print("La muestra M7 cumple el límite de DQO")
}

# Con else se indica qué hacer cuando la condición es falsa: el
# bloque de else se ejecuta solo en ese caso.
if (dqo_m7 <= limite_dqo) {
  print("La muestra M7 cumple el límite de DQO")
} else {
  print("La muestra M7 no cumple el límite de DQO")
}

# La llave de cierre del if y la palabra else van en la misma línea:
# "} else {". Si else queda en otra línea, R cree que la instrucción
# terminó y da un error.


# --------------------------------------------------------------------------
# 2. Varias opciones con else if: categorías de calidad y de pH
# --------------------------------------------------------------------------
# Cuando hay más de dos opciones se encadenan varios else if: R
# comprueba las condiciones en orden y ejecuta el bloque de la primera
# que sea verdadera; si ninguna lo es, ejecuta el else final.
#
# La calidad del agua según su DQO se clasifica en tres categorías:
# buena cuando la DQO es de 50 mg/L o menos, aceptable cuando está
# entre 51 y 100 mg/L, y no cumple cuando pasa de 100 mg/L.
clasificar_dqo <- function(dqo) {
  if (dqo <= 50) {
    return("buena")
  } else if (dqo <= 100) {
    return("aceptable")
  } else {
    return("no cumple")
  }
}

# La muestra M1 (48 mg/L) es buena, la M4 (89 mg/L) es aceptable y la
# M7 (118 mg/L) no cumple.
print(clasificar_dqo(48))
print(clasificar_dqo(89))
print(clasificar_dqo(118))

# El pH también se clasifica en tres categorías: ácido cuando es
# menor que 6, neutro cuando está entre 6 y 9, y alcalino cuando es
# mayor que 9. Para pedir dos condiciones a la vez se usa el operador
# & (y lógico): ambas tienen que ser verdaderas.
clasificar_ph <- function(ph) {
  if (ph < 6) {
    return("ácido")
  } else if (ph >= 6 & ph <= 9) {
    return("neutro")
  } else {
    return("alcalino")
  }
}

# La muestra M9 tiene pH 6.2, así que es neutra; la M10 tiene pH 9.4,
# así que es alcalina.
print(clasificar_ph(6.2))
print(clasificar_ph(9.4))

# El orden de las condiciones importa: R se queda con la primera que
# sea verdadera. Si la condición "dqo <= 100" se escribiera antes que
# "dqo <= 50", una DQO de 48 caería en el primer bloque y nunca se
# clasificaría como buena. Las condiciones se escriben de la más
# restrictiva a la menos restrictiva.


# --------------------------------------------------------------------------
# 3. ifelse(): la misma decisión para todo un vector
# --------------------------------------------------------------------------
# if solo trabaja con una condición, un valor TRUE o FALSE. Para
# aplicar una decisión a cada elemento de un vector se usa ifelse():
# recibe la condición, el valor cuando es verdadera y el valor cuando
# es falsa, y devuelve un vector con un resultado por elemento.
#
# Las mediciones de las 12 muestras están en datos_clase_06.csv. Cada
# fila es una muestra: su clave, su DQO en mg/L, su pH y su turbidez
# en NTU. La muestra M6 no tiene medición de turbidez. Las columnas
# son:
#   muestra      : clave de la muestra (M1 a M12)
#   dqo_mg_l     : demanda química de oxígeno, en mg/L
#   ph           : pH de la muestra (adimensional)
#   turbidez_ntu : turbidez, en unidades nefelométricas (NTU)
muestras <- read.csv("datos_clase_06.csv",
                     header = TRUE,
                     sep = ",",
                     dec = ".",
                     stringsAsFactors = FALSE)
str(muestras)
print(muestras)

# ifelse() clasifica las 12 muestras de una sola vez: "cumple" cuando
# la DQO es menor o igual que el límite y "no cumple" cuando es mayor.
# El resultado se guarda en una columna nueva del data frame.
muestras$cumple_dqo <- ifelse(muestras$dqo_mg_l <= limite_dqo,
                              "cumple", "no cumple")
print(muestras[, c("muestra", "dqo_mg_l", "cumple_dqo")])

# table() cuenta cuántas veces aparece cada valor: 8 muestras cumplen
# el límite y 4 no lo cumplen.
print(table(muestras$cumple_dqo))

# Para clasificar en tres categorías con ifelse() se anidan dos
# llamadas: la primera separa la calidad buena y la segunda distingue
# entre aceptable y no cumple dentro del resto.
muestras$calidad <- ifelse(muestras$dqo_mg_l <= 50, "buena",
                           ifelse(muestras$dqo_mg_l <= 100,
                                  "aceptable", "no cumple"))
print(table(muestras$calidad))


# --------------------------------------------------------------------------
# 4. Repetir con for: recorrer las muestras y contar
# --------------------------------------------------------------------------
# Un bucle for repite un bloque de código una vez por cada elemento de
# un vector o una secuencia. La variable del bucle toma un valor
# distinto en cada vuelta y el bloque usa ese valor.
#
# Con seq_len(nrow(muestras)) se recorre cada fila del data frame por
# su número: en la primera vuelta i vale 1, en la segunda 2, y así
# hasta 12. muestras$dqo_mg_l[i] es la DQO de la fila i.
# El contador empieza en cero y suma 1 cada vez que una muestra
# cumple el límite.
contador_cumple <- 0
for (i in seq_len(nrow(muestras))) {
  if (muestras$dqo_mg_l[i] <= limite_dqo) {
    contador_cumple <- contador_cumple + 1
  }
}
print(contador_cumple)

# El mismo bucle puede hacer más de una cosa por vuelta: aquí imprime
# la clasificación de cada muestra con cat(), que une texto y valores
# en una sola línea. paste() une la clave de la muestra con su
# clasificación.
for (i in seq_len(nrow(muestras))) {
  if (muestras$dqo_mg_l[i] <= limite_dqo) {
    cat(muestras$muestra[i], ": cumple\n")
  } else {
    cat(muestras$muestra[i], ": no cumple\n")
  }
}

# El bucle también puede recorrer directamente los valores de un
# vector, sin usar números de fila. Aquí recorre la columna de pH y
# cuenta cuántas muestras son alcalinas, es decir, con pH mayor que 9.
contador_alcalinas <- 0
for (valor_ph in muestras$ph) {
  if (valor_ph > 9) {
    contador_alcalinas <- contador_alcalinas + 1
  }
}
print(contador_alcalinas)


# --------------------------------------------------------------------------
# 5. Acumuladores, break y next
# --------------------------------------------------------------------------
# Un acumulador es una variable que empieza en un valor inicial y se
# va actualizando dentro del bucle. Para calcular la media de la DQO
# a mano, se suman todas las DQO en el acumulador y al final se divide
# entre el número de muestras. La media calculada así coincide con la
# que da mean().
suma_dqo <- 0
for (dqo in muestras$dqo_mg_l) {
  suma_dqo <- suma_dqo + dqo
}
media_dqo <- suma_dqo / nrow(muestras)
print(media_dqo)
print(mean(muestras$dqo_mg_l))

# break detiene el bucle en cuanto se ejecuta: aquí se busca la
# primera muestra que no cumple el límite y se guarda su clave. En
# cuanto aparece, el bucle se detiene y ya no revisa las demás.
primera_no_cumple <- NA
for (i in seq_len(nrow(muestras))) {
  if (muestras$dqo_mg_l[i] > limite_dqo) {
    primera_no_cumple <- muestras$muestra[i]
    break
  }
}
print(primera_no_cumple)

# next salta a la vuelta siguiente sin ejecutar el resto del bloque:
# sirve para saltar los datos que faltan. La muestra M6 no tiene
# medición de turbidez, así que su valor es NA (no disponible). Al
# calcular la media de la turbidez a mano, las vueltas con NA se
# saltan con next y no se cuentan.
suma_turbidez <- 0
contador_turbidez <- 0
for (turbidez in muestras$turbidez_ntu) {
  if (is.na(turbidez)) {
    next
  }
  suma_turbidez <- suma_turbidez + turbidez
  contador_turbidez <- contador_turbidez + 1
}
media_turbidez <- suma_turbidez / contador_turbidez
print(media_turbidez)
print(mean(muestras$turbidez_ntu, na.rm = TRUE))

# is.na() pregunta si un valor es NA y devuelve TRUE o FALSE. La
# función mean() con na.rm = TRUE hace lo mismo que el bucle con
# next: ignora los valores NA antes de calcular la media.


# --------------------------------------------------------------------------
# 6. Combinar los dos criterios y guardar los resultados
# --------------------------------------------------------------------------
# Un bucle for puede contener otro bucle for: el bucle de dentro se
# repite completo por cada vuelta del bucle de fuera. Aquí el bucle de
# fuera recorre las muestras y el de dentro recorre los dos criterios
# de control, "DQO" y "pH", para revisar cada muestra contra cada
# criterio.
criterios <- c("DQO", "pH")

# La tabla de resultados se construye vuelta a vuelta: en cada vuelta
# se crea una fila con la muestra, el criterio y si cumple o no, y se
# añade a la tabla con rbind().
resultados <- data.frame(muestra = character(),
                         criterio = character(),
                         cumple = character(),
                         stringsAsFactors = FALSE)
for (i in seq_len(nrow(muestras))) {
  for (criterio in criterios) {
    if (criterio == "DQO") {
      cumple <- muestras$dqo_mg_l[i] <= limite_dqo
    } else {
      cumple <- muestras$ph[i] >= 6 & muestras$ph[i] <= 9
    }
    fila <- data.frame(muestra = muestras$muestra[i],
                       criterio = criterio,
                       cumple = ifelse(cumple, "sí", "no"),
                       stringsAsFactors = FALSE)
    resultados <- rbind(resultados, fila)
  }
}
print(resultados)

# table() con dos columnas cruza los dos criterios: de las 12
# muestras, 11 cumplen el criterio de pH y 1 no, mientras que 8
# cumplen el de DQO y 4 no.
print(table(resultados$criterio, resultados$cumple))

# Una muestra cumple el control completo solo cuando cumple los dos
# criterios a la vez: la condición usa & para pedir ambas cosas.
# El bucle cuenta cuántas muestras cumplen el control completo.
contador_completo <- 0
for (i in seq_len(nrow(muestras))) {
  if (muestras$dqo_mg_l[i] <= limite_dqo &
      muestras$ph[i] >= 6 & muestras$ph[i] <= 9) {
    contador_completo <- contador_completo + 1
  }
}
print(contador_completo)

# write.csv() guarda la tabla de resultados en un archivo CSV para
# entregarla con el informe de control de calidad.
write.csv(resultados, "resultados_clase_06.csv", row.names = FALSE)


# --------------------------------------------------------------------------
# 7. Gráfico: la DQO de cada muestra frente al límite
# --------------------------------------------------------------------------
library(ggplot2)

tema_publicacion <- function(base_size = 12) {
  theme_classic(base_size = base_size) +
    theme(
      plot.title = element_text(face = "bold", size = base_size + 2, hjust = 0.5,
                                color = "#1A1A1A", margin = margin(b = 4)),
      plot.subtitle = element_text(size = base_size - 1.5, hjust = 0.5,
                                   color = "#4A4A4A", margin = margin(b = 10)),
      plot.title.position = "plot",
      axis.title = element_text(face = "bold", size = base_size, color = "#1A1A1A"),
      axis.text = element_text(size = base_size - 1.5, color = "#1A1A1A"),
      axis.line = element_line(color = "#1A1A1A", linewidth = 0.7),
      axis.ticks = element_line(color = "#1A1A1A", linewidth = 0.6),
      panel.grid.major = element_line(color = "gray84", linetype = "dotted", linewidth = 0.45),
      panel.grid.minor = element_blank(),
      legend.position = "top",
      legend.title = element_text(face = "bold", size = base_size - 1, color = "#1A1A1A"),
      legend.text = element_text(size = base_size - 1.5, color = "#1A1A1A"),
      legend.background = element_blank(),
      legend.key = element_blank(),
      plot.background = element_rect(fill = "white", color = NA),
      panel.background = element_rect(fill = "white", color = NA),
      plot.margin = margin(12, 16, 12, 12)
    )
}

# ggplot ordena las etiquetas de texto alfabéticamente, así que M10
# quedaría entre M1 y M2. Para que las muestras salgan en orden, la
# columna se convierte en factor con los niveles en el orden M1 a M12.
muestras$muestra <- factor(muestras$muestra,
                           levels = paste0("M", 1:12))

# Cada punto es una muestra: en el eje horizontal, la clave de la
# muestra; en el vertical, su DQO en mg/L. El color indica si cumple
# el límite de referencia (100 mg/L) o no. La línea horizontal marca
# ese límite.
grafico <- ggplot(muestras,
                  aes(x = muestra, y = dqo_mg_l,
                      fill = cumple_dqo)) +
  geom_hline(yintercept = limite_dqo, linetype = "dashed",
             color = "#FF1493", linewidth = 0.9) +
  geom_point(shape = 21, size = 3.8, color = "#1A1A1A", stroke = 0.85) +
  annotate("text", x = 0.6, y = limite_dqo + 3.8,
           label = "Límite de referencia (100 mg/L)",
           hjust = 0, color = "#FF1493", fontface = "bold", size = 3.4) +
  scale_fill_manual(
    values = c("cumple" = "#90EE90", "no cumple" = "#E63946"),
    labels = c("cumple" = "Cumple", "no cumple" = "No cumple")
  ) +
  scale_y_continuous(expand = expansion(mult = c(0.08, 0.14))) +
  labs(title = "DQO de las muestras de agua tratada",
       subtitle = bquote("Control de calidad frente al límite de descarga (" * italic(n) == .(nrow(muestras)) * ")"),
       x = "Muestra",
       y = "DQO (mg/L)",
       fill = "Clasificación") +
  tema_publicacion()

print(grafico)

# ggsave() guarda el gráfico como imagen PNG, a 300 dpi.
ggsave("grafico_clase_06_dqo.png", plot = grafico,
       width = 7, height = 5, dpi = 300, bg = "white")

# Interpretación:
# El gráfico muestra la DQO de las 12 muestras de agua tratada: cada
# punto es una muestra y la línea punteada marca el límite de
# referencia del laboratorio, 100 mg/L.
# El eje horizontal (x) es la clave de la muestra, de M1 a M12. El eje
# vertical (y) es la DQO, en miligramos por litro (mg/L), de 40 a 120
# mg/L. El color indica si la muestra cumple el límite o no.
# Ocho muestras quedan por debajo de la línea y cuatro por encima:
# M6 (104 mg/L), M7 (118 mg/L), M10 (121 mg/L) y M12 (110 mg/L) no
# cumplen el límite. La muestra con la DQO más alta es M10, con
# 121 mg/L, y la más baja es M1, con 48 mg/L. La media de las 12
# muestras es 88.42 mg/L, por debajo del límite, pero eso no basta:
# las cuatro muestras que lo superan necesitan revisarse antes de la
# descarga, aunque la media del conjunto esté por debajo.


# --------------------------------------------------------------------------
# 8. Qué aprendimos
# --------------------------------------------------------------------------
# - if ejecuta un bloque solo cuando su condición es verdadera; else
#   indica qué hacer cuando la condición es falsa, y else if encadena
#   varias opciones en orden, de la más restrictiva a la menos.
# - Las condiciones se escriben con operadores de comparación (==, !=,
#   <, <=, >, >=) y se combinan con & (y lógico) y | (o lógico).
# - ifelse() aplica una decisión a cada elemento de un vector y
#   devuelve un vector con un resultado por elemento; anidando dos
#   llamadas se clasifica en tres categorías.
# - Un bucle for repite un bloque una vez por cada elemento de un
#   vector o una secuencia: la variable del bucle toma un valor
#   distinto en cada vuelta.
# - Un contador empieza en cero y suma 1 en cada vuelta que cumple una
#   condición; un acumulador empieza en cero y va sumando los valores
#   para calcular, por ejemplo, una media a mano.
# - break detiene el bucle en cuanto se ejecuta y next salta a la
#   vuelta siguiente sin ejecutar el resto del bloque, lo que sirve
#   para saltar valores NA.
# - Un bucle for puede contener otro bucle for: el de dentro se repite
#   completo por cada vuelta del de fuera.
# - Cada resultado de esta clase se derivó de las mediciones del
#   archivo CSV: nada se escribió a mano como valor final.
