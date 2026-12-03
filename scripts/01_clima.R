# ============================================================
# 01_clima.R
# Baixa e trata dados horários do INMET (estação A620, a mais
# próxima de São João da Barra/RJ) e gera séries diárias,
# mensais e anuais de 2010 a 2025.
#
# Se a série horária já estiver em dados/brutos, o download é
# ignorado e o processamento segue a partir do arquivo local.
# ============================================================
suppressWarnings(suppressMessages({
  library(rmet); library(dplyr); library(readr); library(lubridate)
}))

dir.create("dados/brutos/rmet", recursive = TRUE, showWarnings = FALSE)
dir.create("dados/tratados", recursive = TRUE, showWarnings = FALSE)
log_file <- "documentacao/log_erros.txt"
log_msg <- function(...) cat(
  sprintf("[%s] %s\n", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), paste0(...)),
  file = log_file, append = TRUE
)
add_err <- function(etapa, msg) log_msg("ERRO [", etapa, "] ", gsub("\n", " ", as.character(msg)))

anos <- 2010:2025
rds_horario <- "dados/brutos/clima_horario_A620_2010_2025.rds"

# 1. Série horária
if (file.exists(rds_horario)) {
  horario <- readRDS(rds_horario)
  log_msg("Clima: série horária carregada do arquivo local, sem novo download.")
} else {
  # A estação A620 é a mais próxima da sede de São João da Barra.
  estacao <- "A620"
  writeLines(estacao, "dados/brutos/estacao_inmet.txt")
  log_msg("Clima: usando a estação A620, a mais próxima de São João da Barra.")

  horario <- NULL
  for (ano in anos) {
    ok <- FALSE
    for (tent in 1:3) {
      res <- tryCatch(
        inmet_get(years = ano, stations = estacao,
                  dest_dir = "dados/brutos/rmet",
                  tz = "America/Sao_Paulo", quiet = TRUE),
        error = function(e) { add_err(paste0("clima/download/", ano), conditionMessage(e)); NULL }
      )
      if (!is.null(res) && nrow(res) > 0) {
        horario <- if (is.null(horario)) res else bind_rows(horario, res)
        log_msg("Clima ", ano, ": ", nrow(res), " registros horários baixados.")
        ok <- TRUE; break
      }
      Sys.sleep(5)
    }
    if (!ok) {
      log_msg("DADOS INDISPONÍVEIS [clima] ano ", ano, " para a estação ", estacao, ".")
    }
  }

  if (is.null(horario)) {
    add_err("clima/processamento", "Nenhum dado horário obtido; arquivo de clima não será gerado.")
  } else {
    saveRDS(horario, rds_horario)
  }
}

if (is.null(horario)) {
  add_err("clima/processamento", "Série horária ausente; processamento interrompido.")
} else {
  # 2. Agregação diária
  diario <- inmet_daily(horario, tz = "America/Sao_Paulo") %>%
    filter(date >= as.Date("2010-01-01"), date <= as.Date("2025-12-31")) %>%
    transmute(
      data = date,
      estacao = station_code,
      temp_maxima_c = round(temp_max_c, 1),
      temp_minima_c = round(temp_min_c, 1),
      temp_media_c  = round(temp_mean_c, 1),
      precipitacao_mm = round(precip_mm, 1),
      n_horas = n_hours
    ) %>%
    arrange(data)

  write_csv(diario, "dados/tratados/clima_sjb_2010_2025.csv", na = "")
  log_msg("Arquivo diário salvo: dados/tratados/clima_sjb_2010_2025.csv (",
          nrow(diario), " linhas).")

  # 3. Agregação mensal
  max_na <- function(x) if (all(is.na(x))) NA_real_ else max(x, na.rm = TRUE)
  min_na <- function(x) if (all(is.na(x))) NA_real_ else min(x, na.rm = TRUE)
  sum_na <- function(x) if (all(is.na(x))) NA_real_ else sum(x, na.rm = TRUE)
  mean_na <- function(x) if (all(is.na(x))) NA_real_ else mean(x, na.rm = TRUE)

  mensal <- diario %>%
    mutate(ano = year(data), mes = month(data)) %>%
    group_by(ano, mes) %>%
    summarise(
      temp_maxima_c = round(max_na(temp_maxima_c), 1),
      temp_minima_c = round(min_na(temp_minima_c), 1),
      temp_media_c  = round(mean_na(temp_media_c), 1),
      precipitacao_mm = round(sum_na(precipitacao_mm), 1),
      dias_com_dados = sum(!is.na(temp_media_c)),
      .groups = "drop"
    )
  write_csv(mensal, "dados/tratados/clima_sjb_mensal_2010_2025.csv", na = "")
  log_msg("Arquivo mensal salvo: dados/tratados/clima_sjb_mensal_2010_2025.csv (",
          nrow(mensal), " linhas).")

  # 4. Série anual
  anual <- diario %>%
    mutate(ano = year(data)) %>%
    group_by(ano) %>%
    summarise(
      temp_media_anual_c = round(mean_na(temp_media_c), 2),
      precipitacao_total_mm = round(sum_na(precipitacao_mm), 1),
      dias_com_dados = sum(!is.na(temp_media_c)),
      dias_com_precipitacao = sum(!is.na(precipitacao_mm)),
      .groups = "drop"
    )
  write_csv(anual, "dados/tratados/clima_sjb_anual_2010_2025.csv", na = "")
  saveRDS(anual, "dados/tratados/clima_sjb_anual.rds")
  log_msg("Série anual salva para figura.")
}
