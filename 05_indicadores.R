# 05_indicadores.R
# Indicadores descritivos

DIR_R <- dirname(rstudioapi::getActiveDocumentContext()$path)
source(file.path(DIR_R, "04_classificacao_causas.R"), encoding = "UTF-8")

# -----------------------------------
# 1. Indicadores por UF de ocorrência
# Observação:
# NO_UF representa a UF de ocorrência do óbito.


indicadores_uf <- sim_causas %>%
  count(NO_UF, CO_UF, name = "n_obitos") %>%
  mutate(
    pct_total = round(n_obitos / sum(n_obitos) * 100, 2)
  ) %>%
  arrange(desc(n_obitos))


# ------------------------------------
# 2. Distribuição por sexo e raça/cor


indicadores_sexo_raca <- sim_causas %>%
  count(
    NO_UF,
    sexo_tratado,
    raca_cor_tratada,
    name = "n_obitos"
  ) %>%
  group_by(NO_UF) %>%
  mutate(
    pct_uf = round(n_obitos / sum(n_obitos) * 100, 2)
  ) %>%
  ungroup() %>%
  arrange(NO_UF, sexo_tratado, desc(n_obitos))


# -------------------------------------------------
# 3. Distribuição por sexo, raça/cor e escolaridade


indicadores_sexo_raca_escolaridade <- sim_causas %>%
  count(
    NO_UF,
    sexo_tratado,
    raca_cor_tratada,
    escolaridade_tratada,
    name = "n_obitos"
  ) %>%
  group_by(NO_UF) %>%
  mutate(
    pct_uf = round(n_obitos / sum(n_obitos) * 100, 2)
  ) %>%
  ungroup() %>%
  arrange(NO_UF, sexo_tratado, raca_cor_tratada, desc(n_obitos))


# --------------------------------------------------
# 4. Distribuição por sexo, raça/cor e faixa etária


indicadores_sexo_raca_faixa_etaria <- sim_causas %>%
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
  arrange(NO_UF, sexo_tratado, raca_cor_tratada, desc(n_obitos))


# ----------------------------------------------------
# 5. Indicadores auxiliares para gráficos e relatório


indicadores_escolaridade_uf <- sim_causas %>%
  count(NO_UF, escolaridade_tratada, name = "n_obitos") %>%
  group_by(NO_UF) %>%
  mutate(
    pct_uf = round(n_obitos / sum(n_obitos) * 100, 2)
  ) %>%
  ungroup() %>%
  arrange(NO_UF, desc(n_obitos))

indicadores_faixa_etaria_uf <- sim_causas %>%
  count(NO_UF, faixa_etaria, name = "n_obitos") %>%
  group_by(NO_UF) %>%
  mutate(
    pct_uf = round(n_obitos / sum(n_obitos) * 100, 2)
  ) %>%
  ungroup() %>%
  arrange(NO_UF, desc(n_obitos))

indicadores_local_ocorrencia_uf <- sim_causas %>%
  count(NO_UF, local_ocorrencia_tratado, name = "n_obitos") %>%
  group_by(NO_UF) %>%
  mutate(
    pct_uf = round(n_obitos / sum(n_obitos) * 100, 2)
  ) %>%
  ungroup() %>%
  arrange(NO_UF, desc(n_obitos))


# ------------------------------------
# 6. Principais grupos de causa por UF


top_causas_uf <- indicadores_causas %>%
  group_by(NO_UF) %>%
  slice_max(
    order_by = n_obitos,
    n = 10,
    with_ties = FALSE
  ) %>%
  ungroup() %>%
  arrange(NO_UF, desc(n_obitos))


# ---------------------------------------------
# 7. Principais municípios de ocorrência por UF
# Observação:
# Esta tabela usa município de ocorrência do óbito.


top_municipios_ocorrencia_uf <- sim_causas %>%
  count(
    NO_UF,
    CO_MUNICIPIO_IBGE_OCOR,
    NO_MUNICIPIO_OCOR,
    name = "n_obitos"
  ) %>%
  group_by(NO_UF) %>%
  mutate(
    pct_uf = round(n_obitos / sum(n_obitos) * 100, 2),
    ranking_uf = min_rank(desc(n_obitos))
  ) %>%
  filter(ranking_uf <= 10) %>%
  ungroup() %>%
  arrange(NO_UF, ranking_uf, desc(n_obitos))


# -------------------------------
# 8. Resumo comparativo entre UFs


causa_principal_uf <- indicadores_causas %>%
  group_by(NO_UF) %>%
  slice_max(
    order_by = n_obitos,
    n = 1,
    with_ties = FALSE
  ) %>%
  ungroup() %>%
  transmute(
    NO_UF,
    grupo_causa_principal = grupo_causa,
    n_causa_principal = n_obitos,
    pct_causa_principal = pct_uf
  )

faixa_principal_uf <- indicadores_faixa_etaria_uf %>%
  group_by(NO_UF) %>%
  slice_max(
    order_by = n_obitos,
    n = 1,
    with_ties = FALSE
  ) %>%
  ungroup() %>%
  transmute(
    NO_UF,
    faixa_etaria_principal = faixa_etaria,
    n_faixa_etaria_principal = n_obitos,
    pct_faixa_etaria_principal = pct_uf
  )

resumo_comparativo_uf <- indicadores_uf %>%
  left_join(causa_principal_uf, by = "NO_UF") %>%
  left_join(faixa_principal_uf, by = "NO_UF") %>%
  arrange(desc(n_obitos))


# -----------------------------
# 9. Salvamento dos indicadores

write_csv(
  indicadores_uf,
  file.path(DIR_INDICADORES, "indicadores_uf.csv")
)

write_csv(
  indicadores_sexo_raca,
  file.path(DIR_INDICADORES, "indicadores_sexo_raca.csv")
)

write_csv(
  indicadores_sexo_raca_escolaridade,
  file.path(DIR_INDICADORES, "indicadores_sexo_raca_escolaridade.csv")
)

write_csv(
  indicadores_sexo_raca_faixa_etaria,
  file.path(DIR_INDICADORES, "indicadores_sexo_raca_faixa_etaria.csv")
)

write_csv(
  indicadores_escolaridade_uf,
  file.path(DIR_INDICADORES, "indicadores_escolaridade_uf.csv")
)

write_csv(
  indicadores_faixa_etaria_uf,
  file.path(DIR_INDICADORES, "indicadores_faixa_etaria_uf.csv")
)

write_csv(
  indicadores_local_ocorrencia_uf,
  file.path(DIR_INDICADORES, "indicadores_local_ocorrencia_uf.csv")
)

write_csv(
  top_causas_uf,
  file.path(DIR_INDICADORES, "top_causas_uf.csv")
)

write_csv(
  top_municipios_ocorrencia_uf,
  file.path(DIR_INDICADORES, "top_municipios_ocorrencia_uf.csv")
)

write_csv(
  resumo_comparativo_uf,
  file.path(DIR_INDICADORES, "resumo_comparativo_uf.csv"))
