# ============================================================
# 06_dados_conferencia.R
# Complementa a base para a conferência municipal de saúde.
#
# Fontes e pacotes:
#   microdatasus: SIH/SUS, CNES, SINASC e SIM
#   geobr:       malha municipal, setores censitários, área urbana
#                e estabelecimentos de saúde
#   censobr:     Censo 2022 por setor censitário
#   vigiar:      indicadores de saúde associados à poluição do ar
#   sidrar:      água e esgoto no Censo 2022
#
# O script usa cache e registra falhas em
# documentacao/log_dados_conferencia.txt.
# ============================================================
suppressWarnings(suppressMessages({
  library(microdatasus); library(geobr); library(censobr)
  library(vigiar); library(sidrar); library(dplyr); library(tidyr)
  library(readr); library(lubridate); library(sf)
}))

CO_MUN <- "330500"
CO_MUN7 <- 3305000
anos_sih <- 2023:2025
anos_sinasc <- 2020:2024

dir.create("dados/brutos/conferencia/sih", recursive = TRUE, showWarnings = FALSE)
dir.create("dados/brutos/conferencia/cnes", recursive = TRUE, showWarnings = FALSE)
dir.create("dados/brutos/conferencia/sinasc", recursive = TRUE, showWarnings = FALSE)
dir.create("dados/brutos/conferencia/geobr", recursive = TRUE, showWarnings = FALSE)
dir.create("dados/brutos/conferencia/censobr", recursive = TRUE, showWarnings = FALSE)
dir.create("dados/brutos/conferencia/vigiar", recursive = TRUE, showWarnings = FALSE)
dir.create("dados/brutos/conferencia/sidra", recursive = TRUE, showWarnings = FALSE)
dir.create("dados/tratados/conferencia", recursive = TRUE, showWarnings = FALSE)

log_file <- "documentacao/log_dados_conferencia.txt"
log_msg <- function(...) cat(
  sprintf("[%s] %s\n", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), paste0(...)),
  file = log_file, append = TRUE
)
add_err <- function(etapa, msg) log_msg("ERRO [", etapa, "] ", gsub("\n", " ", as.character(msg)))

cod6 <- function(x) {
  x <- as.character(x)
  x[is.na(x)] <- ""
  x <- iconv(x, from = "", to = "ASCII", sub = "")
  substr(gsub("[^0-9]", "", x), 1, 6)
}

parse_data <- function(x) {
  if (inherits(x, "Date")) return(x)
  x <- as.character(x)
  out <- suppressWarnings(as.Date(x, format = "%d%m%Y"))
  miss <- is.na(out) & !is.na(x) & nzchar(x)
  out[miss] <- suppressWarnings(as.Date(x[miss], format = "%Y-%m-%d"))
  miss <- is.na(out) & !is.na(x) & nzchar(x)
  out[miss] <- suppressWarnings(as.Date(x[miss], format = "%Y%m%d"))
  out
}

# ============================================================
# 1. SIH/SUS: internações por grupos de causas
# ============================================================
vars_sih <- c("ANO_CMPT", "MES_CMPT", "MUNIC_RES", "DT_INTER", "DT_SAIDA",
              "DIAG_PRINC", "DIAG_SECUN", "IDADE", "COD_IDADE", "SEXO",
              "RACA_COR", "UTI_MES_TO", "VAL_TOT", "MORTE", "DIAS_PERM",
              "PROC_REA", "CNES")

sih_list <- list()
for (ano in anos_sih) {
  for (mes in 1:12) {
    arq <- file.path("dados/brutos/conferencia/sih",
                     sprintf("sih_sjb_%d_%02d.rds", ano, mes))
    if (file.exists(arq)) {
      d <- readRDS(arq)
    } else {
      d <- tryCatch(
        fetch_datasus(year_start = ano, month_start = mes,
                      year_end = ano, month_end = mes, uf = "RJ",
                      information_system = "SIH-RD", vars = vars_sih,
                      stop_on_error = FALSE, quiet = TRUE),
        error = function(e) { add_err(paste0("sih/", ano, "-", mes), conditionMessage(e)); NULL })
      if (is.null(d)) next
      d <- d %>% mutate(across(everything(), as.character))
      d <- d %>% filter(cod6(MUNIC_RES) == CO_MUN)
      saveRDS(d, arq)
      log_msg("SIH ", ano, "-", sprintf("%02d", mes), ": ", nrow(d),
              " internações em SJB.")
    }
    if (nrow(d) > 0) sih_list[[paste(ano, mes)]] <- d
  }
}

sih <- bind_rows(sih_list)
if (nrow(sih) > 0) {
  sih <- sih %>%
    mutate(
      ano = as.integer(ANO_CMPT),
      mes = as.integer(MES_CMPT),
      causa = toupper(trimws(DIAG_PRINC)),
      grupo = case_when(
        grepl("^A9[0-2]", causa) ~ "Arboviroses",
        grepl("^A0[0-9]|^A27", causa) ~ "Veiculação hídrica",
        grepl("^J", causa) ~ "Respiratórias",
        TRUE ~ "Outras"
      ),
      obito = as.integer(MORTE) == 1,
      uti = suppressWarnings(as.numeric(UTI_MES_TO)) > 0,
      dias_perm = suppressWarnings(as.numeric(DIAS_PERM)),
      valor = suppressWarnings(as.numeric(VAL_TOT))
    )
  write_csv(sih, "dados/brutos/conferencia/sih_sjb_2023_2025.csv", na = "")

  sih_mensal <- sih %>%
    group_by(ano, mes, grupo) %>%
    summarise(
      internacoes = n(),
      obitos = sum(obito, na.rm = TRUE),
      uti = sum(uti, na.rm = TRUE),
      dias_permanencia_media = round(mean(dias_perm, na.rm = TRUE), 1),
      custo_total = round(sum(valor, na.rm = TRUE), 2),
      .groups = "drop"
    ) %>%
    arrange(ano, mes, grupo)
  write_csv(sih_mensal, "dados/tratados/conferencia/sih_sjb_mensal.csv", na = "")

  sih_anual <- sih %>%
    group_by(ano, grupo) %>%
    summarise(
      internacoes = n(),
      obitos = sum(obito, na.rm = TRUE),
      uti = sum(uti, na.rm = TRUE),
      dias_permanencia_media = round(mean(dias_perm, na.rm = TRUE), 1),
      custo_total = round(sum(valor, na.rm = TRUE), 2),
      .groups = "drop"
    ) %>%
    arrange(ano, grupo)
  write_csv(sih_anual, "dados/tratados/conferencia/sih_sjb_anual.csv", na = "")
  log_msg("SIH consolidado: ", nrow(sih), " internações em SJB.")
}

# ============================================================
# 2. CNES: estabelecimentos, equipes e leitos
# ============================================================
baixar_cnes <- function(sistema, ano, mes, nome) {
  arq <- file.path("dados/brutos/conferencia/cnes", paste0(nome, ".rds"))
  if (file.exists(arq)) return(readRDS(arq))
  d <- tryCatch(
    fetch_datasus(year_start = ano, month_start = mes, year_end = ano,
                  month_end = mes, uf = "RJ", information_system = sistema,
                  stop_on_error = FALSE, quiet = TRUE),
    error = function(e) { add_err(paste0("cnes/", nome), conditionMessage(e)); NULL })
  if (is.null(d)) return(NULL)
  d <- d %>% mutate(across(everything(), as.character))
  d <- d %>% filter(cod6(CODUFMUN) == CO_MUN)
  saveRDS(d, arq)
  d
}

cnes_st <- baixar_cnes("CNES-ST", 2025, 12, "cnes_st_2025_12")
cnes_ep <- baixar_cnes("CNES-EP", 2025, 12, "cnes_ep_2025_12")
cnes_lt <- baixar_cnes("CNES-LT", 2025, 12, "cnes_lt_2025_12")

if (!is.null(cnes_st) && nrow(cnes_st) > 0) {
  write_csv(cnes_st, "dados/tratados/conferencia/cnes_estabelecimentos_sjb.csv", na = "")
  log_msg("CNES-ST: ", nrow(cnes_st), " estabelecimentos em SJB.")
}
if (!is.null(cnes_ep) && nrow(cnes_ep) > 0) {
  write_csv(cnes_ep, "dados/tratados/conferencia/cnes_equipes_sjb.csv", na = "")
  log_msg("CNES-EP: ", nrow(cnes_ep), " equipes em SJB.")
}
if (!is.null(cnes_lt) && nrow(cnes_lt) > 0) {
  write_csv(cnes_lt, "dados/tratados/conferencia/cnes_leitos_sjb.csv", na = "")
  log_msg("CNES-LT: ", nrow(cnes_lt), " registros de leitos em SJB.")
}

# ============================================================
# 3. SINASC: nascimentos, peso, prematuridade e pré-natal
# ============================================================
vars_sinasc <- c("CODMUNRES", "DTNASC", "SEXO", "RACACOR", "IDADEMAE",
                 "ESCMAE", "GESTACAO", "GRAVIDEZ", "PARTO", "PESO",
                 "APGAR1", "APGAR5", "CONSULTAS", "IDANOMAL", "CODANOMAL")

sinasc_list <- list()
for (ano in anos_sinasc) {
  arq <- file.path("dados/brutos/conferencia/sinasc",
                   sprintf("sinasc_sjb_%d.rds", ano))
  if (file.exists(arq)) {
    d <- readRDS(arq)
  } else {
    d <- tryCatch(
      fetch_datasus(year_start = ano, year_end = ano, uf = "RJ",
                    information_system = "SINASC", vars = vars_sinasc,
                    stop_on_error = FALSE, quiet = TRUE),
      error = function(e) { add_err(paste0("sinasc/", ano), conditionMessage(e)); NULL })
    if (is.null(d)) next
    d <- d %>% mutate(across(everything(), as.character))
    d <- d %>% filter(cod6(CODMUNRES) == CO_MUN)
    saveRDS(d, arq)
    log_msg("SINASC ", ano, ": ", nrow(d), " nascimentos em SJB.")
  }
  if (nrow(d) > 0) sinasc_list[[as.character(ano)]] <- d
}

sinasc <- bind_rows(sinasc_list)
if (nrow(sinasc) > 0) {
  sinasc <- sinasc %>%
    mutate(
      ano = year(parse_data(DTNASC)),
      peso = suppressWarnings(as.numeric(PESO)),
      baixo_peso = !is.na(peso) & peso < 2500,
      prematuro = GESTACAO %in% c("1", "2", "3", "4"),
      pre_natal_7 = CONSULTAS == "4"
    )
  write_csv(sinasc, "dados/brutos/conferencia/sinasc_sjb_2020_2024.csv", na = "")

  sinasc_anual <- sinasc %>%
    group_by(ano) %>%
    summarise(
      nascimentos = n(),
      baixo_peso = sum(baixo_peso, na.rm = TRUE),
      prematuros = sum(prematuro, na.rm = TRUE),
      com_7_ou_mais_consultas = sum(pre_natal_7, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    mutate(
      perc_baixo_peso = round(baixo_peso / nascimentos * 100, 1),
      perc_prematuridade = round(prematuros / nascimentos * 100, 1),
      perc_pre_natal_7 = round(com_7_ou_mais_consultas / nascimentos * 100, 1)
    )
  write_csv(sinasc_anual, "dados/tratados/conferencia/sinasc_sjb_anual.csv", na = "")
  log_msg("SINASC consolidado: ", nrow(sinasc), " nascimentos.")
}

# ============================================================
# 4. SIM: mortalidade materna e infantil
# ============================================================
sim_file <- "dados/brutos/sim_sjb.csv"
if (file.exists(sim_file)) {
  sim <- read_csv(sim_file, show_col_types = FALSE) %>%
    mutate(across(everything(), as.character))
  sim <- sim %>% filter(cod6(CODMUNRES) == CO_MUN)
  sim <- sim %>%
    mutate(
      ano = year(parse_data(DTOBITO)),
      causa = toupper(trimws(CAUSABAS)),
      unidade_idade = substr(as.character(IDADE), 1, 1),
      infantil = unidade_idade %in% c("1", "2", "3") | IDADE == "000",
      materna = SEXO == "2" & grepl("^O", causa)
    )
  sim_anual <- sim %>%
    group_by(ano) %>%
    summarise(
      obitos_infantis = sum(infantil, na.rm = TRUE),
      obitos_maternos = sum(materna, na.rm = TRUE),
      .groups = "drop"
    )
  write_csv(sim_anual, "dados/tratados/conferencia/sim_materno_infantil_sjb.csv", na = "")
  log_msg("SIM: série materno-infantil gerada a partir do arquivo existente.")
}

# ============================================================
# 5. geobr: malha, setores, área urbana e estabelecimentos
# ============================================================
salvar_geo <- function(x, nome) {
  if (is.null(x) || !inherits(x, "sf")) return(invisible(NULL))
  saveRDS(x, file.path("dados/brutos/conferencia/geobr", paste0(nome, ".rds")))
  if (nrow(x) > 0) {
    suppressWarnings(
      st_write(x, file.path("dados/brutos/conferencia/geobr", paste0(nome, ".gpkg")),
               delete_dsn = TRUE, quiet = TRUE))
  }
  invisible(x)
}

geo_mun <- tryCatch(read_municipality(2022, code_muni = CO_MUN7), error = function(e) NULL)
geo_tract <- tryCatch(read_census_tract(2022, code_tract = CO_MUN7), error = function(e) NULL)
geo_urban <- tryCatch(read_urban_area(2019, code_muni = CO_MUN7), error = function(e) NULL)
geo_saude <- tryCatch(read_health_facilities(202510, code_muni = CO_MUN7), error = function(e) NULL)
geo_risco <- tryCatch(read_disaster_risk_area(2010, code_muni = CO_MUN7), error = function(e) NULL)

salvar_geo(geo_mun, "municipio_sjb_2022")
salvar_geo(geo_tract, "setores_censitarios_sjb_2022")
salvar_geo(geo_urban, "area_urbana_sjb_2019")
salvar_geo(geo_saude, "estabelecimentos_saude_sjb_2025")
salvar_geo(geo_risco, "areas_risco_sjb_2010")
log_msg("geobr: malha municipal, setores, área urbana e saúde processados.")

# ============================================================
# 6. censobr: Censo 2022 por setor censitário
# ============================================================
ler_tracts_sjb <- function(dataset) {
  x <- tryCatch(read_tracts(2022, dataset = dataset, as_data_frame = TRUE,
                            showProgress = FALSE, cache = TRUE, verbose = FALSE),
                error = function(e) { add_err(paste0("censobr/", dataset), conditionMessage(e)); NULL })
  if (is.null(x)) return(NULL)
  x %>% filter(code_muni == CO_MUN7)
}

censo_basico <- ler_tracts_sjb("Basico")
censo_domicilio <- ler_tracts_sjb("Domicilio")
censo_pessoas <- ler_tracts_sjb("Pessoas")

if (!is.null(censo_basico)) {
  write_csv(censo_basico, "dados/tratados/conferencia/censo2022_setores_basico_sjb.csv", na = "")
}
if (!is.null(censo_domicilio)) {
  write_csv(censo_domicilio, "dados/tratados/conferencia/censo2022_setores_domicilio_sjb.csv", na = "")
}
if (!is.null(censo_pessoas)) {
  write_csv(censo_pessoas, "dados/tratados/conferencia/censo2022_setores_pessoas_sjb.csv", na = "")
}

if (!is.null(geo_tract) && !is.null(censo_basico)) {
  setores <- geo_tract %>%
    mutate(code_tract = sprintf("%.0f", as.numeric(code_tract))) %>%
    left_join(censo_basico %>%
                mutate(code_tract = sprintf("%.0f", as.numeric(code_tract))),
              by = "code_tract") %>%
    mutate(densidade_pop = ifelse(!is.na(area_km2) & area_km2 > 0,
                                  V0001 / area_km2, NA_real_))
  saveRDS(setores, "dados/tratados/conferencia/setores_sjb_2022.rds")
  suppressWarnings(
    st_write(setores, "dados/tratados/conferencia/setores_sjb_2022.gpkg",
             delete_dsn = TRUE, quiet = TRUE))
  log_msg("Censo 2022: ", nrow(setores), " setores com geometria e população.")
}

# ============================================================
# 7. vigiar: indicadores de saúde e poluição do ar
# ============================================================
vigiar_ok <- tryCatch({
  vigiar_conectar(timeout = 60)
  vigiar_status()$tables_ok
}, error = function(e) { add_err("vigiar/conexao", conditionMessage(e)); FALSE })

if (isTRUE(vigiar_ok)) {
  cat_vigiar <- tryCatch(get(".vigiar_catalogo", asNamespace("vigiar"))(),
                         error = function(e) NULL)
  if (!is.null(cat_vigiar)) {
    write_csv(cat_vigiar, "dados/brutos/conferencia/vigiar/catalogo_vigiar.csv", na = "")
  }
  uf_vigiar <- tryCatch(vigiar_baixar("tb_uf", uf = "RJ"),
                        error = function(e) { add_err("vigiar/tb_uf", conditionMessage(e)); NULL })
  if (!is.null(uf_vigiar)) {
    uf_vigiar <- uf_vigiar %>% filter(n == "RJ")
    write_csv(uf_vigiar, "dados/tratados/conferencia/vigiar_indicadores_rj.csv", na = "")
    log_msg("VIGIAR: ", nrow(uf_vigiar), " indicadores estaduais do RJ.")
  }
  # A base municipal completa é limitada pela API do painel e não retornou
  # São João da Barra nas consultas. Ficam registrados os indicadores do RJ.
  log_msg("VIGIAR: mantidos os indicadores estaduais do RJ; base municipal limitada pela API.")
}

# ============================================================
# 8. Saneamento no Censo 2022 (SIDRA 6803 e 6805)
# ============================================================
sidra_tabelas <- c(agua = 6803, esgoto = 6805)
for (nm in names(sidra_tabelas)) {
  tab <- sidra_tabelas[[nm]]
  x <- tryCatch(
    get_sidra(tab, variable = "all", period = "2022", geo = "City",
              geo.filter = list(City = CO_MUN7), classific = "all",
              category = "all"),
    error = function(e) { add_err(paste0("sidra/", nm), conditionMessage(e)); NULL })
  if (!is.null(x)) {
    write_csv(x, file.path("dados/brutos/conferencia/sidra",
                           paste0("sidra_", tab, "_sjb_2022.csv")), na = "")
  }
}

ler_sidra <- function(tab) {
  f <- file.path("dados/brutos/conferencia/sidra", paste0("sidra_", tab, "_sjb_2022.csv"))
  if (!file.exists(f)) return(NULL)
  read_csv(f, show_col_types = FALSE)
}

agua <- ler_sidra(6803)
esgoto <- ler_sidra(6805)
saneamento <- list()

if (!is.null(agua)) {
  col_cat <- names(agua)[grepl("abastecimento de água", names(agua), ignore.case = TRUE) &
                           !grepl("Código", names(agua))][1]
  total <- agua$Valor[grepl("^Total$", agua[[col_cat]])][1]
  rede <- agua$Valor[grepl("Possui ligação à rede geral e a utiliza", agua[[col_cat]])][1]
  saneamento[[length(saneamento) + 1]] <- data.frame(
    indicador = "domicilios_com_rede_geral_como_principal_abastecimento",
    valor = rede, total = total,
    percentual = round(rede / total * 100, 1),
    fonte = "IBGE, Censo 2022, SIDRA 6803"
  )
}
if (!is.null(esgoto)) {
  col_cat <- names(esgoto)[grepl("esgotamento sanitário", names(esgoto), ignore.case = TRUE) &
                            !grepl("Código", names(esgoto))][1]
  total <- esgoto$Valor[grepl("^Total$", esgoto[[col_cat]])][1]
  rede <- esgoto$Valor[grepl("Rede geral, rede pluvial ou fossa ligada à rede", esgoto[[col_cat]])][1]
  sem_banheiro <- esgoto$Valor[grepl("Não tinham banheiro nem sanitário", esgoto[[col_cat]])][1]
  saneamento[[length(saneamento) + 1]] <- data.frame(
    indicador = "domicilios_com_rede_geral_ou_fossa_ligada_a_rede",
    valor = rede, total = total,
    percentual = round(rede / total * 100, 1),
    fonte = "IBGE, Censo 2022, SIDRA 6805"
  )
  saneamento[[length(saneamento) + 1]] <- data.frame(
    indicador = "domicilios_sem_banheiro_nem_sanitario",
    valor = sem_banheiro, total = total,
    percentual = round(sem_banheiro / total * 100, 1),
    fonte = "IBGE, Censo 2022, SIDRA 6805"
  )
}
if (length(saneamento) > 0) {
  saneamento <- bind_rows(saneamento)
  write_csv(saneamento, "dados/tratados/conferencia/saneamento_sjb_2022.csv", na = "")
  log_msg("Saneamento: indicadores de água e esgoto gerados.")
}

# ============================================================
# 9. Registro de fontes que exigem coleta externa
# ============================================================
fontes <- data.frame(
  tema = c("SNIS", "CEMADEN", "ANA", "INEA", "ANEEL"),
  situacao = c(
    "Portal da Série Histórica, sem endpoint estável documentado no script",
    "Dados de alertas em painel web, sujeitos a mudança de URL",
    "HidroWeb e estações telemétricas, requerem código de estação",
    "Licenciamento e qualidade da água em portais distintos",
    "Dados abertos de geração e distribuição, sem relação direta com data centers"
  ),
  encaminhamento = c(
    "Usar SIDRA 6803 e 6805 como base municipal de água e esgoto",
    "Solicitar série municipal à Defesa Civil e ao CEMADEN",
    "Baixar cota e vazão da estação mais próxima do Paraíba do Sul",
    "Solicitar dados ao INEA e ao município",
    "Consultar ANEEL e o licenciamento do Açu"
  ),
  stringsAsFactors = FALSE
)
write_csv(fontes, "dados/tratados/conferencia/fontes_pendentes.csv", na = "")

log_msg("Rotina de dados da conferência concluída.")
