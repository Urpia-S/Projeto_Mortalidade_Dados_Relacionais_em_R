# 00_config.R
# Configuração inicial do projeto

# ----------------------
# 1. Pacotes necessários

pacotes_necessarios <- c(
  "readr",
  "readxl",
  "dplyr",
  "tidyr",
  "stringr",
  "purrr",
  "tibble",
  "janitor",
  "lubridate",
  "ggplot2",
  "scales"
)

pacotes_instalados <- rownames(installed.packages())
pacotes_ausentes <- setdiff(pacotes_necessarios, pacotes_instalados)

if (length(pacotes_ausentes) > 0) {
  install.packages(pacotes_ausentes, dependencies = TRUE)
}

invisible(
  lapply(pacotes_necessarios, library, character.only = TRUE)
)

# -----------------------
# 2. Caminhos do projeto
# Pressuposto:
# O diretório de trabalho deve ser a pasta principal do projeto.


DIR_PROJETO <- dirname(rstudioapi::getActiveDocumentContext()$path)

DIR_DADOS_BRUTOS <- file.path(DIR_PROJETO, "dados_brutos")
DIR_RESULTADOS   <- file.path(DIR_PROJETO, "resultados")

# Subpastas de saída
# Mantém um diretório principal de resultados, mas separa os arquivos gerados
# por finalidade para facilitar revisão, entrega e uso no relatório.
DIR_BASES_PROCESSADAS <- file.path(DIR_RESULTADOS, "bases_processadas")
DIR_DICIONARIOS       <- file.path(DIR_RESULTADOS, "dicionarios")
DIR_VALIDACOES        <- file.path(DIR_RESULTADOS, "validacoes")
DIR_INDICADORES       <- file.path(DIR_RESULTADOS, "indicadores")
DIR_TABELAS_RESULTADO <- file.path(DIR_RESULTADOS, "tabelas_resultado")
DIR_IMAGENS           <- file.path(DIR_RESULTADOS, "imagens")
DIR_IMAGENS_PNG       <- file.path(DIR_IMAGENS, "png")
DIR_IMAGENS_PDF       <- file.path(DIR_IMAGENS, "pdf")

# -----------------------------------
# 3. Caminhos dos arquivos de entrada

ARQ_SIM <- file.path(DIR_DADOS_BRUTOS, "sim_2023_sp_ba_sc.csv")
ARQ_GEOS <- file.path(DIR_DADOS_BRUTOS, "geos.csv")
ARQ_CID_AGRUPADO <- file.path(DIR_DADOS_BRUTOS, "CID_agrupado.csv")
ARQ_CID <- file.path(DIR_DADOS_BRUTOS, "CID.csv")
ARQ_VARS_LABEL <- file.path(DIR_DADOS_BRUTOS, "vars_label.csv")
ARQ_MUNICIPIOS_IBGE <- file.path(DIR_DADOS_BRUTOS, "municipios_ibge.csv")
ARQ_ESTRUTURA_SIM <- file.path(DIR_DADOS_BRUTOS, "Mortalidade_GeralEstrutura.pdf")
ARQ_DTB_2025 <- file.path(DIR_DADOS_BRUTOS, "RELATORIO_DTB_BRASIL_2025_MUNICIPIOS.xls")

ARQUIVOS_ENTRADA <- c(
  ARQ_SIM,
  ARQ_GEOS,
  ARQ_CID_AGRUPADO,
  ARQ_CID,
  ARQ_VARS_LABEL,
  ARQ_MUNICIPIOS_IBGE,
  ARQ_ESTRUTURA_SIM,
  ARQ_DTB_2025
)

# ----------------------------------------
# 4. Funções auxiliares usadas no projeto

criar_diretorios_saida <- function() {
  diretorios_saida <- c(
    DIR_RESULTADOS,
    DIR_BASES_PROCESSADAS,
    DIR_DICIONARIOS,
    DIR_VALIDACOES,
    DIR_INDICADORES,
    DIR_TABELAS_RESULTADO,
    DIR_IMAGENS,
    DIR_IMAGENS_PNG,
    DIR_IMAGENS_PDF
  )

  walk(
    diretorios_saida,
    dir.create,
    recursive = TRUE,
    showWarnings = FALSE
  )

  invisible(diretorios_saida)
}

verificar_estrutura_projeto <- function() {
  if (!dir.exists(DIR_DADOS_BRUTOS)) {
    stop(
      "A pasta 'dados_brutos' não foi encontrada. ",
      "Verifique se o diretório de trabalho é a pasta principal do projeto"
    )
  }

  criar_diretorios_saida()

  arquivos_ausentes <- ARQUIVOS_ENTRADA[!file.exists(ARQUIVOS_ENTRADA)]

  if (length(arquivos_ausentes) > 0) {
    stop(
      "Os seguintes arquivos de entrada não foram encontrados:\n",
      paste(arquivos_ausentes, collapse = "\n")
    )
  }

  message("Estrutura do projeto e arquivos de entrada verificados com sucesso.")
}

ler_csv_projeto <- function(caminho) {
  read_csv(
    file = caminho,
    locale = locale(encoding = "UTF-8"),
    col_types = cols(.default = col_character()),
    na = c("", "NA", "NaN"),
    show_col_types = FALSE,
    progress = TRUE
  )
}

resumo_base <- function(dados, nome_base) {
  tibble(
    base = nome_base,
    n_linhas = nrow(dados),
    n_colunas = ncol(dados)
  )
}

qualidade_variaveis <- function(dados, nome_base, variaveis = names(dados)) {
  variaveis_existentes <- intersect(variaveis, names(dados))
  variaveis_ausentes <- setdiff(variaveis, names(dados))

  if (length(variaveis_ausentes) > 0) {
    message(
      "As seguintes variáveis não foram encontradas em ",
      nome_base,
      ": ",
      paste(variaveis_ausentes, collapse = ", ")
    )
  }

  map_dfr(
    variaveis_existentes,
    function(var_atual) {
      vetor <- dados[[var_atual]]

      n_linhas <- length(vetor)
      n_ausentes <- sum(is.na(vetor))
      n_presentes <- sum(!is.na(vetor))

      tibble(
        base = nome_base,
        variavel = var_atual,
        classe_importada = paste(class(vetor), collapse = "/"),
        n_linhas = n_linhas,
        n_presentes = n_presentes,
        pct_presentes = round((n_presentes / n_linhas) * 100, 2),
        n_ausentes = n_ausentes,
        pct_ausentes = round((n_ausentes / n_linhas) * 100, 2),
        n_distintos = n_distinct(vetor, na.rm = TRUE)
      )
    }
  )
}

# ----------------------------------------
# 5. Padrão visual para gráficos

paleta_uf <- c(
  "Bahia" = "#0072B2",
  "Santa Catarina" = "#009E73",
  "São Paulo" = "#D55E00"
)

paleta_sexo <- c(
  "Homem" = "#0072B2",
  "Mulher" = "#D55E00",
  "Ignorado" = "#7A7A7A"
)

paleta_causas_externas <- c(
  "Causa básica externa e circunstância não natural" = "#0072B2",
  "Causa básica externa sem circunstância não natural" = "#E69F00",
  "Circunstância não natural sem causa básica externa" = "#D55E00",
  "Sem evidência pelos dois critérios" = "#BDBDBD"
)

paleta_acidtrab <- c(
  "Sim" = "#D55E00",
  "Não" = "#0072B2",
  "Ignorado" = "#999999",
  "Não preenchido" = "#D9D9D9",
  "Valor não previsto" = "#CC79A7"
)

tema_publicacao <- function(tamanho_base = 12) {
  theme_bw(base_size = tamanho_base, base_family = "sans") +
    theme(
      plot.background = element_rect(fill = "white", color = NA),
      panel.background = element_rect(fill = "white", color = NA),
      panel.border = element_blank(),
      panel.grid.major.x = element_line(color = "grey88", linewidth = 0.35),
      panel.grid.major.y = element_blank(),
      panel.grid.minor = element_blank(),
      axis.line = element_line(color = "grey35", linewidth = 0.35),
      axis.ticks = element_line(color = "grey35", linewidth = 0.30),
      axis.text = element_text(color = "grey20"),
      axis.title = element_text(color = "grey10"),
      plot.title = element_text(face = "bold", color = "grey10", size = tamanho_base + 3),
      plot.subtitle = element_text(color = "grey25", size = tamanho_base + 1),
      plot.caption = element_text(color = "grey35", size = tamanho_base - 2, hjust = 0),
      strip.background = element_rect(fill = "grey95", color = NA),
      strip.text = element_text(face = "bold", color = "grey15"),
      legend.background = element_rect(fill = "white", color = NA),
      legend.key = element_rect(fill = "white", color = NA),
      legend.position = "bottom",
      plot.margin = margin(t = 10, r = 18, b = 10, l = 10)
    )
}

rotulo_numero <- label_number(big.mark = ".", decimal.mark = ",")
rotulo_percentual <- label_number(accuracy = 0.1, decimal.mark = ",", suffix = "%")

# Rótulos curtos para visualização de grupos de causa.
# Observação: isto altera apenas a forma de exibição nos gráficos.
# As tabelas continuam preservando o nome completo dos agrupamentos.

resumir_grupo_causa <- function(grupo) {
  grupo_limpo <- str_squish(as.character(grupo))
  
  case_when(
    str_detect(grupo_limpo, "Causas mal definidas") ~
      "Causas mal definidas\ne desconhecidas",
    
    str_detect(grupo_limpo, "Doenças isquêmicas do coração") ~
      "Doenças isquêmicas\ndo coração",
    
    str_detect(grupo_limpo, "Doenças cerebrovasculares") ~
      "Doenças\ncerebrovasculares",
    
    str_detect(grupo_limpo, "Influenza \\[gripe\\] e pneumonia") ~
      "Influenza e\npneumonia",
    
    str_detect(grupo_limpo, "Outras formas de doença do coração") ~
      "Outras doenças\ndo coração",
    
    str_detect(grupo_limpo, "Doenças crônicas das vias aéreas inferiores") ~
      "Doenças crônicas das\nvias aéreas inferiores",
    
    str_detect(grupo_limpo, "Doenças hipertensivas") ~
      "Doenças\nhipertensivas",
    
    str_detect(grupo_limpo, "Diabetes mellitus") ~
      "Diabetes mellitus",
    
    str_detect(grupo_limpo, "Agressões") ~
      "Agressões",
    
    str_detect(grupo_limpo, "Outras doenças do aparelho urinário") ~
      "Outras doenças do\naparelho urinário",
    
    str_detect(grupo_limpo, "Outras doenças degenerativas do sistema nervoso") ~
      "Outras doenças degenerativas\ndo sistema nervoso",
    
    str_detect(grupo_limpo, "Neoplasias \\[tumores\\].*aparelho respiratório") ~
      "Neoplasias malignas\ndo aparelho respiratório",
    
    str_detect(grupo_limpo, "Neoplasias \\[tumores\\].*declaradas ou presumidas como primárias") ~
      "Neoplasias malignas\nlocalizações diversas",
    
    str_detect(grupo_limpo, "Neoplasias \\[tumores\\]") ~
      "Neoplasias malignas",
    
    TRUE ~ str_wrap(grupo_limpo, width = 38)
  )
}

salvar_grafico <- function(grafico, arquivo_png, arquivo_pdf, largura = 12, altura = 8, dpi = 320) {
  dir.create(dirname(arquivo_png), recursive = TRUE, showWarnings = FALSE)
  dir.create(dirname(arquivo_pdf), recursive = TRUE, showWarnings = FALSE)

  ggsave(
    filename = arquivo_png,
    plot = grafico,
    width = largura,
    height = altura,
    units = "in",
    dpi = dpi,
    bg = "white",
    limitsize = FALSE
  )

  ggsave(
    filename = arquivo_pdf,
    plot = grafico,
    width = largura,
    height = altura,
    units = "in",
    bg = "white",
    limitsize = FALSE
  )
}
