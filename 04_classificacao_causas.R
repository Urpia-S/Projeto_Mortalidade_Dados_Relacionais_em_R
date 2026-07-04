# 04_classificacao_causas.R
# Classificação da causa básica de morte

DIR_R <- dirname(rstudioapi::getActiveDocumentContext()$path)
source(file.path(DIR_R, "03_validacao_geografica.R"), encoding = "UTF-8")

# ---------------------------------
# 1. Preparação dos códigos CID-10
# Observação:
# CAUSABAS pode ter mais caracteres do que os códigos inicial e final dos
# agrupamentos de CID_agrupado.csv. Por isso, a classificação usa os três
# primeiros caracteres da causa básica padronizada, no formato letra + dois
# dígitos, e compara esse código com os intervalos codini-codfim.

calcular_ordem_cid <- function(codigo) {
  codigo_chr <- str_to_upper(as.character(codigo))
  codigo_chr <- str_replace_all(codigo_chr, "[^A-Z0-9]", "")
  codigo_chr <- str_sub(codigo_chr, 1, 3)
  
  letra <- str_sub(codigo_chr, 1, 1)
  numero <- suppressWarnings(as.integer(str_sub(codigo_chr, 2, 3)))
  
  case_when(
    is.na(codigo_chr) | codigo_chr == "" ~ NA_real_,
    is.na(match(letra, LETTERS)) ~ NA_real_,
    is.na(numero) ~ NA_real_,
    TRUE ~ match(letra, LETTERS) * 1000 + numero
  )
}

causas_unicas <- sim_validado %>%
  distinct(CAUSABAS_padronizada) %>%
  mutate(
    cid_chave = str_sub(CAUSABAS_padronizada, 1, 3),
    cid_ordem = calcular_ordem_cid(CAUSABAS_padronizada)
  )

cid_agrupado_tratado <- cid_agrupado %>%
  mutate(
    codini_padronizado = str_replace_all(str_to_upper(as.character(codini)), "[^A-Z0-9]", ""),
    codfim_padronizado = str_replace_all(str_to_upper(as.character(codfim)), "[^A-Z0-9]", ""),
    codini_ordem = calcular_ordem_cid(codini_padronizado),
    codfim_ordem = calcular_ordem_cid(codfim_padronizado),
    grupo_causa = nome
  ) %>%
  filter(
    !is.na(codini_ordem),
    !is.na(codfim_ordem)
  ) %>%
  select(
    codini_padronizado,
    codfim_padronizado,
    codini_ordem,
    codfim_ordem,
    grupo_causa
  )


# ----------------------------------------------------------
# 2. Classificação das causas básicas por intervalo CID-10
# Cada CID único da base SIM é comparado com todos os intervalos existentes em
# CID_agrupado.csv.


causas_classificadas_detalhadas <- causas_unicas %>%
  filter(
    !is.na(CAUSABAS_padronizada),
    !is.na(cid_ordem)
  ) %>%
  mutate(chave_join = 1) %>%
  inner_join(
    cid_agrupado_tratado %>%
      mutate(chave_join = 1),
    by = "chave_join",
    relationship = "many-to-many"
  ) %>%
  filter(
    cid_ordem >= codini_ordem,
    cid_ordem <= codfim_ordem
  ) %>%
  select(
    CAUSABAS_padronizada,
    cid_chave,
    cid_ordem,
    codini_padronizado,
    codfim_padronizado,
    codini_ordem,
    codfim_ordem,
    grupo_causa
  ) %>%
  arrange(
    CAUSABAS_padronizada,
    codini_ordem,
    codfim_ordem,
    grupo_causa
  )

causas_classificadas <- causas_classificadas_detalhadas %>%
  group_by(CAUSABAS_padronizada, cid_chave) %>%
  summarise(
    n_classificacoes_grupo = n_distinct(grupo_causa),
    n_intervalos_encontrados = n_distinct(
      paste0(codini_padronizado, "-", codfim_padronizado)
    ),
    grupo_causa = paste(unique(grupo_causa), collapse = " | "),
    intervalos_cid_classificacao = paste(
      unique(paste0(codini_padronizado, "-", codfim_padronizado)),
      collapse = " | "
    ),
    classificacao_multipla = n_classificacoes_grupo > 1,
    .groups = "drop"
  )

# ------------------------------------------
# 3. Aplicação da classificação na base SIM


sim_causas <- sim_validado %>%
  left_join(
    causas_classificadas,
    by = "CAUSABAS_padronizada"
  ) %>%
  mutate(
    grupo_causa = case_when(
      is.na(CAUSABAS_padronizada) ~ "Causa básica ausente",
      is.na(grupo_causa) ~ "Não classificada",
      TRUE ~ grupo_causa
    ),
    classificacao_multipla = case_when(
      grupo_causa %in% c("Causa básica ausente", "Não classificada") ~ FALSE,
      is.na(classificacao_multipla) ~ FALSE,
      TRUE ~ classificacao_multipla
    ),
    n_classificacoes_grupo = case_when(
      grupo_causa %in% c("Causa básica ausente", "Não classificada") ~ 0L,
      is.na(n_classificacoes_grupo) ~ 0L,
      TRUE ~ as.integer(n_classificacoes_grupo)
    ),
    n_intervalos_encontrados = case_when(
      grupo_causa %in% c("Causa básica ausente", "Não classificada") ~ 0L,
      is.na(n_intervalos_encontrados) ~ 0L,
      TRUE ~ as.integer(n_intervalos_encontrados)
    )
  )


# ------------------------------------------
# 4. Indicadores de grupos de causas por UF


indicadores_causas <- sim_causas %>%
  count(NO_UF, grupo_causa, name = "n_obitos") %>%
  group_by(NO_UF) %>%
  mutate(
    pct_uf = round(n_obitos / sum(n_obitos) * 100, 2)
  ) %>%
  ungroup() %>%
  arrange(NO_UF, desc(n_obitos))

# -----------------------------------------------------------------------------
# 6. CIDs não classificados
# -----------------------------------------------------------------------------
# Observação:
# A tabela CID.csv é usada apenas como apoio para tentar descrever códigos
# individuais não classificados. Ela não substitui a classificação por intervalos
# realizada com CID_agrupado.csv.


cid_individual <- cid %>%
  mutate(
    COD_padronizado = str_replace_all(str_to_upper(as.character(COD)), "[^A-Z0-9]", ""),
    nome_cid_individual = nome
  ) %>%
  select(COD_padronizado, nome_cid_individual) %>%
  distinct()

cid_nao_classificados <- sim_causas %>%
  filter(
    grupo_causa == "Não classificada",
    !is.na(CAUSABAS_padronizada)
  ) %>%
  count(CAUSABAS_padronizada, name = "n_registros") %>%
  mutate(
    cid_chave = str_sub(CAUSABAS_padronizada, 1, 3)
  ) %>%
  left_join(
    cid_individual,
    by = c("CAUSABAS_padronizada" = "COD_padronizado")
  ) %>%
  arrange(desc(n_registros), CAUSABAS_padronizada)


# -----------------------------------------------------------------------------
# 7. Tabela de conferência da classificação de causas

resumo_classificacao_causas <- sim_causas %>%
  mutate(
    situacao_classificacao = case_when(
      grupo_causa == "Causa básica ausente" ~ "Causa básica ausente",
      grupo_causa == "Não classificada" ~ "Não classificada",
      classificacao_multipla ~ "Classificada em múltiplos grupos",
      TRUE ~ "Classificada em grupo único"
    )
  ) %>%
  count(situacao_classificacao, name = "n_registros") %>%
  mutate(pct = round(n_registros / sum(n_registros) * 100, 2)) %>%
  arrange(desc(n_registros))

# --------------------------------------
# 7.1 CIDs com múltiplas classificações
# Tabela de apoio com códigos CID que foram enquadrados em mais de um grupo
# da tabela CID_agrupado.csv.

cid_com_multiplas_classificacoes <- causas_classificadas %>%
  filter(classificacao_multipla) %>%
  arrange(desc(n_classificacoes_grupo), CAUSABAS_padronizada) %>%
  select(
    CAUSABAS_padronizada,
    cid_chave,
    n_classificacoes_grupo,
    n_intervalos_encontrados,
    grupo_causa,
    intervalos_cid_classificacao
  )
# ------------------------------------
# 8. Salvamento dos arquivos de causas


criar_diretorios_saida()

saveRDS(
  sim_causas,
  file.path(DIR_BASES_PROCESSADAS, "sim_causas.rds")
)

write_csv(
  indicadores_causas,
  file.path(DIR_INDICADORES, "indicadores_causas.csv")
)

write_csv(
  cid_nao_classificados,
  file.path(DIR_TABELAS_RESULTADO, "cid_nao_classificados.csv")
)

write_csv(
  cid_com_multiplas_classificacoes,
  file.path(DIR_TABELAS_RESULTADO, "cid_com_multiplas_classificacoes.csv")
)

write_csv(
  resumo_classificacao_causas,
  file.path(DIR_TABELAS_RESULTADO, "resumo_classificacao_causas.csv")
)

