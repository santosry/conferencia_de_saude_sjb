# ============================================================
# 05_artigos.R
# Figuras com dados extraídos dos artigos e da reportagem
# que estão na pasta documentos.
# ============================================================
suppressWarnings(suppressMessages({
  library(dplyr); library(readr); library(ggplot2)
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

# 1. Linha de costa em Atafona e Grussaí
costa <- read_csv("dados/referencia/linha_costa_atafona_taxas.csv",
                  show_col_types = FALSE) %>%
  mutate(
    perfil = factor(perfil, levels = rev(c("P3", "P4", "P5", "P6", "P7", "P8", "P9", "P10"))),
    classe = factor(classe, levels = c("Erosão extrema", "Erosão severa", "Erosão",
                                       "Estabilidade", "Acreção"))
  )

p_costa <- ggplot(costa, aes(x = taxa_m_ano, y = perfil, fill = classe)) +
  geom_col(width = 0.62) +
  geom_vline(xintercept = 0, colour = "grey20", linewidth = 0.45) +
  geom_text(
    aes(label = sprintf("%.2f", taxa_m_ano),
        hjust = ifelse(taxa_m_ano < 0, 1.15, -0.15)),
    size = 2.6, family = "sans"
  ) +
  scale_fill_viridis_d(option = "D", drop = FALSE, name = "Classe") +
  scale_x_continuous(limits = c(-7, 5.5), breaks = seq(-6, 4, 2)) +
  labs(
    title = "Variação da linha de costa entre Atafona e Grussaí",
    subtitle = "Taxa média por perfil, método DSAS, 1954-2018",
    x = "Taxa de variação (m/ano)", y = "Perfil de praia",
    caption = "Fonte: Machado et al. (2024), Tabela 2. Valores negativos indicam recuo."
  ) +
  tema

salvar(p_costa, "fig04_linha_costa_atafona", 170, 95)

# 2. Escala da infraestrutura de data centers
dc <- read_csv("dados/referencia/data_centers_acu.csv", show_col_types = FALSE)
valor <- function(item) {
  x <- dc$valor[dc$item == item]
  suppressWarnings(as.numeric(x[1]))
}

area <- data.frame(
  segmento = factor(c("Área inicial", "Expansão preferencial"),
                    levels = c("Expansão preferencial", "Área inicial")),
  hectares = c(valor("area_reservada_inicial"), valor("direito_preferencial_expansao"))
)

p_area <- ggplot(area, aes(x = "Yamna, Açu", y = hectares, fill = segmento)) +
  geom_col(width = 0.42) +
  geom_text(aes(label = paste0(hectares, " ha")),
            position = position_stack(vjust = 0.5), size = 2.7, family = "sans") +
  coord_flip() +
  scale_fill_viridis_d(option = "D") +
  labs(title = "Área reservada no Açu", x = NULL, y = "Hectares",
       caption = "Fonte: Revista Visão Socioambiental (2026).") +
  tema +
  theme(legend.position = "bottom")

capacidade <- data.frame(
  projeto = c("Yamna, Açu\n(primeira fase)", "xAI Colossus\n(previsão)",
              "OpenAI\n(anúncios)"),
  mw = c(valor("capacidade_primeira_fase"),
         valor("capacidade_colossus_prevista"),
         valor("capacidade_openai_anunciada"))
)
capacidade$projeto <- factor(capacidade$projeto,
                             levels = capacidade$projeto[order(capacidade$mw)])

p_capacidade <- ggplot(capacidade, aes(x = projeto, y = mw, colour = projeto)) +
  geom_segment(aes(x = projeto, xend = projeto, y = 100, yend = mw),
               linewidth = 0.8, show.legend = FALSE) +
  geom_point(size = 3.2, show.legend = FALSE) +
  geom_text(aes(label = format(mw, big.mark = ".", decimal.mark = ",",
                               scientific = FALSE)),
            hjust = -0.45, size = 2.7, family = "sans", show.legend = FALSE) +
  coord_flip(clip = "off") +
  scale_colour_viridis_d(option = "D", guide = "none") +
  scale_y_log10(
    limits = c(100, 70000),
    breaks = c(100, 1000, 10000, 50000),
    labels = function(x) format(x, big.mark = ".", decimal.mark = ",",
                                scientific = FALSE)
  ) +
  labs(title = "Capacidade elétrica anunciada",
       subtitle = "Megawatts, escala logarítmica",
       x = NULL, y = "MW",
       caption = "Fonte: Revista Visão Socioambiental (2026). Escopos diferentes; comparação apenas indicativa.") +
  tema

loudoun <- data.frame(
  situacao = factor(c("Em operação", "Planejados"),
                    levels = c("Em operação", "Planejados")),
  unidades = c(valor("data_centers_loudoun_operacao"),
               valor("data_centers_loudoun_planejados"))
)

p_loudoun <- ggplot(loudoun, aes(x = situacao, y = unidades, fill = situacao)) +
  geom_col(width = 0.55, show.legend = FALSE) +
  geom_text(aes(label = unidades), vjust = -0.45, size = 3, family = "sans") +
  scale_fill_viridis_d(option = "D") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(title = "Data centers em Loudoun County",
       subtitle = "Virgínia, Estados Unidos",
       x = NULL, y = "Unidades",
       caption = "Fonte: Revista Visão Socioambiental (2026).") +
  tema

salvar(p_area, "fig05a_data_centers_area", 170, 80)
salvar(p_capacidade, "fig05b_data_centers_capacidade", 170, 90)
salvar(p_loudoun, "fig05c_data_centers_loudoun", 170, 80)
