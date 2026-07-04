# 07_causas_externas.R
# Causas externas, mortes não naturais e circunstâncias do óbito

DIR_R <- dirname(rstudioapi::getActiveDocumentContext()$path)
source(file.path(DIR_R, "05_indicadores.R"), encoding = "UTF-8")


# -----------------------------------------------------------------------------
# 1. Classificação dos critérios de causas externas e mortes não naturais
# Observação:
# O critério principal usa CAUSABAS iniciada por V, W, X ou Y, conforme o
# capítulo de causas externas da CID-10. CIRCOBITO e ACIDTRAB são usados como
# evidências complementares. LOCOCOR descreve o local do óbito, mas não é usado
# sozinho para classificar causa externa.


sim_causas_externas <- sim_causas %>%
  mutate(
    causa_externa_cid = str_sub(CAUSABAS_padronizada, 1, 1) %in% c("V", "W", "X", "Y"),

    CIRCOBITO_chr = str_squish(as.character(CIRCOBITO)),
    circobito_tratado = case_when(
      CIRCOBITO_chr %in% c("1", "Acidente", "acidente") ~ "Acidente",
      CIRCOBITO_chr %in% c("2", "Suicídio", "Suicidio", "suicídio", "suicidio") ~ "Suicídio",
      CIRCOBITO_chr %in% c("3", "Homicídio", "Homicidio", "homicídio", "homicidio") ~ "Homicídio",
      CIRCOBITO_chr %in% c("4", "Outros", "outros", "Outro", "outro") ~ "Outros",
      CIRCOBITO_chr %in% c("9", "Ignorado", "ignorado", "Ignorada", "ignorada") ~ "Ignorado",
      is.na(CIRCOBITO_chr) | CIRCOBITO_chr == "" ~ "Não preenchido",
      TRUE ~ "Valor não previsto"
    ),

    morte_nao_natural_circ = circobito_tratado %in% c(
      "Acidente",
      "Suicídio",
      "Homicídio",
      "Outros"
    ),

    ACIDTRAB_chr = str_squish(as.character(ACIDTRAB)),
    acidtrab_tratado = case_when(
      ACIDTRAB_chr %in% c("1", "Sim", "sim") ~ "Sim",
      ACIDTRAB_chr %in% c("2", "Não", "Nao", "não", "nao") ~ "Não",
      ACIDTRAB_chr %in% c("9", "Ignorado", "ignorado", "Ignorada", "ignorada") ~ "Ignorado",
      is.na(ACIDTRAB_chr) | ACIDTRAB_chr == "" ~ "Não preenchido",
      TRUE ~ "Valor não previsto"
    ),

    acidente_trabalho = acidtrab_tratado == "Sim",

    causa_externa_ou_nao_natural = causa_externa_cid |
      morte_nao_natural_circ |
      acidente_trabalho,

    criterio_causa_externa = case_when(
      causa_externa_cid & morte_nao_natural_circ & acidente_trabalho ~
        "CID externo + CIRCOBITO não natural + ACIDTRAB sim",
      causa_externa_cid & morte_nao_natural_circ & !acidente_trabalho ~
        "CID externo + CIRCOBITO não natural",
      causa_externa_cid & !morte_nao_natural_circ & acidente_trabalho ~
        "CID externo + ACIDTRAB sim",
      !causa_externa_cid & morte_nao_natural_circ & acidente_trabalho ~
        "CIRCOBITO não natural + ACIDTRAB sim",
      causa_externa_cid & !morte_nao_natural_circ & !acidente_trabalho ~
        "CID externo",
      !causa_externa_cid & morte_nao_natural_circ & !acidente_trabalho ~
        "CIRCOBITO não natural",
      !causa_externa_cid & !morte_nao_natural_circ & acidente_trabalho ~
        "ACIDTRAB sim",
      TRUE ~ "Não classificado como causa externa ou morte não natural"
    ),

    divergencia_cid_circ = case_when(
      causa_externa_cid & morte_nao_natural_circ ~
        "CID externo e CIRCOBITO não natural",
      causa_externa_cid & !morte_nao_natural_circ ~
        "CID externo sem CIRCOBITO não natural",
      !causa_externa_cid & morte_nao_natural_circ ~
        "CIRCOBITO não natural sem CID externo",
      TRUE ~ "Sem evidência nos dois critérios"
    )
  )


# -----------------------------------------------------------
# 2. Base filtrada de causas externas ou mortes não naturais

causas_externas <- sim_causas_externas %>%
  filter(causa_externa_ou_nao_natural) %>%
  select(
    any_of(c(
      "contador",
      "DTOBITO",
      "DTOBITO_data",
      "ano_obito",
      "mes_obito",
      "NO_UF",
      "CO_UF",
      "CODMUNOCOR_6",
      "CO_MUNICIPIO_IBGE_OCOR",
      "NO_MUNICIPIO_OCOR",
      "sexo_tratado",
      "raca_cor_tratada",
      "escolaridade_tratada",
      "idade_anos",
      "faixa_etaria",
      "CAUSABAS",
      "CAUSABAS_padronizada",
      "grupo_causa",
      "CIRCOBITO",
      "circobito_tratado",
      "ACIDTRAB",
      "acidtrab_tratado",
      "LOCOCOR",
      "local_ocorrencia_tratado",
      "causa_externa_cid",
      "morte_nao_natural_circ",
      "acidente_trabalho",
      "causa_externa_ou_nao_natural",
      "criterio_causa_externa",
      "divergencia_cid_circ"
    ))
  )


# ------------------------------
# 3. Resumo por UF de ocorrência

resumo_causas_externas_uf <- sim_causas_externas %>%
  group_by(NO_UF) %>%
  summarise(
    total_obitos = n(),
    n_causas_externas_ou_nao_naturais = sum(causa_externa_ou_nao_natural, na.rm = TRUE),
    pct_causas_externas_ou_nao_naturais = round(
      n_causas_externas_ou_nao_naturais / total_obitos * 100,
      2
    ),
    n_causa_externa_cid = sum(causa_externa_cid, na.rm = TRUE),
    n_morte_nao_natural_circ = sum(morte_nao_natural_circ, na.rm = TRUE),
    n_acidtrab_sim = sum(acidente_trabalho, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(desc(n_causas_externas_ou_nao_naturais))


# --------------------------------------
# 4. Perfil dos registros classificados


resumo_causas_externas_perfil <- causas_externas %>%
  count(
    NO_UF,
    sexo_tratado,
    raca_cor_tratada,
    faixa_etaria,
    name = "n_obitos"
  ) %>%
  group_by(NO_UF) %>%
  mutate(
    pct_uf = round(n_obitos / sum(n_obitos) * 100, 2)
  ) %>%
  ungroup() %>%
  arrange(NO_UF, desc(n_obitos))


# -----------------------------------------
# 5. Divergência entre CAUSABAS e CIRCOBITO


resumo_divergencia_causas_externas <- sim_causas_externas %>%
  count(
    NO_UF,
    divergencia_cid_circ,
    name = "n_registros"
  ) %>%
  group_by(NO_UF) %>%
  mutate(
    pct_uf = round(n_registros / sum(n_registros) * 100, 2)
  ) %>%
  ungroup() %>%
  arrange(NO_UF, desc(n_registros))


# --------------------------
# 6. Frequência de ACIDTRAB


resumo_acidtrab <- sim_causas_externas %>%
  count(
    NO_UF,
    acidtrab_tratado,
    name = "n_registros"
  ) %>%
  group_by(NO_UF) %>%
  mutate(
    pct_uf = round(n_registros / sum(n_registros) * 100, 2)
  ) %>%
  ungroup() %>%
  arrange(NO_UF, desc(n_registros))


# ---------------------------
# 7. Salvamento dos arquivos


saveRDS(
  sim_causas_externas,
  file.path(DIR_BASES_PROCESSADAS, "sim_causas_externas.rds")
)

write_csv(
  causas_externas,
  file.path(DIR_TABELAS_RESULTADO, "causas_externas.csv")
)

write_csv(
  resumo_causas_externas_uf,
  file.path(DIR_TABELAS_RESULTADO, "resumo_causas_externas_uf.csv")
)

write_csv(
  resumo_causas_externas_perfil,
  file.path(DIR_TABELAS_RESULTADO, "resumo_causas_externas_perfil.csv")
)

write_csv(
  resumo_divergencia_causas_externas,
  file.path(DIR_TABELAS_RESULTADO, "resumo_divergencia_causas_externas.csv")
)

write_csv(
  resumo_acidtrab,
  file.path(DIR_TABELAS_RESULTADO, "resumo_acidtrab.csv")
)
