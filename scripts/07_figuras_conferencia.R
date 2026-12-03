# ============================================================
# 07_figuras_conferencia.R
# Figuras dos dados baixados para a conferência municipal.
# ============================================================
suppressWarnings(suppressMessages({
  library(dplyr); library(readr); library(ggplot2); library(sf); library(tidyr)
}))

dir.create("figuras", recursive = TRUE, showWarnings = FALSE)

tema <- theme_classic(base_size = 9, base_family = "sans") +
  theme(
    axis.line = element_line(colour = "black", linewidth = 0.45),
    axis.ticks = element_line(colour = "black", linewidth = 0.45),
    axis.text = element_text(colour = "black", size = 8),
    axis.title = element_text(colour = "black", size = 9),
    plot.title = element_text(face = "bold", size = 10, hjust = 0),
    plot.subtitle = element_text(size = 8, colour = "grey20", hjust = 0),
    plot.caption = element_text(size = 7, colour = "grey30", hjust = 0),
    panel.grid = element_blank(),
    legend.title = element_text(size = 8),
    legend.text = element_text(size = 8),
    plot.margin = margin(5, 8, 5, 5),
    plot.background = element_rect(fill = "white", colour = NA),
    panel.background = element_rect(fill = "white", colour = NA)
  )

salvar <- function(plot, nome, largura, altura) {
  ggsave(file.path("figuras", paste0(nome, ".png")), plot,
         width = largura, height = altura, units = "mm", dpi = 300)
}

# 1. Internações por grupo de causa
arq_sih <- "dados/tratados/conferencia/sih_sjb_anual.csv"
if (file.exists(arq_sih)) {
  sih <- read_csv(arq_sih, show_col_types = FALSE) %>%
    filter(grupo != "Outras") %>%
    mutate(grupo = factor(grupo, levels = c("Arboviroses", "Respiratórias", "Veiculação hídrica")))

  p_sih <- ggplot(sih, aes(x = ano, y = internacoes, colour = grupo)) +
    geom_line(linewidth = 0.8) +
    geom_point(size = 2.2) +
    scale_colour_viridis_d(option = "D") +
    scale_x_continuous(breaks = sort(unique(sih$ano))) +
    labs(
      title = "Internações hospitalares por grupo de causa",
      subtitle = "São João da Barra, SIH/SUS",
      x = NULL, y = "Internações",
      caption = "Fonte: SIH/SUS, microdatasus. Grupos definidos por CID-10 principal. 2025 sujeito a atualização."
    ) +
    tema

  salvar(p_sih, "fig06_internacoes_sjb", 170, 95)
}

# 2. Saneamento no Censo 2022
arq_sane <- "dados/tratados/conferencia/saneamento_sjb_2022.csv"
if (file.exists(arq_sane)) {
  sane <- read_csv(arq_sane, show_col_types = FALSE) %>%
    mutate(
      rotulo = case_when(
        grepl("rede_geral_como_principal", indicador) ~ "Água de rede geral",
        grepl("rede_geral_ou_fossa", indicador) ~ "Esgoto em rede ou fossa ligada",
        grepl("sem_banheiro", indicador) ~ "Sem banheiro ou sanitário",
        TRUE ~ indicador
      ),
      rotulo = factor(rotulo, levels = c("Água de rede geral",
                                         "Esgoto em rede ou fossa ligada",
                                         "Sem banheiro ou sanitário"))
    )

  p_sane <- ggplot(sane, aes(x = rotulo, y = percentual, fill = rotulo)) +
    geom_col(width = 0.58, show.legend = FALSE) +
    geom_text(aes(label = paste0(sprintf("%.1f", percentual), "%")),
              vjust = -0.45, size = 3, family = "sans") +
    scale_fill_viridis_d(option = "D", guide = "none") +
    scale_y_continuous(limits = c(0, 100), expand = expansion(mult = c(0, 0.08))) +
    labs(
      title = "Saneamento em São João da Barra",
      subtitle = "Percentual dos domicílios particulares ocupados, Censo 2022",
      x = NULL, y = "Percentual (%)",
      caption = "Fonte: IBGE, Censo 2022, SIDRA 6803 e 6805."
    ) +
    tema

  salvar(p_sane, "fig07_saneamento_sjb", 170, 95)
}

# 3. População por setor censitário
arq_setores <- "dados/tratados/conferencia/setores_sjb_2022.gpkg"
if (file.exists(arq_setores)) {
  setores <- st_read(arq_setores, quiet = TRUE) %>%
    mutate(V0001 = as.numeric(V0001)) %>%
    filter(!is.na(V0001))

  p_mapa <- ggplot(setores) +
    geom_sf(aes(fill = V0001), colour = "white", linewidth = 0.15) +
    scale_fill_viridis_c(option = "D", name = "População") +
    labs(
      title = "População por setor censitário",
      subtitle = "São João da Barra, Censo 2022",
      caption = "Fonte: IBGE, Censo 2022, com geometria do geobr e dados do censobr."
    ) +
    theme_void(base_size = 9, base_family = "sans") +
    theme(
      plot.title = element_text(face = "bold", size = 10, hjust = 0),
      plot.subtitle = element_text(size = 8, colour = "grey20", hjust = 0),
      plot.caption = element_text(size = 7, colour = "grey30", hjust = 0),
      legend.position = "right",
      plot.margin = margin(5, 8, 5, 5),
      plot.background = element_rect(fill = "white", colour = NA),
      panel.background = element_rect(fill = "white", colour = NA)
    )

  salvar(p_mapa, "fig08_populacao_setores_sjb", 170, 130)
}

# 4. Saúde da mulher e da criança
arq_sinasc <- "dados/tratados/conferencia/sinasc_sjb_anual.csv"
if (file.exists(arq_sinasc)) {
  sinasc <- read_csv(arq_sinasc, show_col_types = FALSE) %>%
    select(ano, perc_baixo_peso, perc_prematuridade, perc_pre_natal_7) %>%
    pivot_longer(-ano, names_to = "indicador", values_to = "percentual") %>%
    mutate(
      indicador = recode(indicador,
                         perc_baixo_peso = "Baixo peso ao nascer",
                         perc_prematuridade = "Prematuridade",
                         perc_pre_natal_7 = "7 ou mais consultas de pré-natal")
    )

  p_sinasc <- ggplot(sinasc, aes(x = ano, y = percentual, colour = indicador)) +
    geom_line(linewidth = 0.8) +
    geom_point(size = 2.1) +
    scale_colour_viridis_d(option = "D") +
    scale_x_continuous(breaks = sort(unique(sinasc$ano))) +
    labs(
      title = "Indicadores de nascimento em São João da Barra",
      subtitle = "SINASC, percentual dos nascidos vivos",
      x = NULL, y = "Percentual (%)",
      colour = NULL,
      caption = "Fonte: SINASC/DATASUS, microdatasus."
    ) +
    tema +
    theme(legend.position = "bottom")

  salvar(p_sinasc, "fig09_sinasc_sjb", 170, 100)
}

# 5. Equipes de saúde
arq_eq <- "dados/tratados/conferencia/cnes_equipes_sjb.csv"
if (file.exists(arq_eq)) {
  eq <- read_csv(arq_eq, show_col_types = FALSE) %>%
    mutate(
      tipo = case_when(
        grepl("^ESF", NOME_EQP) ~ "ESF",
        grepl("^ESB", NOME_EQP) ~ "ESB",
        grepl("^EAP", NOME_EQP) ~ "EAP",
        grepl("NASF", NOME_EQP) ~ "NASF",
        TRUE ~ "Outros"
      )
    ) %>%
    count(tipo) %>%
    mutate(tipo = factor(tipo, levels = c("ESF", "ESB", "EAP", "NASF", "Outros")))

  p_eq <- ggplot(eq, aes(x = tipo, y = n, fill = tipo)) +
    geom_col(width = 0.6, show.legend = FALSE) +
    geom_text(aes(label = n), vjust = -0.45, size = 3, family = "sans") +
    scale_fill_viridis_d(option = "D", guide = "none") +
    scale_y_continuous(expand = expansion(mult = c(0, 0.12))) +
    labs(
      title = "Equipes de saúde em São João da Barra",
      subtitle = "CNES, competência dezembro de 2025",
      x = NULL, y = "Equipes",
      caption = "Fonte: CNES/DATASUS, microdatasus."
    ) +
    tema

  salvar(p_eq, "fig10_equipes_sjb", 170, 90)
}

# 6. Mortalidade atribuível à poluição do ar no estado
arq_vig <- "dados/tratados/conferencia/vigiar_indicadores_rj.csv"
if (file.exists(arq_vig)) {
  vig <- read_csv(arq_vig, show_col_types = FALSE) %>%
    mutate(est = suppressWarnings(as.numeric(est)),
           low = suppressWarnings(as.numeric(low)),
           high = suppressWarnings(as.numeric(high))) %>%
    filter(!is.na(est), !is.na(desfecho))
  if (nrow(vig) > 0) {
    ultimo <- sort(unique(vig$ano))[length(unique(vig$ano))]
    vig <- vig %>% filter(ano == ultimo)

    p_vig <- ggplot(vig, aes(x = reorder(desfecho, est), y = est, fill = desfecho)) +
      geom_col(width = 0.6, show.legend = FALSE) +
      geom_errorbar(aes(ymin = low, ymax = high), width = 0.2,
                    colour = "black", linewidth = 0.45) +
      scale_fill_viridis_d(option = "D", guide = "none") +
      coord_flip() +
      labs(
        title = "Mortalidade atribuível à poluição do ar",
        subtitle = paste("Rio de Janeiro, estimativas estaduais,", ultimo),
        x = NULL, y = "Óbitos estimados",
        caption = "Fonte: VIGIAR. A base municipal completa é limitada pela API do painel."
      ) +
      tema +
      theme(axis.text.y = element_text(size = 7.5))

    salvar(p_vig, "fig11_vigiar_rj", 170, 95)
  }
}
