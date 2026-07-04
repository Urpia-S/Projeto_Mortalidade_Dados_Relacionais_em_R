# 08_graficos_causas_externas.R
# Visualizações complementares de causas externas

DIR_R <- dirname(rstudioapi::getActiveDocumentContext()$path)
source(file.path(DIR_R, "07_causas_externas.R"), encoding = "UTF-8")


# Este script é complementar. Ele não substitui as tabelas do script 07.
# O objetivo é gerar visualizações sintéticas para a seção de causas externas,
# mortes não naturais, divergências entre critérios e preenchimento de ACIDTRAB.

ordem_uf <- c("Bahia", "Santa Catarina", "São Paulo")
ordem_faixa_etaria <- c(
  "Menor de 1 ano",
  "1 a 4 anos",
  "5 a 14 anos",
  "15 a 29 anos",
  "30 a 44 anos",
  "45 a 59 anos",
  "60 a 74 anos",
  "75 anos ou mais",
  "Ignorada",
  "Código não previsto"
)

# --------------------------------------------------------------
# 1. Percentual de causas externas ou mortes não naturais por UF

dados_g07_causas_externas_uf <- resumo_causas_externas_uf %>%
  mutate(
    NO_UF = factor(NO_UF, levels = ordem_uf)
  )

g07_causas_externas_uf <- dados_g07_causas_externas_uf %>%
  ggplot(aes(x = reorder(NO_UF, pct_causas_externas_ou_nao_naturais),
             y = pct_causas_externas_ou_nao_naturais,
             fill = NO_UF)) +
  geom_col(width = 0.68, show.legend = FALSE) +
  geom_text(
    aes(label = rotulo_percentual(pct_causas_externas_ou_nao_naturais)),
    hjust = -0.10,
    size = 3.8,
    color = "grey15"
  ) +
  coord_flip(clip = "off") +
  scale_fill_manual(values = paleta_uf, drop = FALSE) +
  scale_y_continuous(
    labels = rotulo_percentual,
    expand = expansion(mult = c(0, 0.18))
  ) +
  labs(
    title = "Causas externas ou mortes não naturais por Unidade da Federação",
    subtitle = "Critério amplo de classificação descritiva.",
    x = NULL,
    y = "Percentual dos registros da Unidade da Federação",
    caption = "Nota: critério descritivo."
  ) +
  tema_publicacao()


# ----------------------------------------------------------
# 2. Divergência entre causa básica e circunstância do óbito

dados_g08_divergencia <- resumo_divergencia_causas_externas %>%
  mutate(
    NO_UF = factor(NO_UF, levels = ordem_uf),
    divergencia_causa_circunstancia = case_when(
      divergencia_cid_circ == "CID externo e CIRCOBITO não natural" ~
        "Causa básica externa e circunstância não natural",
      divergencia_cid_circ == "CID externo sem CIRCOBITO não natural" ~
        "Causa básica externa sem circunstância não natural",
      divergencia_cid_circ == "CIRCOBITO não natural sem CID externo" ~
        "Circunstância não natural sem causa básica externa",
      divergencia_cid_circ == "Sem evidência nos dois critérios" ~
        "Sem evidência pelos dois critérios",
      TRUE ~ "Classificação não prevista"
    ),
    divergencia_causa_circunstancia = factor(
      divergencia_causa_circunstancia,
      levels = c(
        "Causa básica externa e circunstância não natural",
        "Causa básica externa sem circunstância não natural",
        "Circunstância não natural sem causa básica externa",
        "Sem evidência pelos dois critérios",
        "Classificação não prevista"
      )
    )
  )

g08_divergencia_cid_circ <- dados_g08_divergencia %>%
  ggplot(aes(x = NO_UF, y = pct_uf, fill = divergencia_causa_circunstancia)) +
  geom_col(width = 0.68, color = "white", linewidth = 0.15) +
  coord_flip() +
  scale_fill_manual(values = paleta_causas_externas, drop = FALSE) +
  scale_y_continuous(
    labels = rotulo_percentual,
    expand = expansion(mult = c(0, 0.02))
  ) +
  labs(
    title = "Concordância e divergência entre causa básica e circunstância do óbito",
    subtitle = "Composição percentual por Unidade da Federação.",
    x = NULL,
    y = "Percentual dos registros da Unidade da Federação",
    fill = "Situação da classificação",
    caption = "Nota: critérios relacionados, mas não equivalentes."
  ) +
  tema_publicacao() +
  theme(
    legend.text = element_text(size = 9),
    legend.title = element_text(size = 10)
  )

# ------------------------------------------
# 3. Frequência de preenchimento de ACIDTRAB


dados_g09_acidtrab <- resumo_acidtrab %>%
  mutate(
    NO_UF = factor(NO_UF, levels = ordem_uf),
    acidtrab_tratado = factor(
      acidtrab_tratado,
      levels = c("Sim", "Não", "Ignorado", "Não preenchido", "Valor não previsto")
    )
  )

g09_acidtrab <- dados_g09_acidtrab %>%
  ggplot(aes(x = NO_UF, y = pct_uf, fill = acidtrab_tratado)) +
  geom_col(width = 0.68, color = "white", linewidth = 0.15) +
  coord_flip() +
  scale_fill_manual(values = paleta_acidtrab, drop = FALSE) +
  scale_y_continuous(
    labels = rotulo_percentual,
    expand = expansion(mult = c(0, 0.02))
  ) +
  labs(
    title = "Preenchimento da informação sobre acidente de trabalho por Unidade da Federação",
    subtitle = "Composição percentual por Unidade da Federação.",
    x = NULL,
    y = "Percentual dos registros da Unidade da Federação",
    fill = "Relação com acidente de trabalho",
    caption = "Nota: ausências e ignorados devem ser reportados."
  ) +
  tema_publicacao()


# -----------------------------------------------------------------
# 4. Perfil etário dos registros classificados como causas externas


dados_g10_causas_externas_faixa <- causas_externas %>%
  count(NO_UF, faixa_etaria, name = "n_obitos") %>%
  group_by(NO_UF) %>%
  mutate(pct_uf = round(n_obitos / sum(n_obitos) * 100, 2)) %>%
  ungroup() %>%
  mutate(
    NO_UF = factor(NO_UF, levels = ordem_uf),
    faixa_etaria = factor(faixa_etaria, levels = ordem_faixa_etaria)
  )

g10_causas_externas_faixa <- dados_g10_causas_externas_faixa %>%
  ggplot(aes(x = faixa_etaria, y = pct_uf, group = NO_UF, color = NO_UF)) +
  geom_line(linewidth = 0.75) +
  geom_point(size = 2.2) +
  scale_color_manual(values = paleta_uf, drop = FALSE) +
  scale_y_continuous(
    labels = rotulo_percentual,
    expand = expansion(mult = c(0, 0.08))
  ) +
  labs(
    title = "Perfil etário das causas externas ou mortes não naturais",
    subtitle = "Percentual entre registros classificados.",
    x = "Faixa etária",
    y = "Percentual dos registros classificados na Unidade da Federação",
    color = "Unidade da Federação",
    caption = "Nota: denominador restrito aos registros classificados."
  ) +
  tema_publicacao() +
  theme(
    axis.text.x = element_text(angle = 35, hjust = 1),
    panel.grid.major.y = element_line(color = "grey88", linewidth = 0.35)
  )


# -----------------------------------------
# 5. Salvamento dos gráficos complementares


salvar_grafico(
  g07_causas_externas_uf,
  file.path(DIR_IMAGENS_PNG, "g07_causas_externas_uf.png"),
  file.path(DIR_IMAGENS_PDF, "g07_causas_externas_uf.pdf"),
  largura = 10,
  altura = 6
)

salvar_grafico(
  g08_divergencia_cid_circ,
  file.path(DIR_IMAGENS_PNG, "g08_divergencia_cid_circ.png"),
  file.path(DIR_IMAGENS_PDF, "g08_divergencia_cid_circ.pdf"),
  largura = 11,
  altura = 6.5
)

salvar_grafico(
  g09_acidtrab,
  file.path(DIR_IMAGENS_PNG, "g09_acidtrab.png"),
  file.path(DIR_IMAGENS_PDF, "g09_acidtrab.pdf"),
  largura = 11,
  altura = 6.5
)

salvar_grafico(
  g10_causas_externas_faixa,
  file.path(DIR_IMAGENS_PNG, "g10_causas_externas_faixa.png"),
  file.path(DIR_IMAGENS_PDF, "g10_causas_externas_faixa.pdf"),
  largura = 11,
  altura = 6.5
)
