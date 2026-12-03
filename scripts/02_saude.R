# ============================================================
# 02_saude.R
# Organiza dados de saúde de São João da Barra/RJ.
#
# Arboviroses no SINAN: dengue, chikungunya e zika (2010-2025).
# Outros indicadores: leptospirose (SINAN), óbitos respiratórios
# e óbitos por eventos naturais (SIM) e população IBGE.
#
# O script usa cache por ano. Arquivos já baixados não são
# solicitados novamente ao DataSUS.
# ============================================================
suppressWarnings(suppressMessages({
  library(microdatasus); library(dplyr); library(tidyr)
  library(readr); library(lubridate)
}))

dir.create("dados/brutos/cache/sinan", recursive = TRUE, showWarnings = FALSE)
dir.create("dados/brutos/cache/sim", recursive = TRUE, showWarnings = FALSE)
dir.create("dados/tratados", recursive = TRUE, showWarnings = FALSE)

log_file <- "documentacao/log_erros.txt"
log_msg <- function(...) cat(
  sprintf("[%s] %s\n", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), paste0(...)),
  file = log_file, append = TRUE
)
add_err <- function(etapa, msg) {
  log_msg("ERRO [", etapa, "] ", gsub("\n", " ", as.character(msg)))
}

anos <- 2010:2025
CO_MUN <- "330500"

parse_date <- function(x) {
  if (inherits(x, "Date")) return(x)
  x <- as.character(x)
  out <- suppressWarnings(as.Date(x, format = "%Y-%m-%d"))
  miss <- is.na(out) & !is.na(x) & nzchar(x)
  out[miss] <- suppressWarnings(as.Date(x[miss], format = "%d%m%Y"))
  out
}
cod6 <- function(x) {
  x <- as.character(x)
  x[is.na(x)] <- ""
  x <- iconv(x, from = "", to = "ASCII", sub = "")
  substr(gsub("[^0-9]", "", x), 1, 6)
}

# ============================================================
# 1. POPULAÇÃO RESIDENTE
# ============================================================
pop_file <- "dados/tratados/populacao_sjb_2010_2025.csv"

if (file.exists(pop_file)) {
  pop_full <- read_csv(pop_file, show_col_types = FALSE)
  log_msg("População carregada do arquivo tratado, sem novo download.")
} else {
  suppressWarnings(suppressMessages(library(sidrar)))
  pop <- NULL
  pop_est <- tryCatch(
    get_sidra(6579, variable = 9324, period = as.character(c(2011:2021, 2024:2025)),
              geo = "City", geo.filter = list(City = 3305000)),
    error = function(e) { add_err("saude/populacao/6579", conditionMessage(e)); NULL })
  if (!is.null(pop_est)) {
    pop <- data.frame(
      ano = as.integer(pop_est[["Ano"]]),
      populacao = as.numeric(pop_est[["Valor"]]),
      fonte_pop = "IBGE - estimativas (SIDRA 6579)"
    )
  }
  pop_2010 <- tryCatch({
    x <- get_sidra(202, variable = 93, period = "2010", geo = "City",
                   geo.filter = list(City = 3305000), classific = "all", category = "all")
    as.numeric(x$Valor[x$Sexo == "Total" & x[["Situação do domicílio"]] == "Total"][1])
  }, error = function(e) { add_err("saude/populacao/censo2010", conditionMessage(e)); NA_real_ })
  pop_2022 <- tryCatch({
    x <- get_sidra(4709, variable = 93, period = "2022", geo = "City",
                   geo.filter = list(City = 3305000))
    as.numeric(x$Valor[1])
  }, error = function(e) { add_err("saude/populacao/censo2022", conditionMessage(e)); NA_real_ })

  if (!is.na(pop_2010)) {
    pop <- bind_rows(pop, data.frame(
      ano = 2010L, populacao = pop_2010,
      fonte_pop = "IBGE - Censo 2010 (SIDRA 202)"))
  }
  if (!is.na(pop_2022)) {
    pop <- bind_rows(pop, data.frame(
      ano = 2022L, populacao = pop_2022,
      fonte_pop = "IBGE - Censo 2022 (SIDRA 4709)"))
  }
  p22 <- pop$populacao[pop$ano == 2022]
  p24 <- pop$populacao[pop$ano == 2024]
  if (length(p22) == 1 && length(p24) == 1 && !is.na(p22) && !is.na(p24)) {
    pop <- bind_rows(pop, data.frame(
      ano = 2023L, populacao = round(sqrt(p22 * p24)),
      fonte_pop = "Interpolação geométrica Censo 2022/estimativa 2024"))
  }
  pop <- pop %>% arrange(ano) %>% distinct(ano, .keep_all = TRUE)
  pop_full <- data.frame(ano = anos) %>% left_join(pop, by = "ano")
  write_csv(pop_full, pop_file, na = "")
  log_msg("População: ", nrow(pop_full), " anos; faltantes: ",
          paste(pop_full$ano[is.na(pop_full$populacao)], collapse = ", "))
}

# ============================================================
# 2. SINAN: DENGUE, CHIKUNGUNYA, ZIKA E LEPTOSPIROSE
# ============================================================
vars_sinan <- c("NU_ANO", "DT_NOTIFIC", "DT_SIN_PRI", "ID_MN_RESI",
                "CLASSI_FIN", "EVOLUCAO", "DT_OBITO")

confirmado_sinan <- function(doenca, x) {
  x <- as.character(x)
  if (doenca == "Dengue") return(x %in% c("1", "2", "3", "4", "10", "11", "12"))
  if (doenca == "Chikungunya") return(x %in% c("1", "13"))
  if (doenca == "Zika") return(x %in% c("1"))
  if (doenca == "Leptospirose") return(x %in% c("1"))
  rep(FALSE, length(x))
}

preparar_sinan <- function(d, doenca, ano) {
  if (is.null(d)) return(NULL)
  if (nrow(d) == 0) {
    return(data.frame(
      ano_epi = integer(), data_ref = as.Date(character()),
      CLASSI_FIN = character(), confirmado = logical(),
      doenca = character(), stringsAsFactors = FALSE))
  }
  d <- d %>% mutate(across(everything(), as.character))
  d$municipio_cod <- cod6(d$ID_MN_RESI)
  d <- d %>% filter(municipio_cod == CO_MUN)
  pri <- if ("DT_SIN_PRI" %in% names(d)) d$DT_SIN_PRI else NA_character_
  not <- if ("DT_NOTIFIC" %in% names(d)) d$DT_NOTIFIC else NA_character_
  d$data_ref <- parse_date(ifelse(!is.na(pri) & nzchar(pri), pri, not))
  d$ano_epi <- year(d$data_ref)
  d <- d %>% filter(!is.na(ano_epi), ano_epi == ano)
  d$confirmado <- confirmado_sinan(doenca, d$CLASSI_FIN)
  d$doenca <- doenca
  d
}

chave_sistema <- function(x) tolower(gsub("[^A-Za-z0-9]+", "_", x))

semear_cache_dengue <- function() {
  arq_antigo <- "dados/brutos/sinan_dengue_sjb.csv"
  if (!file.exists(arq_antigo)) return(invisible(NULL))
  antigo <- read_csv(arq_antigo, show_col_types = FALSE) %>%
    mutate(across(everything(), as.character))
  antigo$data_ref <- parse_date(antigo$data_ref)
  antigo$ano_epi <- as.integer(antigo$ano_epi)
  antigo$confirmado <- as.logical(antigo$confirmado)
  antigo$doenca <- "Dengue"
  for (a in sort(unique(antigo$ano_epi[!is.na(antigo$ano_epi)]))) {
    arq <- file.path("dados/brutos/cache/sinan",
                     sprintf("sinan_dengue_%d.rds", a))
    if (!file.exists(arq)) {
      saveRDS(antigo %>% filter(ano_epi == a), arq)
    }
  }
  log_msg("Cache de dengue aproveitado do arquivo bruto já existente.")
}
semear_cache_dengue()

buscar_sinan <- function(sistema, doenca) {
  chave <- chave_sistema(sistema)
  lista <- vector("list", length(anos))
  anos_ok <- integer(0)
  for (i in seq_along(anos)) {
    ano <- anos[i]
    arq <- file.path("dados/brutos/cache/sinan", sprintf("%s_%d.rds", chave, ano))
    if (file.exists(arq)) {
      lista[[i]] <- readRDS(arq)
      anos_ok <- c(anos_ok, ano)
      next
    }
    d <- tryCatch(
      fetch_datasus(year_start = ano, year_end = ano, uf = "RJ",
                    information_system = sistema, vars = vars_sinan,
                    stop_on_error = FALSE, quiet = TRUE),
      error = function(e) { add_err(paste0("saude/", chave, "/", ano), conditionMessage(e)); NULL })
    if (is.null(d)) {
      log_msg("DADOS INDISPONÍVEIS [", sistema, "] ano ", ano, ".")
      next
    }
    d <- preparar_sinan(d, doenca, ano)
    saveRDS(d, arq)
    lista[[i]] <- d
    anos_ok <- c(anos_ok, ano)
    log_msg(sistema, " ", ano, ": ", nrow(d), " notificações em SJB; ",
            sum(d$confirmado, na.rm = TRUE), " confirmadas.")
  }
  dados <- bind_rows(lista)
  list(dados = dados, anos_ok = sort(anos_ok))
}

consolidar_sinan <- function(res, doenca, fonte) {
  base <- data.frame(ano = anos, notificacoes = NA_integer_, casos = NA_integer_)
  base$notificacoes[base$ano %in% res$anos_ok] <- 0L
  base$casos[base$ano %in% res$anos_ok] <- 0L
  if (!is.null(res$dados) && nrow(res$dados) > 0) {
    agg <- res$dados %>%
      group_by(ano = ano_epi) %>%
      summarise(notificacoes = n(),
                casos = sum(confirmado, na.rm = TRUE), .groups = "drop")
    idx <- match(agg$ano, base$ano)
    base$notificacoes[idx] <- agg$notificacoes
    base$casos[idx] <- agg$casos
  }
  base$doenca <- doenca
  base$fonte <- fonte
  base
}

res_dengue <- buscar_sinan("SINAN-DENGUE", "Dengue")
res_chik <- buscar_sinan("SINAN-CHIKUNGUNYA", "Chikungunya")
res_zika <- buscar_sinan("SINAN-ZIKA", "Zika")
res_lepto <- buscar_sinan("SINAN-LEPTOSPIROSE", "Leptospirose")

# Anos sem arquivo no DataSUS não devem ser tratados como zero.
res_dengue$anos_ok <- setdiff(res_dengue$anos_ok, 2022:2024)
res_chik$anos_ok <- setdiff(res_chik$anos_ok, 2010:2013)
res_zika$anos_ok <- setdiff(res_zika$anos_ok, 2010:2014)

dengue <- consolidar_sinan(res_dengue, "Dengue", "SINAN")
chik <- consolidar_sinan(res_chik, "Chikungunya", "SINAN")
zika <- consolidar_sinan(res_zika, "Zika", "SINAN")
lepto <- consolidar_sinan(res_lepto, "Leptospirose", "SINAN")

if (nrow(res_dengue$dados)) {
  write_csv(res_dengue$dados, "dados/brutos/sinan_dengue_sjb.csv", na = "")
}
if (nrow(res_chik$dados)) {
  write_csv(res_chik$dados, "dados/brutos/sinan_chikungunya_sjb.csv", na = "")
}
if (nrow(res_zika$dados)) {
  write_csv(res_zika$dados, "dados/brutos/sinan_zika_sjb.csv", na = "")
}
if (nrow(res_lepto$dados)) {
  write_csv(res_lepto$dados, "dados/brutos/sinan_leptospirose_sjb.csv", na = "")
}

# Série mensal das arboviroses, útil para comparar com chuva e temperatura.
serie_mensal <- function(res, doenca) {
  base <- expand.grid(ano = anos, mes = 1:12) %>%
    filter(ano %in% res$anos_ok) %>%
    mutate(doenca = doenca, notificacoes = 0L, casos = 0L)
  if (!is.null(res$dados) && nrow(res$dados) > 0) {
    agg <- res$dados %>%
      mutate(mes = month(data_ref)) %>%
      filter(!is.na(mes)) %>%
      group_by(ano = ano_epi, mes) %>%
      summarise(notificacoes = n(),
                casos = sum(confirmado, na.rm = TRUE), .groups = "drop")
    idx <- match(paste(agg$ano, agg$mes), paste(base$ano, base$mes))
    base$notificacoes[idx] <- agg$notificacoes
    base$casos[idx] <- agg$casos
  }
  base %>% select(ano, mes, doenca, notificacoes, casos) %>% arrange(ano, mes)
}
mensal_arb <- bind_rows(
  serie_mensal(res_dengue, "Dengue"),
  serie_mensal(res_chik, "Chikungunya"),
  serie_mensal(res_zika, "Zika")
)
write_csv(mensal_arb, "dados/tratados/arboviroses_sjb_mensal_2010_2025.csv", na = "")

fonte_pop <- function(ano) {
  f <- pop_full$fonte_pop[match(ano, pop_full$ano)]
  ifelse(is.na(f), NA_character_, f)
}

# Checkpoint das arboviroses. Permite gerar a figura mesmo se a coleta
# de leptospirose ou de óbitos ainda estiver em andamento.
arb_anual <- bind_rows(dengue, chik, zika) %>%
  mutate(
    populacao = pop_full$populacao[match(ano, pop_full$ano)],
    incidencia = round(casos / populacao * 1e5, 1),
    fonte_populacao = fonte_pop(ano)
  ) %>%
  arrange(doenca, ano)
write_csv(arb_anual, "dados/tratados/saude_arboviroses_sjb_2010_2025.csv", na = "")

# ============================================================
# 3. SIM: ÓBITOS POR DOENÇAS RESPIRATÓRIAS E EVENTOS NATURAIS
# ============================================================
buscar_sim <- function() {
  lista <- vector("list", length(anos))
  anos_ok <- integer(0)
  for (i in seq_along(anos)) {
    ano <- anos[i]
    arq <- file.path("dados/brutos/cache/sim", sprintf("sim_do_%d.rds", ano))
    if (file.exists(arq)) {
      lista[[i]] <- readRDS(arq)
      anos_ok <- c(anos_ok, ano)
      next
    }
    d <- tryCatch(
      fetch_datasus(year_start = ano, year_end = ano, uf = "RJ",
                    information_system = "SIM-DO",
                    vars = c("CODMUNRES", "DTOBITO", "CAUSABAS", "IDADE", "SEXO"),
                    stop_on_error = FALSE, quiet = TRUE),
      error = function(e) { add_err(paste0("saude/sim/", ano), conditionMessage(e)); NULL })
    if (is.null(d)) {
      log_msg("DADOS INDISPONÍVEIS [SIM] ano ", ano, ".")
      next
    }
    if (nrow(d) > 0) {
      d <- d %>% mutate(across(everything(), as.character))
      d$municipio_cod <- cod6(d$CODMUNRES)
      d <- d %>% filter(municipio_cod == CO_MUN)
      d$data_obito <- parse_date(d$DTOBITO)
      d$ano_obito <- year(d$data_obito)
      d <- d %>% filter(!is.na(ano_obito), ano_obito == ano)
      causa <- ifelse(is.na(d$CAUSABAS), "", toupper(trimws(d$CAUSABAS)))
      d$respiratoria <- grepl("^J", causa)
      d$desastre <- grepl("^X3[0-9]", causa)
    }
    saveRDS(d, arq)
    lista[[i]] <- d
    anos_ok <- c(anos_ok, ano)
    log_msg("SIM ", ano, ": ", nrow(d), " óbitos em SJB; respiratórias ",
            sum(d$respiratoria, na.rm = TRUE), "; desastres X30-X39 ",
            sum(d$desastre, na.rm = TRUE), ".")
  }
  list(dados = bind_rows(lista), anos_ok = sort(anos_ok))
}

res_sim <- buscar_sim()
sim_ano <- data.frame(
  ano = anos,
  obitos_respiratorias = NA_integer_,
  obitos_desastres = NA_integer_
)
sim_ano$obitos_respiratorias[sim_ano$ano %in% res_sim$anos_ok] <- 0L
sim_ano$obitos_desastres[sim_ano$ano %in% res_sim$anos_ok] <- 0L
if (!is.null(res_sim$dados) && nrow(res_sim$dados) > 0) {
  agg <- res_sim$dados %>%
    group_by(ano = ano_obito) %>%
    summarise(obitos_respiratorias = sum(respiratoria, na.rm = TRUE),
              obitos_desastres = sum(desastre, na.rm = TRUE), .groups = "drop")
  idx <- match(agg$ano, sim_ano$ano)
  sim_ano$obitos_respiratorias[idx] <- agg$obitos_respiratorias
  sim_ano$obitos_desastres[idx] <- agg$obitos_desastres
}
if (nrow(res_sim$dados)) {
  write_csv(res_sim$dados, "dados/brutos/sim_sjb.csv", na = "")
}

# ============================================================
# 4. CONSOLIDAÇÃO ANUAL
# ============================================================
montar <- function(df, doenca, fonte, coluna = "casos") {
  base <- data.frame(ano = anos) %>% left_join(df, by = "ano")
  casos <- base[[coluna]]
  notif <- if ("notificacoes" %in% names(base)) base$notificacoes else NA_integer_
  pop <- pop_full$populacao[match(anos, pop_full$ano)]
  data.frame(
    ano = anos,
    doenca = doenca,
    casos = casos,
    notificacoes = notif,
    populacao = pop,
    incidencia = round(casos / pop * 1e5, 1),
    fonte = fonte,
    fonte_populacao = fonte_pop(anos),
    stringsAsFactors = FALSE
  )
}

saude <- bind_rows(
  montar(dengue, "Dengue", "SINAN"),
  montar(chik, "Chikungunya", "SINAN"),
  montar(zika, "Zika", "SINAN"),
  montar(lepto, "Leptospirose", "SINAN"),
  montar(sim_ano, "Óbitos por doenças respiratórias (CID-10 J00-J99)", "SIM",
         "obitos_respiratorias"),
  montar(sim_ano, "Óbitos por causas externas relacionadas a desastres (CID-10 X30-X39)", "SIM",
         "obitos_desastres")
) %>% arrange(doenca, ano)

write_csv(saude, "dados/tratados/saude_sjb_2010_2025.csv", na = "")

log_msg("Saúde consolidada: dados/tratados/saude_sjb_2010_2025.csv (",
        nrow(saude), " linhas). Dengue: ", length(res_dengue$anos_ok),
        "; chikungunya: ", length(res_chik$anos_ok),
        "; zika: ", length(res_zika$anos_ok),
        "; leptospirose: ", length(res_lepto$anos_ok),
        "; SIM: ", length(res_sim$anos_ok), ".")
