# 03_validacao_geografica.R
# Validação geográfica e pareamento municipal

DIR_R <- dirname(rstudioapi::getActiveDocumentContext()$path)
source(file.path(DIR_R, "02_tratamento.R"), encoding = "UTF-8")



# ---------------------------------------------
# 1. Preparação da tabela de municípios do IBGE
# Observação:
# A base municipios_ibge.csv usa o código municipal completo do IBGE, com 7
# dígitos. Na base SIM, CODMUNOCOR e CODMUNRES aparecem no padrão de 6 dígitos.
# Por isso, a chave municipal usada para pareamento será formada pelos 6
# primeiros dígitos do código IBGE.


municipios_ibge_tratado <- municipios_ibge %>%
  mutate(
    CO_MUNICIPIO_IBGE = str_replace_all(as.character(CO_MUNICIPIO_IBGE), "[^0-9]", ""),
    CO_MUNICIPIO_IBGE_6 = str_sub(CO_MUNICIPIO_IBGE, 1, 6),
    CO_UF_IBGE = str_sub(CO_MUNICIPIO_IBGE, 1, 2)
  ) %>%
  distinct(
    CO_MUNICIPIO_IBGE,
    CO_MUNICIPIO_IBGE_6,
    CO_UF_IBGE,
    NO_MUNICIPIO
  )

# Confere se a chave municipal de 6 dígitos ficou única na base auxiliar.
# Se esta tabela vier vazia, não há duplicidade de chave na tabela de municípios.
chaves_municipios_ibge_duplicadas <- municipios_ibge_tratado %>%
  count(CO_MUNICIPIO_IBGE_6, name = "n_municipios_com_mesma_chave") %>%
  filter(n_municipios_com_mesma_chave > 1) %>%
  left_join(
    municipios_ibge_tratado %>%
      select(
        CO_MUNICIPIO_IBGE_6,
        CO_MUNICIPIO_IBGE,
        CO_UF_IBGE,
        NO_MUNICIPIO
      ),
    by = "CO_MUNICIPIO_IBGE_6"
  ) %>%
  arrange(desc(n_municipios_com_mesma_chave), CO_MUNICIPIO_IBGE_6)

municipios_ocorrencia <- municipios_ibge_tratado %>%
  transmute(
    CODMUNOCOR_6 = CO_MUNICIPIO_IBGE_6,
    CO_MUNICIPIO_IBGE_OCOR = CO_MUNICIPIO_IBGE,
    NO_MUNICIPIO_OCOR = NO_MUNICIPIO
  )

municipios_residencia <- municipios_ibge_tratado %>%
  transmute(
    CODMUNRES_6 = CO_MUNICIPIO_IBGE_6,
    CO_MUNICIPIO_IBGE_RES = CO_MUNICIPIO_IBGE,
    NO_MUNICIPIO_RES = NO_MUNICIPIO
  )


# --------------------------------------------------------------------
# 2. Pareamento da base SIM com municípios de ocorrência e residência

n_linhas_antes_join <- nrow(sim_tratado)

sim_validado <- sim_tratado %>%
  left_join(municipios_ocorrencia, by = "CODMUNOCOR_6") %>%
  left_join(municipios_residencia, by = "CODMUNRES_6")

n_linhas_depois_join <- nrow(sim_validado)

validacao_integridade_join <- tibble(
  etapa = "Pareamento com municipios_ibge.csv",
  linhas_antes_join = n_linhas_antes_join,
  linhas_depois_join = n_linhas_depois_join,
  diferenca_linhas = n_linhas_depois_join - n_linhas_antes_join
) %>%
  mutate(
    status = case_when(
      diferenca_linhas == 0 ~ "Sucesso: join preservou o número de linhas",
      diferenca_linhas > 0 ~ "Atenção: join aumentou o número de linhas",
      diferenca_linhas < 0 ~ "Falha: join reduziu o número de linhas"
    )
  )


# -------------------------------------
# 3. Validação do pareamento municipal


n_total <- nrow(sim_validado)

validacao_municipios <- bind_rows(
  tibble(
    tipo_municipio = "Ocorrência",
    variavel_codigo_sim = "CODMUNOCOR",
    variavel_chave_usada = "CODMUNOCOR_6",
    total_registros = n_total,
    registros_com_codigo = sum(!is.na(sim_validado$CODMUNOCOR_6)),
    registros_pareados = sum(!is.na(sim_validado$NO_MUNICIPIO_OCOR)),
    registros_sem_pareamento = sum(!is.na(sim_validado$CODMUNOCOR_6) & is.na(sim_validado$NO_MUNICIPIO_OCOR)),
    registros_sem_codigo = sum(is.na(sim_validado$CODMUNOCOR_6))
  ),
  tibble(
    tipo_municipio = "Residência",
    variavel_codigo_sim = "CODMUNRES",
    variavel_chave_usada = "CODMUNRES_6",
    total_registros = n_total,
    registros_com_codigo = sum(!is.na(sim_validado$CODMUNRES_6)),
    registros_pareados = sum(!is.na(sim_validado$NO_MUNICIPIO_RES)),
    registros_sem_pareamento = sum(!is.na(sim_validado$CODMUNRES_6) & is.na(sim_validado$NO_MUNICIPIO_RES)),
    registros_sem_codigo = sum(is.na(sim_validado$CODMUNRES_6))
  )
) %>%
  mutate(
    pct_pareados = round(registros_pareados / total_registros * 100, 2),
    pct_sem_pareamento = round(registros_sem_pareamento / total_registros * 100, 2),
    pct_sem_codigo = round(registros_sem_codigo / total_registros * 100, 2),
    status_pareamento = case_when(
      registros_sem_pareamento == 0 & registros_sem_codigo == 0 ~ "Sucesso completo",
      registros_sem_pareamento == 0 & registros_sem_codigo > 0 ~ "Sucesso no cruzamento; há registros sem código",
      registros_sem_pareamento > 0 ~ "Falha parcial: há códigos não encontrados na tabela de municípios"
    )
  )

# Tabelas de diagnóstico: códigos que existiam no SIM, mas não foram encontrados
# na tabela municipios_ibge.csv após a padronização para 6 dígitos.
municipios_ocorrencia_nao_pareados <- sim_validado %>%
  filter(!is.na(CODMUNOCOR_6), is.na(NO_MUNICIPIO_OCOR)) %>%
  count(
    NO_UF,
    CO_UF,
    CODMUNOCOR,
    CODMUNOCOR_6,
    name = "n_registros"
  ) %>%
  mutate(
    problema = "Código de município de ocorrência não encontrado em municipios_ibge.csv"
  ) %>%
  arrange(desc(n_registros), NO_UF, CODMUNOCOR_6)

municipios_residencia_nao_pareados <- sim_validado %>%
  filter(!is.na(CODMUNRES_6), is.na(NO_MUNICIPIO_RES)) %>%
  mutate(
    CO_UF_RES_INFERIDA = str_sub(CODMUNRES_6, 1, 2)
  ) %>%
  count(
    NO_UF,
    CO_UF,
    CO_UF_RES_INFERIDA,
    CODMUNRES,
    CODMUNRES_6,
    name = "n_registros"
  ) %>%
  mutate(
    problema = "Código de município de residência não encontrado em municipios_ibge.csv",
    observacao = "NO_UF e CO_UF representam UF de ocorrência, não necessariamente UF de residência"
  ) %>%
  arrange(desc(n_registros), NO_UF, CODMUNRES_6)

municipios_ocorrencia_sem_codigo <- sim_validado %>%
  filter(is.na(CODMUNOCOR_6)) %>%
  count(
    NO_UF,
    CO_UF,
    CODMUNOCOR,
    name = "n_registros"
  ) %>%
  mutate(
    problema = "Registro sem código de município de ocorrência padronizado"
  ) %>%
  arrange(desc(n_registros), NO_UF)

municipios_residencia_sem_codigo <- sim_validado %>%
  filter(is.na(CODMUNRES_6)) %>%
  count(
    NO_UF,
    CO_UF,
    CODMUNRES,
    name = "n_registros"
  ) %>%
  mutate(
    problema = "Registro sem código de município de residência padronizado",
    observacao = "NO_UF e CO_UF representam UF de ocorrência, não necessariamente UF de residência"
  ) %>%
  arrange(desc(n_registros), NO_UF)

# Amostra de registros individuais não pareados para inspeção manual.
# A amostra evita abrir bases grandes apenas para entender o problema.
amostra_registros_municipios_nao_pareados <- bind_rows(
  sim_validado %>%
    filter(!is.na(CODMUNOCOR_6), is.na(NO_MUNICIPIO_OCOR)) %>%
    mutate(
      tipo_municipio = "Ocorrência",
      codigo_original = as.character(CODMUNOCOR),
      chave_6 = CODMUNOCOR_6
    ) %>%
    select(
      any_of(c(
        "tipo_municipio", "contador", "NO_UF", "CO_UF",
        "codigo_original", "chave_6",
        "DTOBITO", "DTOBITO_data", "SEXO", "RACACOR",
        "CAUSABAS", "CAUSABAS_padronizada"
      ))
    ) %>%
    slice_head(n = 50),
  sim_validado %>%
    filter(!is.na(CODMUNRES_6), is.na(NO_MUNICIPIO_RES)) %>%
    mutate(
      tipo_municipio = "Residência",
      codigo_original = as.character(CODMUNRES),
      chave_6 = CODMUNRES_6
    ) %>%
    select(
      any_of(c(
        "tipo_municipio", "contador", "NO_UF", "CO_UF",
        "codigo_original", "chave_6",
        "DTOBITO", "DTOBITO_data", "SEXO", "RACACOR",
        "CAUSABAS", "CAUSABAS_padronizada"
      ))
    ) %>%
    slice_head(n = 50)
)


# ------------------------------------------------------
# 4. Comparação dos totais por UF com a tabela geos.csv
# Observação:
# geos.csv contém múltiplos níveis geográficos. Para comparar UF, filtramos
# somente linhas de 2023 em que há UF preenchida e município/região
# metropolitana não estão preenchidos. Isso evita dupla contagem.


totais_uf_sim <- sim_validado %>%
  count(NO_UF, CO_UF, name = "total_sim")

geos_uf_2023 <- geos %>%
  mutate(
    numero_linhas = suppressWarnings(as.numeric(numero_linhas)),
    ano = as.character(ano),
    uf = na_if(str_squish(as.character(uf)), ""),
    rm = na_if(str_squish(as.character(rm)), ""),
    cidade = na_if(str_squish(as.character(cidade)), ""),
    plan = na_if(str_squish(as.character(plan)), "")
  ) %>%
  filter(
    ano == "2023",
    !is.na(uf),
    is.na(rm),
    is.na(cidade),
    plan == "sim",
    uf %in% unique(sim_validado$NO_UF)
  ) %>%
  transmute(
    NO_UF = uf,
    total_geos = numero_linhas
  )

validacao_geos <- totais_uf_sim %>%
  left_join(geos_uf_2023, by = "NO_UF") %>%
  mutate(
    diferenca_sim_geos = total_sim - total_geos,
    pct_diferenca_sim_geos = round(diferenca_sim_geos / total_geos * 100, 4),
    validacao = case_when(
      is.na(total_geos) ~ "UF não encontrada em geos.csv",
      diferenca_sim_geos == 0 ~ "Total compatível",
      TRUE ~ "Total divergente"
    )
  ) %>%
  arrange(NO_UF)

geos_uf_incompativeis <- validacao_geos %>%
  filter(validacao != "Total compatível") %>%
  arrange(desc(abs(diferenca_sim_geos)))


# ------------------------------------------------------
# 5. Tabela auxiliar de totais municipais de ocorrência


totais_municipios_ocorrencia <- sim_validado %>%
  count(
    NO_UF,
    CODMUNOCOR_6,
    CO_MUNICIPIO_IBGE_OCOR,
    NO_MUNICIPIO_OCOR,
    name = "total_obitos_ocorrencia"
  ) %>%
  arrange(NO_UF, desc(total_obitos_ocorrencia))


# -----------------------------------------
# 6. Painel-resumo da validação geográfica


validacao_geografica_status <- bind_rows(
  tibble(
    validacao = "Integridade do join",
    status = validacao_integridade_join$status,
    registros_afetados = abs(validacao_integridade_join$diferenca_linhas),
    detalhe = paste0(
      "Linhas antes: ", validacao_integridade_join$linhas_antes_join,
      "; linhas depois: ", validacao_integridade_join$linhas_depois_join,
      "; diferença: ", validacao_integridade_join$diferenca_linhas, "."
    )
  ),
  validacao_municipios %>%
    transmute(
      validacao = paste0("Pareamento municipal - ", tipo_municipio),
      status = status_pareamento,
      registros_afetados = registros_sem_pareamento,
      detalhe = paste0(
        registros_pareados, " de ", total_registros,
        " registros pareados (", pct_pareados, "%); ",
        registros_sem_pareamento, " com código, mas sem correspondência; ",
        registros_sem_codigo, " sem código."
      )
    ),
  tibble(
    validacao = "Comparação UF SIM x geos.csv",
    status = case_when(
      all(validacao_geos$validacao == "Total compatível") ~ "Sucesso: totais por UF compatíveis",
      any(validacao_geos$validacao == "UF não encontrada em geos.csv") ~ "Falha parcial: há UF não encontrada em geos.csv",
      any(validacao_geos$validacao == "Total divergente") ~ "Falha parcial: há divergência nos totais por UF",
      TRUE ~ "Verificar"
    ),
    registros_afetados = sum(abs(validacao_geos$diferenca_sim_geos), na.rm = TRUE),
    detalhe = paste0(
      sum(validacao_geos$validacao == "Total compatível", na.rm = TRUE),
      " UF(s) compatíveis; ",
      sum(validacao_geos$validacao == "Total divergente", na.rm = TRUE),
      " UF(s) divergentes; ",
      sum(validacao_geos$validacao == "UF não encontrada em geos.csv", na.rm = TRUE),
      " UF(s) não encontradas."
    )
  ),
  tibble(
    validacao = "Unicidade da chave municipal IBGE de 6 dígitos",
    status = case_when(
      nrow(chaves_municipios_ibge_duplicadas) == 0 ~ "Sucesso: nenhuma chave duplicada",
      TRUE ~ "Atenção: há chaves duplicadas na tabela de municípios"
    ),
    registros_afetados = nrow(chaves_municipios_ibge_duplicadas),
    detalhe = paste0(
      nrow(chaves_municipios_ibge_duplicadas),
      " linha(s) na tabela de chaves duplicadas."
    )
  )
)

print(validacao_geografica_status)
print(validacao_municipios)
print(validacao_geos)

if (nrow(geos_uf_incompativeis) > 0) {
  cat("\n\nATENÇÃO: foram encontradas divergências entre SIM e geos.csv:\n")
  print(geos_uf_incompativeis)
}

if (nrow(municipios_ocorrencia_nao_pareados) > 0) {
  cat("\n\nATENÇÃO: códigos de município de ocorrência não pareados:\n")
  print(head(municipios_ocorrencia_nao_pareados, 20))
}

if (nrow(municipios_residencia_nao_pareados) > 0) {
  cat("\n\nATENÇÃO: códigos de município de residência não pareados:\n")
  print(head(municipios_residencia_nao_pareados, 20))
}

if (nrow(chaves_municipios_ibge_duplicadas) > 0) {
  cat("\n\nATENÇÃO: existem chaves municipais de 6 dígitos duplicadas na base do IBGE:\n")
  print(head(chaves_municipios_ibge_duplicadas, 20))
}


# --------------------------------------------------
# 7. Salvamento dos arquivos de validação geográfica


criar_diretorios_saida()

saveRDS(
  sim_validado,
  file.path(DIR_BASES_PROCESSADAS, "sim_validado.rds")
)

write_csv(
  validacao_geografica_status,
  file.path(DIR_VALIDACOES, "validacao_geografica_status.csv")
)

write_csv(
  validacao_integridade_join,
  file.path(DIR_VALIDACOES, "validacao_integridade_join.csv")
)

write_csv(
  validacao_geos,
  file.path(DIR_VALIDACOES, "validacao_geos.csv")
)

write_csv(
  geos_uf_incompativeis,
  file.path(DIR_VALIDACOES, "geos_uf_incompativeis.csv")
)

write_csv(
  validacao_municipios,
  file.path(DIR_VALIDACOES, "validacao_municipios.csv")
)

write_csv(
  chaves_municipios_ibge_duplicadas,
  file.path(DIR_VALIDACOES, "chaves_municipios_ibge_duplicadas.csv")
)

write_csv(
  municipios_ocorrencia_nao_pareados,
  file.path(DIR_VALIDACOES, "municipios_ocorrencia_nao_pareados.csv")
)

write_csv(
  municipios_residencia_nao_pareados,
  file.path(DIR_VALIDACOES, "municipios_residencia_nao_pareados.csv")
)

write_csv(
  municipios_ocorrencia_sem_codigo,
  file.path(DIR_VALIDACOES, "municipios_ocorrencia_sem_codigo.csv")
)

write_csv(
  municipios_residencia_sem_codigo,
  file.path(DIR_VALIDACOES, "municipios_residencia_sem_codigo.csv")
)

write_csv(
  amostra_registros_municipios_nao_pareados,
  file.path(DIR_VALIDACOES, "amostra_registros_municipios_nao_pareados.csv")
)

write_csv(
  totais_municipios_ocorrencia,
  file.path(DIR_VALIDACOES, "totais_municipios_ocorrencia.csv")
)
