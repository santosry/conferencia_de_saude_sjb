# ============================================================
# 00_setup.R
# Confere os pacotes necessários e instala o que estiver faltando.
# ============================================================
pacotes <- c(
  "rmet", "microdatasus", "sidrar", "dplyr", "tidyr",
  "readr", "lubridate", "ggplot2", "patchwork", "geobr",
  "censobr", "vigiar", "sf", "viridisLite"
)

instalados <- rownames(installed.packages())
faltantes <- setdiff(pacotes, instalados)

if (length(faltantes) > 0) {
  message("Instalando pacotes ausentes: ", paste(faltantes, collapse = ", "))
  install.packages(faltantes, dependencies = TRUE)
} else {
  message("Todos os pacotes necessários já estão instalados.")
}

for (p in pacotes) {
  if (!requireNamespace(p, quietly = TRUE)) {
    warning("Pacote ainda indisponível: ", p)
  }
}
