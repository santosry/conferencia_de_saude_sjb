# ============================================================
# run_all.R
# Executa a rotina completa na ordem correta.
# Use a partir do diretório raiz do projeto.
# ============================================================
scripts <- c(
  "scripts/00_setup.R",
  "scripts/01_clima.R",
  "scripts/02_saude.R",
  "scripts/03_ods.R",
  "scripts/04_figuras.R",
  "scripts/05_artigos.R",
  "scripts/06_dados_conferencia.R",
  "scripts/07_figuras_conferencia.R"
)

for (s in scripts) {
  cat("\n============================================================\n")
  cat("Executando:", s, "\n")
  cat("============================================================\n")
  inicio <- Sys.time()
  resultado <- tryCatch(
    source(s, echo = FALSE, encoding = "UTF-8"),
    error = function(e) {
      message("Falha em ", s, ": ", conditionMessage(e))
      NULL
    }
  )
  fim <- Sys.time()
  cat("Tempo:", round(as.numeric(difftime(fim, inicio, units = "mins")), 2), "min\n")
}

cat("\nRotina concluída. Consulte documentacao/log_erros.txt e a pasta figuras.\n")
