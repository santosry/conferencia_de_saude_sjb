# ============================================================
# 03_ods.R
# Organiza os escores do IDSC-BR 2026 para São João da Barra.
# Os valores foram extraídos do PDF ods_sjb.pdf e ficam em
# dados/referencia, sem necessidade de novo download.
# ============================================================
suppressWarnings(suppressMessages({
  library(dplyr); library(readr); library(tidyr)
}))

dir.create("dados/tratados", recursive = TRUE, showWarnings = FALSE)

log_file <- "documentacao/log_erros.txt"
log_msg <- function(...) cat(
  sprintf("[%s] %s\n", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), paste0(...)),
  file = log_file, append = TRUE
)

faixa_ods <- function(x) {
  cut(x,
      breaks = c(-Inf, 39.999, 49.999, 59.999, 79.999, Inf),
      labels = c("Muito baixo", "Baixo", "Médio", "Alto", "Muito alto"),
      right = TRUE, ordered_result = TRUE)
}

ods <- read_csv("dados/referencia/ods_sjb_idsc_2026.csv", show_col_types = FALSE) %>%
  mutate(
    pontuacao = as.numeric(pontuacao),
    faixa = faixa_ods(pontuacao),
    fonte = "IDSC-BR 2026",
    data_referencia = as.Date("2026-12-03")
  ) %>%
  arrange(ods)

resumo <- read_csv("dados/referencia/ods_sjb_resumo_2026.csv", show_col_types = FALSE)

write_csv(ods, "dados/tratados/ods_sjb_2026.csv", na = "")
write_csv(resumo, "dados/tratados/ods_sjb_resumo_2026.csv", na = "")

prioridades <- ods %>%
  filter(!is.na(pontuacao)) %>%
  arrange(pontuacao) %>%
  select(ods, objetivo, pontuacao, faixa)

write_csv(prioridades, "dados/tratados/ods_sjb_prioridades_2026.csv", na = "")

log_msg("ODS organizados: ", nrow(ods), " objetivos; menores escores: ",
        paste(head(prioridades$ods, 3), collapse = ", "), ".")
