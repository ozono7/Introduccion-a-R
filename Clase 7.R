# ==========================================================================
# Introducción a R - dplyr: filter, select, mutate y summarise
# ==========================================================================
# Autor: Dr. José Juan Torres Martínez
# Docente de Ciencias Químicas
# Universidad Autónoma de San Luis Potosí (UASLP)
# México
#
# Material académico para estudiantes
# Serie "Introducción a R — Lección 07"
#
# Descripción: cómo trabajar con un data frame con el paquete dplyr:
# filtrar filas con filter(), elegir columnas con select(), crear
# columnas nuevas con mutate() y resumir datos con summarise() y
# group_by(), encadenando los pasos con el operador tubería %>%.
# Se trabaja con el monitoreo de la calidad del agua en tres sitios
# durante 6 días: un río, una laguna y el efluente tratado de una
# planta. Primero se filtran las muestras que superan un valor de
# referencia; después se eligen solo las columnas que interesan;
# luego se crean columnas nuevas, como la DQO en g/L y el cociente
# entre la DQO y la DBO; después se resume cada sitio con su media,
# su desviación estándar y su número de muestras; y al final se
# grafica la DQO media de cada sitio con sus barras de error. Todos
# los valores que se calculan en este script se derivan de las
# mediciones del archivo.
#
# Archivos que usa esta clase:
#   datos_clase_07.csv - 18 muestras de agua (6 días por sitio) con
#                        su temperatura en grados Celsius, su pH, su
#                        oxígeno disuelto en mg/L, su conductividad
#                        en microS/cm, su DQO en mg/L y su DBO en mg/L
#
# Archivos que crea esta clase al correrla:
#   resultados_clase_07.csv        - resumen por sitio: número de
#                                    muestras, DQO media y desviación
#                                    estándar, oxígeno disuelto medio
#                                    y pH medio
#   grafico_clase_07_dqo_sitios.png - DQO media de cada sitio con sus
#                                    barras de error
# ==========================================================================

# La configuración regional C.UTF-8 hace que los acentos se lean y se
# escriban bien en cualquier sistema. Si el sistema no la tiene, el
# intento se ignora sin detener el script.
suppressWarnings(try(Sys.setlocale("LC_ALL", "C.UTF-8"), silent = TRUE))

# dplyr es el paquete de tidyverse para trabajar con data frames: sus
# funciones se llaman verbos porque cada una hace una acción clara
# (filtrar, elegir, crear, resumir). ggplot2 dibuja los gráficos.
# Al cargar dplyr, R avisa que filter() y lag() de dplyr sustituyen a
# las funciones del mismo nombre del paquete stats: es un aviso
# normal, no un error.
library(dplyr)
library(ggplot2)


# --------------------------------------------------------------------------
# 0. Leer los datos: 18 muestras de agua en tres sitios
# --------------------------------------------------------------------------
# Las mediciones de los 6 días en los tres sitios están en
# datos_clase_07.csv. Cada fila es una muestra de un día en un sitio.
# Las columnas son:
#   sitio                : lugar de muestreo (Río, Laguna o Efluente)
#   dia                  : día de muestreo (1 a 6)
#   temperatura_c        : temperatura del agua, en grados Celsius
#   ph                   : pH del agua (adimensional)
#   oxigeno_mg_l         : oxígeno disuelto, en mg/L
#   conductividad_us_cm  : conductividad eléctrica, en microS/cm
#   dqo_mg_l             : demanda química de oxígeno, en mg/L
#   dbo_mg_l             : demanda bioquímica de oxígeno, en mg/L
muestras <- read.csv("datos_clase_07.csv",
                     header = TRUE,
                     sep = ",",
                     dec = ".",
                     stringsAsFactors = FALSE)
str(muestras)
print(muestras)

# dim() dice cuántas filas y columnas tiene el data frame: 18 filas
# (6 días por 3 sitios) y 8 columnas.
print(dim(muestras))


# --------------------------------------------------------------------------
# 1. filter(): quedarse solo con las filas que cumplen una condición
# --------------------------------------------------------------------------
# filter() recibe un data frame y una condición, y devuelve solo las
# filas donde la condición es verdadera (TRUE). Las demás filas se
# descartan, pero las columnas no cambian. La condición se escribe
# con un operador de comparación: == (igual), != (distinto),
# < (menor), <= (menor o igual), > (mayor), >= (mayor o igual).

# El laboratorio usa como valor de referencia una DQO de 100 mg/L.
# Estas son las muestras que lo superan: las 6 del efluente.
muestras_dqo_alta <- filter(muestras, dqo_mg_l > 100)
print(muestras_dqo_alta)

# nrow() cuenta las filas de un data frame: 6 muestras superan los
# 100 mg/L de DQO.
print(nrow(muestras_dqo_alta))

# Para quedarse con las muestras de un solo sitio se compara la
# columna sitio con el nombre del sitio entre comillas.
muestras_rio <- filter(muestras, sitio == "Río")
print(muestras_rio)

# Las muestras con poco oxígeno disuelto son las que tienen menos de
# 5 mg/L: 5 muestras, todas del efluente.
muestras_poco_oxigeno <- filter(muestras, oxigeno_mg_l < 5)
print(muestras_poco_oxigeno)

# Varias condiciones se combinan con & (y lógico): ambas tienen que
# ser verdaderas. Aquí se piden las muestras de la laguna con pH
# mayor que 8: son 2, las de los días 2 y 4.
muestras_laguna_ph_alto <- filter(muestras, sitio == "Laguna" & ph > 8)
print(muestras_laguna_ph_alto)

# Con | (o lógico) basta con que una de las condiciones sea
# verdadera: las muestras del río o con poco oxígeno disuelto son
# 11, las 6 del río más las 5 del efluente con menos de 5 mg/L.
muestras_rio_o_poco_oxigeno <- filter(muestras,
                                      sitio == "Río" |
                                        oxigeno_mg_l < 5)
print(nrow(muestras_rio_o_poco_oxigeno))

# Con %in% se filtra por varios valores a la vez: las muestras del
# río o de la laguna son 12, 6 de cada sitio.
muestras_rio_laguna <- filter(muestras,
                              sitio %in% c("Río", "Laguna"))
print(nrow(muestras_rio_laguna))

# filter() con varias condiciones separadas por comas equivale a
# unirlas con &: estas son las muestras del efluente con DQO mayor
# que 120 mg/L, 3 muestras.
muestras_efluente_dqo_muy_alta <- filter(muestras,
                                         sitio == "Efluente",
                                         dqo_mg_l > 120)
print(muestras_efluente_dqo_muy_alta)


# --------------------------------------------------------------------------
# 2. select(): elegir las columnas con las que se quiere trabajar
# --------------------------------------------------------------------------
# select() recibe un data frame y los nombres de las columnas que se
# quieren conservar, y devuelve un data frame solo con esas columnas.
# Las filas no cambian. Es útil para quitar columnas que estorban o
# para quedarse solo con las variables del análisis.

# Solo el sitio, el día y la DQO: 18 filas y 3 columnas.
tabla_dqo <- select(muestras, sitio, dia, dqo_mg_l)
print(tabla_dqo)

# Con el signo menos delante de un nombre se quita esa columna y se
# conservan las demás. Aquí se quita la conductividad.
sin_conductividad <- select(muestras, -conductividad_us_cm)
print(names(sin_conductividad))

# También se pueden quitar varias columnas a la vez. Aquí se quitan
# la temperatura y la conductividad, que no se usan en lo que sigue.
sin_temperatura_conductividad <- select(muestras,
                                        -temperatura_c,
                                        -conductividad_us_cm)
print(names(sin_temperatura_conductividad))

# rename() cambia el nombre de una columna: el nombre nuevo va a la
# izquierda y el viejo a la derecha. Aquí la columna de oxígeno
# disuelto pasa a llamarse oxigeno.
muestras_renombrado <- rename(muestras, oxigeno = oxigeno_mg_l)
print(names(muestras_renombrado))

# Cuando las columnas comparten un inicio o un final de nombre, se
# eligen con starts_with() o ends_with(). Las columnas que empiezan
# con "d" son dia, dqo_mg_l y dbo_mg_l.
columnas_d <- select(muestras, starts_with("d"))
print(names(columnas_d))

# Las columnas que terminan en "_mg_l" son las tres concentraciones
# medidas en mg/L: oxígeno disuelto, DQO y DBO.
columnas_mg_l <- select(muestras, ends_with("_mg_l"))
print(names(columnas_mg_l))

# Con los dos puntos se elige un bloque de columnas seguidas. Desde
# ph hasta dbo_mg_l hay cinco columnas: ph, oxígeno disuelto,
# conductividad, DQO y DBO.
bloque_ph_dbo <- select(muestras, ph:dbo_mg_l)
print(names(bloque_ph_dbo))


# --------------------------------------------------------------------------
# 3. mutate(): crear columnas nuevas a partir de las que ya existen
# --------------------------------------------------------------------------
# mutate() añade columnas nuevas a un data frame calculándolas a
# partir de las columnas que ya tiene. Las filas no cambian y las
# columnas viejas se conservan, salvo que se sobrescriba su nombre.

# La DQO en g/L se obtiene dividiendo la DQO en mg/L entre 1000:
# 1 g/L son 1000 mg/L. La muestra del río del día 1 pasa de
# 52 mg/L a 0.052 g/L.
muestras <- mutate(muestras, dqo_g_l = dqo_mg_l / 1000)
print(muestras[, c("sitio", "dia", "dqo_mg_l", "dqo_g_l")])

# El cociente entre la DQO y la DBO es un número adimensional, sin
# unidades, porque se dividen dos concentraciones medidas en las
# mismas unidades (mg/L). Un cociente cercano a 2 indica que buena
# parte de la materia orgánica es biodegradable; un cociente mayor
# indica materia menos biodegradable.
muestras <- mutate(muestras,
                   indice_biodegradabilidad = dqo_mg_l / dbo_mg_l)
print(muestras[, c("sitio", "dia", "dqo_mg_l", "dbo_mg_l",
                   "indice_biodegradabilidad")])

# La temperatura en grados Fahrenheit se calcula a partir de la
# temperatura en grados Celsius con la fórmula F = C * 9 / 5 + 32.
# La muestra del río del día 1, con 19.5 grados Celsius, tiene
# 67.1 grados Fahrenheit.
muestras <- mutate(muestras,
                   temperatura_f = temperatura_c * 9 / 5 + 32)
print(muestras[, c("sitio", "dia", "temperatura_c",
                   "temperatura_f")])

# case_when() clasifica cada fila según varias condiciones en orden:
# la primera condición verdadera decide la categoría. La DQO se
# clasifica en baja cuando es de 60 mg/L o menos, moderada cuando
# está entre 61 y 100 mg/L, y alta cuando pasa de 100 mg/L. La
# última condición, TRUE, recoge todos los casos que quedan.
muestras <- mutate(muestras,
                   clasificacion_dqo = case_when(
                     dqo_mg_l <= 60 ~ "baja",
                     dqo_mg_l <= 100 ~ "moderada",
                     TRUE ~ "alta"
                   ))
print(muestras[, c("sitio", "dia", "dqo_mg_l",
                   "clasificacion_dqo")])

# table() cuenta cuántas muestras hay en cada categoría: 5 bajas,
# 7 moderadas y 6 altas. Cinco de las muestras del río son bajas y
# una es moderada, la del día 4, con una DQO de 63 mg/L; las 6 de
# la laguna son moderadas y las 6 del efluente son altas.
print(table(muestras$clasificacion_dqo))

# mutate() puede crear varias columnas en una sola llamada. Aquí se
# añade el oxígeno disuelto en g/L y el pH centrado en 7, que es el
# valor neutro: un pH centrado positivo indica agua alcalina y uno
# negativo, agua ácida.
muestras <- mutate(muestras,
                   oxigeno_g_l = oxigeno_mg_l / 1000,
                   ph_centrado = ph - 7)
print(muestras[, c("sitio", "dia", "oxigeno_mg_l", "oxigeno_g_l",
                   "ph", "ph_centrado")])


# --------------------------------------------------------------------------
# 4. summarise() y group_by(): resumir todo o resumir por grupos
# --------------------------------------------------------------------------
# summarise() reduce un data frame a una sola fila con los resúmenes
# que se le piden: medias, medianas, desviaciones estándar, mínimos,
# máximos o conteos. n() cuenta cuántas filas hay en el grupo que se
# está resumiendo.

# Resumen de la DQO de las 18 muestras: hay 18 muestras, la media es
# 82.89 mg/L, la mediana es 73.50 mg/L, la desviación estándar es
# 29.71 mg/L, la mínima es 47 mg/L y la máxima es 138 mg/L. La media
# está por encima de la mediana porque las muestras del efluente,
# con DQO alta, jalan la media hacia arriba.
resumen_general <- summarise(muestras,
                            n = n(),
                            dqo_media = mean(dqo_mg_l),
                            dqo_mediana = median(dqo_mg_l),
                            dqo_sd = sd(dqo_mg_l),
                            dqo_min = min(dqo_mg_l),
                            dqo_max = max(dqo_mg_l))
print(resumen_general)

# group_by() agrupa las filas antes de resumir: summarise() calcula
# entonces un resumen por cada grupo en lugar de uno solo para todo
# el data frame. Aquí se agrupa por sitio y se calcula, para cada
# sitio, el número de muestras, la DQO media y su desviación
# estándar, el oxígeno disuelto medio y el pH medio.
resumen_sitio <- muestras %>%
  group_by(sitio) %>%
  summarise(n = n(),
            dqo_media = mean(dqo_mg_l),
            dqo_sd = sd(dqo_mg_l),
            oxigeno_media = mean(oxigeno_mg_l),
            ph_media = mean(ph),
            .groups = "drop")
print(resumen_sitio)

# La DQO media es 54.00 mg/L en el río, 74.00 mg/L en la laguna y
# 120.67 mg/L en el efluente. El oxígeno disuelto medio baja en el
# mismo orden: 7.68 mg/L en el río, 6.28 mg/L en la laguna y
# 4.68 mg/L en el efluente. El pH medio es 7.15 en el río, 7.87 en
# la laguna y 7.28 en el efluente.

# arrange() ordena las filas de un data frame. Con desc() el orden
# es de mayor a menor: el efluente queda primero porque tiene la
# DQO media más alta, seguido de la laguna y del río.
resumen_sitio <- arrange(resumen_sitio, desc(dqo_media))
print(resumen_sitio)

# arrange() también ordena las muestras: las 5 muestras con la DQO
# más alta son todas del efluente. head() muestra solo las primeras
# filas del resultado.
muestras_ordenadas <- arrange(muestras, desc(dqo_mg_l))
print(head(muestras_ordenadas[, c("sitio", "dia", "dqo_mg_l")], 5))

# Se puede agrupar por dos columnas a la vez: aquí se agrupa por
# sitio y por la clasificación de la DQO, y se cuenta cuántas
# muestras hay en cada combinación. El resultado tiene 4 filas: 6
# muestras con DQO alta en el efluente, 6 con DQO moderada en la
# laguna, 5 con DQO baja en el río y 1 con DQO moderada en el río,
# la del día 4, con 63 mg/L. Agrupar por dos columnas muestra que
# un mismo sitio puede repartirse entre dos categorías.
conteo_clasificacion <- muestras %>%
  group_by(sitio, clasificacion_dqo) %>%
  summarise(n = n(), .groups = "drop")
print(conteo_clasificacion)

# Cuando los datos tienen valores NA (no disponibles), las funciones
# de resumen devuelven NA. Con na.rm = TRUE se ignoran los valores
# que faltan antes de calcular. En este archivo no hay valores NA,
# así que el resultado es el mismo con o sin na.rm = TRUE.
print(mean(muestras$dqo_mg_l, na.rm = TRUE))


# --------------------------------------------------------------------------
# 5. El operador tubería %>%: encadenar los pasos en orden
# --------------------------------------------------------------------------
# El operador %>% (tubería) toma el resultado de la izquierda y lo
# pasa como primer argumento de la función de la derecha. Así se
# encadenan varios pasos en el orden en que se leen, sin variables
# intermedias y sin anidar llamadas. Se lee como "y después".

# Este encadenamiento filtra las muestras con DQO mayor que
# 100 mg/L, se queda solo con el sitio, el día, la DQO y la DBO, y
# ordena el resultado de mayor a menor DQO. Son las 6 muestras del
# efluente, con la del día 4 (138 mg/L) primero.
muestras_efluente_ordenadas <- muestras %>%
  filter(dqo_mg_l > 100) %>%
  select(sitio, dia, dqo_mg_l, dbo_mg_l) %>%
  arrange(desc(dqo_mg_l))
print(muestras_efluente_ordenadas)

# El resumen por sitio de la sección anterior también es un
# encadenamiento: agrupar por sitio, resumir y ordenar. Escrito con
# la tubería se lee en el mismo orden en que se ejecuta, de arriba
# hacia abajo.
resumen_sitio <- muestras %>%
  group_by(sitio) %>%
  summarise(n = n(),
            dqo_media = mean(dqo_mg_l),
            dqo_sd = sd(dqo_mg_l),
            oxigeno_media = mean(oxigeno_mg_l),
            ph_media = mean(ph),
            .groups = "drop") %>%
  arrange(desc(dqo_media))
print(resumen_sitio)

# La tubería también encadena mutate() con filter() y summarise():
# aquí se calcula el cociente DQO/DBO dentro de la tubería, se
# filtran solo las muestras con cociente mayor que 2.2 y se resume
# cuántas hay por sitio y cuál es su cociente medio.
resumen_cociente <- muestras %>%
  mutate(cociente = dqo_mg_l / dbo_mg_l) %>%
  filter(cociente > 2.2) %>%
  group_by(sitio) %>%
  summarise(n = n(),
            cociente_medio = mean(cociente),
            .groups = "drop")
print(resumen_cociente)

# Sin la tubería, el mismo cálculo se escribiría anidando las
# llamadas de dentro hacia afuera y se leería al revés: primero se
# lee arrange, luego summarise, luego group_by. La tubería evita ese
# orden invertido y cada paso queda en su propia línea.


# --------------------------------------------------------------------------
# 6. Guardar el resumen en un archivo CSV
# --------------------------------------------------------------------------
# write.csv() guarda la tabla del resumen por sitio en un archivo
# CSV, con una fila por sitio y sin números de fila. Ese archivo es
# el que se entrega con el informe de monitoreo.
write.csv(resumen_sitio, "resultados_clase_07.csv",
          row.names = FALSE)


# --------------------------------------------------------------------------
# 7. Gráfico: la DQO media de cada sitio con sus barras de error
# --------------------------------------------------------------------------
# tema_publicacion es el tema que se aplica a los gráficos de esta
# serie: marco completo en negro, cuadrícula mayor punteada y suave,
# sin cuadrícula menor, título y subtítulo centrados y en negrita el
# título, títulos de ejes en negrita, márgenes balanceados y fondo
# blanco. Se define una vez y se suma al gráfico con +.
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
      legend.position = "none"
    )
}

# La tabla del gráfico es el resumen por sitio, ordenado de mayor a
# menor DQO media: efluente, laguna y río. El sitio se convierte en
# factor con los niveles en ese orden para que las barras salgan en
# ese orden y no en orden alfabético.
resumen_grafico <- resumen_sitio
resumen_grafico$sitio <- factor(resumen_grafico$sitio,
                                levels = resumen_grafico$sitio)

# La etiqueta de cada barra es la DQO media con un decimal. La
# etiqueta se coloca por encima de la barra de error: su altura es
# la media más la desviación estándar más 4 mg/L de separación.
resumen_grafico$etiqueta <- sprintf("%.1f",
                                     resumen_grafico$dqo_media)
resumen_grafico$etiqueta_y <- resumen_grafico$dqo_media +
  resumen_grafico$dqo_sd + 4

# El límite superior del eje vertical se calcula desde los datos:
# la media más alta más su desviación estándar, más 15 mg/L de
# espacio para las etiquetas. El eje empieza en 0 porque son barras.
limite_y <- max(resumen_grafico$dqo_media +
                  resumen_grafico$dqo_sd) + 15

# Cada barra es un sitio y su altura es la DQO media de sus 6 días.
# El bigote sobre cada barra muestra la desviación estándar de la
# DQO en ese sitio. Los colores distinguen los sitios: el efluente
# en magenta, la laguna en verde y el río en púrpura. La leyenda no
# se dibuja porque el eje horizontal ya dice qué sitio es cada barra.
colores_sitio <- c("Efluente" = "#FF1493",
                   "Laguna" = "#90EE90",
                   "Río" = "#8E7CC3")

grafico <- ggplot(resumen_grafico,
                  aes(x = sitio, y = dqo_media, fill = sitio)) +
  geom_col(color = "#1A1A1A", linewidth = 0.6, width = 0.6) +
  geom_errorbar(aes(ymin = dqo_media - dqo_sd,
                    ymax = dqo_media + dqo_sd),
                width = 0.25, linewidth = 0.7, color = "#1A1A1A") +
  geom_text(aes(y = etiqueta_y, label = etiqueta),
            color = "#1A1A1A", size = 4) +
  scale_fill_manual(values = colores_sitio) +
  scale_y_continuous(limits = c(0, limite_y),
                     expand = expansion(mult = c(0, 0.02))) +
  labs(title = "DQO media por sitio de muestreo",
       subtitle = "Media de 6 días por sitio; los bigotes muestran la desviación estándar",
       x = "Sitio de muestreo",
       y = "DQO media (mg/L)",
       caption = expression(italic("n") == 6 ~ "muestras por sitio")) +
  tema_publicacion()

print(grafico)

# ggsave() guarda el gráfico como imagen PNG, a 300 dpi.
ggsave("grafico_clase_07_dqo_sitios.png", plot = grafico,
       width = 8, height = 5, dpi = 300, bg = "white")

# Interpretación:
# El gráfico muestra la DQO media de cada sitio de muestreo: cada
# barra es un sitio y su altura es la media de la DQO de sus 6 días
# de muestreo. Los bigotes muestran la desviación estándar de la DQO
# en cada sitio, es decir, cuánto varían las mediciones de un día a
# otro dentro del mismo sitio.
# El eje horizontal (x) es el sitio de muestreo: efluente, laguna y
# río, ordenados de mayor a menor DQO media. El eje vertical (y) es
# la DQO media, en miligramos por litro (mg/L), de 0 a 146 mg/L. El
# color distingue los sitios: magenta para el efluente, verde para
# la laguna y púrpura para el río.
# El efluente tiene la DQO media más alta, 120.7 mg/L, con una
# desviación estándar de 10.7 mg/L; la laguna está en medio, con
# 74.0 mg/L y una desviación estándar de 6.5 mg/L; y el río tiene la
# DQO media más baja, 54.0 mg/L, con una desviación estándar de
# 5.9 mg/L. La DQO media del efluente es más del doble que la del
# río: el efluente lleva la carga orgánica más alta, la laguna una
# intermedia y el río la más baja. La desviación estándar también es
# mayor en el efluente, lo que indica que su DQO varía más de un día
# a otro que la del río o la de la laguna.


# --------------------------------------------------------------------------
# 8. Qué aprendimos
# --------------------------------------------------------------------------
# - filter() se queda solo con las filas donde la condición es
#   verdadera; las condiciones se combinan con & (y lógico), | (o
#   lógico) y %in% (pertenencia a una lista de valores).
# - select() elige las columnas con las que se trabaja: por nombre,
#   quitando con el signo menos, por bloque con los dos puntos o por
#   patrón con starts_with() y ends_with(); rename() cambia el
#   nombre de una columna.
# - mutate() crea columnas nuevas calculadas a partir de las que ya
#   existen: conversiones de unidades, cocientes y clasificaciones
#   con case_when(), que toma la primera condición verdadera.
# - summarise() reduce un data frame a una fila con resúmenes como la
#   media, la mediana, la desviación estándar, el mínimo, el máximo
#   y el conteo con n().
# - group_by() agrupa las filas antes de resumir, para que
#   summarise() devuelva una fila por cada grupo.
# - arrange() ordena las filas, y con desc() el orden es de mayor a
#   menor.
# - El operador tubería %>% pasa el resultado de un paso como primer
#   argumento del paso siguiente, para que el análisis se lea en el
#   mismo orden en que se ejecuta.
# - Cada verbo de dplyr devuelve un data frame, así que los pasos se
#   pueden encadenar y el resultado se puede graficar o guardar.
# - Cada resultado de esta clase se derivó de las mediciones del
#   archivo CSV: nada se escribió a mano como valor final.
