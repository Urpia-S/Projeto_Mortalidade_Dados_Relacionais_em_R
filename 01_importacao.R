# 01_importacao_inspecao.R
# Importação e inspeção inicial das bases

DIR_R <- dirname(rstudioapi::getActiveDocumentContext()$path)
source(file.path(DIR_R, "00_config.R"), encoding = "UTF-8")

# ----------------------------------
# 1. Verificar estrutura do projeto


verificar_estrutura_projeto()

# -----------------------------------------------------------------------
# 2. Importar bases
# Observação:
# As bases são importadas inicialmente como texto para preservar códigos,
# zeros à esquerda e chaves territoriais. A conversão de tipos será feita
# apenas quando necessário nos scripts de tratamento.


sim <- ler_csv_projeto(ARQ_SIM)

geos <- ler_csv_projeto(ARQ_GEOS)

cid_agrupado <- ler_csv_projeto(ARQ_CID_AGRUPADO)

cid <- ler_csv_projeto(ARQ_CID)

vars_label <- ler_csv_projeto(ARQ_VARS_LABEL)

municipios_ibge <- ler_csv_projeto(ARQ_MUNICIPIOS_IBGE)

# Padronização simples dos nomes da tabela de municípios.
# O arquivo recebido usa "codigo" e "nome".
municipios_ibge <- municipios_ibge %>%
  rename(
    CO_MUNICIPIO_IBGE = codigo,
    NO_MUNICIPIO = nome
  )

# O arquivo DTB 2025 será usado em etapa posterior, se necessário.

# --------------------------------------------
# 3. Inspeção inicial das dimensões das bases


resumo_bases <- bind_rows(
  resumo_base(sim, "sim_2023_sp_ba_sc"),
  resumo_base(geos, "geos"),
  resumo_base(cid_agrupado, "CID_agrupado"),
  resumo_base(cid, "CID"),
  resumo_base(vars_label, "vars_label"),
  resumo_base(municipios_ibge, "municipios_ibge")
)

print(resumo_bases)

write_csv(
  resumo_bases,
  file.path(DIR_DICIONARIOS, "resumo_bases.csv")
)

# --------------------------------------------------------------
# 4. Variáveis principais da base SIM para inspeção de qualidade


variaveis_principais_sim <- c(
  "contador",
  "DTOBITO",
  "ANO",
  "TIPOBITO",
  "IDADE",
  "SEXO",
  "RACACOR",
  "ESTCIV",
  "ESC",
  "ESC2010",
  "LOCOCOR",
  "CAUSABAS",
  "CIRCOBITO",
  "ACIDTRAB",
  "CODMUNRES",
  "CODMUNOCOR",
  "CO_UF",
  "NO_UF"
)

qualidade_dados <- qualidade_variaveis(
  dados = sim,
  nome_base = "sim_2023_sp_ba_sc",
  variaveis = variaveis_principais_sim
)

print(qualidade_dados)

write_csv(
  qualidade_dados,
  file.path(DIR_DICIONARIOS, "qualidade_dados.csv")
)

# ----------------------------------------------------
# 5. Tipos importados e tipos esperados no dicionário


tipos_variaveis_sim <- qualidade_variaveis(
  dados = sim,
  nome_base = "sim_2023_sp_ba_sc",
  variaveis = names(sim)
) %>%
  select(
    variavel,
    classe_importada,
    n_ausentes,
    pct_ausentes,
    n_distintos
  ) %>%
  left_join(
    vars_label %>%
      rename(
        variavel = var,
        tipo_esperado_dicionario = Tipo,
        categoria_dicionario = Categoria
      ),
    by = "variavel"
  )

write_csv(
  tipos_variaveis_sim,
  file.path(DIR_DICIONARIOS, "tipos_variaveis_sim.csv")
)

# --------------------------------------------------
# 6. Conferências iniciais de categorias importantes


categorias_sexo <- sim %>%
  count(SEXO, name = "n") %>%
  mutate(pct = round(n / sum(n) * 100, 2)) %>%
  arrange(desc(n))

categorias_racacor <- sim %>%
  count(RACACOR, name = "n") %>%
  mutate(pct = round(n / sum(n) * 100, 2)) %>%
  arrange(desc(n))

categorias_uf <- sim %>%
  count(NO_UF, CO_UF, name = "n") %>%
  mutate(pct = round(n / sum(n) * 100, 2)) %>%
  arrange(desc(n))

write_csv(
  categorias_sexo,
  file.path(DIR_DICIONARIOS, "categorias_sexo.csv")
)

write_csv(
  categorias_racacor,
  file.path(DIR_DICIONARIOS, "categorias_racacor.csv")
)

write_csv(
  categorias_uf,
  file.path(DIR_DICIONARIOS, "categorias_uf_ocorrencia.csv")
)

