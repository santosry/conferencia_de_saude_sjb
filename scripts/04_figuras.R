# ============================================================
# 04_figuras.R
# Gera as figuras de síntese.
# Painéis com fundo branco, eixos limpos e paleta acessível.
# As figuras são salvas apenas em PNG a 300 dpi.
# ============================================================
suppressWarnings(suppressMessages({
  library(dplyr); library(readr); library(ggplot2)
  library(tidyr); library(patchwork)
}))

dir.create("figuras", recursive = TRUE, showWarnings = FALSE)

tema_publicacao <- theme_classic(base_size = 9, base_family = "sans") +
  theme(
    axis.line = element_line(colour = "black", linewidth = 0.45),
    axis.ticks = element_line(colour = "black", linewidth = 0.45),
    axis.text = element_text(colour = "black", size = 8),
    axis.title = element_text(colour = "black", size = 9),
    plot.title = element_text(face = "bold", size = 10.5, hjust = 0),
    plot.subtitle = element_text(size = 8.2, colour = "grey20", hjust = 0),
    plot.caption = element_text(size = 7, colour = "grey30", hjust = 0),
    panel.grid = element_blank(),
    legend.title = element_blank(),
    legend.text = element_text(size = 8),
    legend.key.size = unit(0.35, "cm"),
    strip.background = element_blank(),
    strip.text = element_text(face = "bold", size = 9, hjust = 0),
    plot.margin = margin(5, 8, 5, 5),
    plot.background = element_rect(fill = "white", colour = NA),
    panel.background = element_rect(fill = "white", colour = NA)
  )

salvar <- function(plot, nome, largura, altura) {
  ggsave(file.path("figuras", paste0(nome, ".png")), plot,
         width = largura, height = altura, units = "mm", dpi = 300)
}

plots <- list()

# 1. Clima anual
arq_clima <- "dados/tratados/clima_sjb_anual_2010_2025.csv"
if (file.exists(arq_clima)) {
  clima <- read_csv(arq_clima, show_col_types = FALSE)
  escala_temp <- 40

  plots$clima <- ggplot(clima, aes(x = ano)) +
    geom_col(aes(y = precipitacao_total_mm),
             fill = viridisLite::viridis(3)[2], width = 0.72, alpha = 0.9) +
    geom_line(aes(y = temp_media_anual_c * escala_temp),
              colour = viridisLite::viridis(3)[3], linewidth = 0.9) +
    geom_point(aes(y = temp_media_anual_c * escala_temp),
               colour = viridisLite::viridis(3)[3], size = 2.1) +
    scale_y_continuous(
      name = "Precipitação total (mm)",
      expand = expansion(mult = c(0, 0.08)),
      sec.axis = sec_axis(~ . / escala_temp, name = "Temperatura média anual (°C)")
    ) +
    scale_x_continuous(breaks = seq(2010, 2025, 3)) +
    labs(
      title = "Clima anual em São João da Barra",
      subtitle = "Estação A620, a mais próxima da sede municipal",
      x = NULL,
      caption = "Barras: chuva acumulada. Linha: temperatura média. Fonte: INMET."
    ) +
    tema_publicacao

  salvar(plots$clima, "fig01_clima_sjb", 170, 80)
}

# 2. Arboviroses
arq_saude <- "dados/tratados/saude_sjb_2010_2025.csv"
arq_arb <- "dados/tratados/saude_arboviroses_sjb_2010_2025.csv"
if (!file.exists(arq_saude) && file.exists(arq_arb)) arq_saude <- arq_arb
if (file.exists(arq_saude)) {
  saude <- read_csv(arq_saude, show_col_types = FALSE)
  arb <- saude %>%
    filter(doenca %in% c("Dengue", "Chikungunya", "Zika"), !is.na(casos)) %>%
    mutate(doenca = factor(doenca, levels = c("Dengue", "Chikungunya", "Zika")))

  if (nrow(arb) > 0) {
    plots$arb <- ggplot(arb, aes(x = ano, y = casos)) +
      geom_col(fill = viridisLite::viridis(1), width = 0.78) +
      facet_wrap(~ doenca, nrow = 1, scales = "free_y") +
      scale_x_continuous(breaks = seq(2010, 2025, 5)) +
      labs(
        title = "Arboviroses confirmadas",
        subtitle = "Dengue, chikungunya e zika, 2010-2025",
        x = NULL, y = "Casos confirmados",
        caption = "Fonte: SINAN/DATASUS. Anos sem informação aparecem sem barra."
      ) +
      tema_publicacao +
      theme(axis.text.x = element_text(angle = 0, hjust = 0.5))

    salvar(plots$arb, "fig02_arboviroses_sjb", 170, 70)
  }
}

# 3. Escores dos ODS
arq_ods <- "dados/tratados/ods_sjb_2026.csv"
if (file.exists(arq_ods)) {
  ods <- read_csv(arq_ods, show_col_types = FALSE) %>%
    mutate(
      rotulo = paste0(ods, ". ", objetivo),
      faixa = factor(faixa, levels = c("Muito baixo", "Baixo", "Médio", "Alto", "Muito alto"))
    )

  plots$ods <- ggplot(ods, aes(y = reorder(rotulo, pontuacao), x = pontuacao)) +
    geom_segment(aes(x = 0, xend = pontuacao, yend = rotulo),
                 colour = "grey78", linewidth = 0.5) +
    geom_point(aes(colour = faixa), size = 2.7) +
    geom_vline(xintercept = 60, linetype = "dashed",
               colour = "grey45", linewidth = 0.45) +
    geom_text(aes(label = sprintf("%.1f", pontuacao)),
              hjust = -0.35, size = 2.4, family = "sans", colour = "black") +
    scale_colour_viridis_d(option = "D", drop = FALSE, name = "Faixa") +
    scale_x_continuous(limits = c(0, 110),
                       breaks = seq(0, 100, 20),
                       expand = expansion(mult = c(0, 0))) +
    labs(
      title = "Desempenho dos ODS em São João da Barra",
      subtitle = "IDSC-BR 2026, índice geral 54,84 (médio)",
      x = "Pontuação do objetivo (0 a 100)",
      y = NULL,
      caption = "Fonte: IDSC-BR 2026. A linha tracejada marca 60 pontos."
    ) +
    tema_publicacao +
    theme(legend.position = "bottom",
          legend.justification = "left")

  salvar(plots$ods, "fig03_ods_sjb", 170, 135)
}

# Remove arquivos antigos de uma versão anterior, se existirem.
antigos <- c("figuras/clima_anual_sjb.png", "figuras/ods_sjb.png",
             "figuras/arboviroses_sjb.png")
file.remove(antigos[file.exists(antigos)])
pdfs <- list.files("figuras", pattern = "[.]pdf$", full.names = TRUE)
if (length(pdfs)) file.remove(pdfs)
