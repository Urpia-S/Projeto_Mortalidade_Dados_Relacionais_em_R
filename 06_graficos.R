# 06_graficos.R
# Visualizações descritivas

DIR_R <- dirname(rstudioapi::getActiveDocumentContext()$path)
source(file.path(DIR_R, "05_indicadores.R"), encoding = "UTF-8")

# Observação geral:
# - g01 mantém contagens absolutas para apresentar o total de registros por UF.
# - Os demais gráficos usam percentuais dentro da UF de ocorrência para permitir
#   comparação descritiva entre estados com tamanhos populacionais diferentes.

ordem_uf <- c("Bahia", "Santa Catarina", "São Paulo")
ordem_raca <- c("Branca", "Negra", "Outras", "Não declarado/ignorado")
ordem_sexo <- c("Homem", "Mulher", "Ignorado")
paleta_raca_bolhas <- c(
  "Branca" = "#6A00A8",
  "Negra" = "#009E73",
  "Outras" = "#2B59C3"
)

ordem_raca_bolhas <- c("Branca", "Negra", "Outras")
ordem_sexo_bolhas <- c("Homem", "Mulher")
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

ordem_escolaridade <- c(
  "Sem escolaridade",
  "Fundamental I",
  "Fundamental II",
  "Médio",
  "Superior incompleto",
  "Superior completo",
  "1 a 3 anos",
  "4 a 7 anos",
  "8 a 11 anos",
  "12 anos e mais",
  "Ignorado",
  "Não informado"
)
# ----------------------------------------
# 1. Total de óbitos por UF de ocorrência


dados_g01_total_uf <- indicadores_uf %>%
  mutate(
    NO_UF = factor(NO_UF, levels = ordem_uf)
  )

g01_total_uf <- dados_g01_total_uf %>%
  ggplot(aes(x = reorder(NO_UF, n_obitos), y = n_obitos, fill = NO_UF)) +
  geom_col(width = 0.68, show.legend = FALSE) +
  geom_text(
    aes(label = rotulo_numero(n_obitos)),
    hjust = -0.10,
    size = 3.8,
    color = "grey15"
  ) +
  coord_flip(clip = "off") +
  scale_fill_manual(values = paleta_uf, drop = FALSE) +
  scale_y_continuous(
    labels = rotulo_numero,
    expand = expansion(mult = c(0, 0.16))
  ) +
  labs(
    title = "Registros de óbito por Unidade da Federação de ocorrência",
    subtitle = "Registros de 2023 nos três estados analisados.",
    x = NULL,
    y = "Número de registros",
    caption = "Nota: Unidade da Federação de ocorrência."
  ) +
  tema_publicacao()


# ------------------------------------
# 2. Distribuição por sexo e raça/cor


dados_g02_sexo_raca <- indicadores_sexo_raca %>%
  mutate(
    NO_UF = factor(NO_UF, levels = ordem_uf),
    raca_cor_tratada = factor(raca_cor_tratada, levels = ordem_raca),
    sexo_tratado = factor(sexo_tratado, levels = ordem_sexo)
  )

g02_sexo_raca <- dados_g02_sexo_raca %>%
  ggplot(aes(x = raca_cor_tratada, y = pct_uf, fill = sexo_tratado)) +
  geom_col(
    position = position_dodge2(width = 0.78, preserve = "single"),
    width = 0.68,
    color = "white",
    linewidth = 0.15
  ) +
  coord_flip() +
  facet_wrap(~ NO_UF, ncol = 1) +
  scale_fill_manual(values = paleta_sexo, drop = FALSE) +
  scale_y_continuous(
    labels = rotulo_percentual,
    expand = expansion(mult = c(0, 0.08))
  ) +
  labs(
    title = "Distribuição dos óbitos por sexo e raça/cor",
    subtitle = "Percentual dentro de cada Unidade da Federação.",
    x = NULL,
    y = "Percentual dos registros da Unidade da Federação",
    fill = "Sexo",
    caption = "Nota: percentuais descritivos."
  ) +
  tema_publicacao()


# --------------------------------------------------
# 3. Distribuição por sexo, raça/cor e escolaridade
# Observação:
# Categorias de escolaridade em anos de estudo são omitidas apenas no gráfico.
# As tabelas exportadas mantêm todas as categorias.


ordem_escolaridade_grafico <- c(
  "Sem escolaridade",
  "Fundamental I",
  "Fundamental II",
  "Médio",
  "Superior incompleto",
  "Superior completo",
  "Ignorado",
  "Não informado"
)

dados_g02b_sexo_raca_escolaridade <- indicadores_sexo_raca_escolaridade %>%
  filter(
    sexo_tratado %in% ordem_sexo_bolhas,
    raca_cor_tratada %in% ordem_raca_bolhas,
    escolaridade_tratada %in% ordem_escolaridade_grafico,
    n_obitos > 0
  ) %>%
  mutate(
    NO_UF = factor(NO_UF, levels = ordem_uf),
    sexo_tratado = factor(sexo_tratado, levels = ordem_sexo_bolhas),
    raca_cor_tratada = factor(raca_cor_tratada, levels = ordem_raca_bolhas),
    escolaridade_tratada = factor(
      escolaridade_tratada,
      levels = rev(ordem_escolaridade_grafico)
    )
  ) %>%
  arrange(desc(pct_uf))

g02b_sexo_raca_escolaridade <- dados_g02b_sexo_raca_escolaridade %>%
  ggplot(
    aes(
      x = sexo_tratado,
      y = escolaridade_tratada,
      size = pct_uf,
      fill = raca_cor_tratada
    )
  ) +
  geom_point(
    shape = 21,
    alpha = 0.72,
    color = "grey20",
    stroke = 0.35
  ) +
  facet_wrap(~ NO_UF, ncol = 3) +
  scale_fill_manual(
    values = paleta_raca_bolhas,
    drop = FALSE
  ) +
  scale_size_area(
    max_size = 16,
    labels = rotulo_percentual,
    name = "Percentual na Unidade da Federação"
  ) +
  labs(
    title = "Distribuição dos óbitos por sexo, raça/cor e escolaridade",
    subtitle = "Tamanho da bolha indica o percentual dentro de cada Unidade da Federação.",
    x = "Sexo",
    y = "Escolaridade",
    fill = "Raça/cor",
    caption = "Nota: categorias em anos de estudo, sexo ignorado e raça/cor não declarada foram mantidos nas tabelas e omitidos apenas neste gráfico."
  ) +
  tema_publicacao() +
  theme(
    panel.grid.major = element_line(color = "grey82", linewidth = 0.35, linetype = "dashed"),
    panel.grid.minor = element_blank(),
    axis.text.x = element_text(size = 10, face = "bold"),
    axis.text.y = element_text(size = 8.5),
    strip.text = element_text(size = 10.5, face = "bold"),
    legend.position = "bottom",
    legend.box = "vertical",
    plot.caption = element_text(size = 9, hjust = 0)
  ) +
  guides(
    fill = guide_legend(order = 1, override.aes = list(size = 5, alpha = 0.9)),
    size = guide_legend(order = 2)
  )
# --------------------------------------------------
# 4. Distribuição por sexo, raça/cor e faixa etária
# Versão em bolhas para melhorar legibilidade


dados_g02c_sexo_raca_faixa_etaria <- indicadores_sexo_raca_faixa_etaria %>%
  filter(
    sexo_tratado %in% ordem_sexo_bolhas,
    raca_cor_tratada %in% ordem_raca_bolhas,
    n_obitos > 0
  ) %>%
  mutate(
    NO_UF = factor(NO_UF, levels = ordem_uf),
    sexo_tratado = factor(sexo_tratado, levels = ordem_sexo_bolhas),
    raca_cor_tratada = factor(raca_cor_tratada, levels = ordem_raca_bolhas),
    faixa_etaria = factor(faixa_etaria, levels = ordem_faixa_etaria)
  ) %>%
  arrange(desc(pct_uf))

g02c_sexo_raca_faixa_etaria <- dados_g02c_sexo_raca_faixa_etaria %>%
  ggplot(
    aes(
      x = faixa_etaria,
      y = sexo_tratado,
      size = pct_uf,
      fill = raca_cor_tratada
    )
  ) +
  geom_point(
    shape = 21,
    alpha = 0.72,
    color = "grey20",
    stroke = 0.35
  ) +
  facet_wrap(~ NO_UF, ncol = 1) +
  scale_fill_manual(
    values = paleta_raca_bolhas,
    drop = FALSE
  ) +
  scale_size_area(
    max_size = 18,
    labels = rotulo_percentual,
    name = "Percentual na Unidade da Federação"
  ) +
  scale_x_discrete(
    labels = function(x) stringr::str_wrap(x, width = 12),
    drop = FALSE
  ) +
  labs(
    title = "Distribuição dos óbitos por sexo, raça/cor e faixa etária",
    subtitle = "Tamanho da bolha indica o percentual dentro de cada Unidade da Federação.",
    x = "Faixa etária",
    y = "Sexo",
    fill = "Raça/cor",
    caption = "Nota: sexo ignorado e raça/cor não declarada foram mantidos nas tabelas e omitidos apenas neste gráfico."
  ) +
  tema_publicacao() +
  theme(
    panel.grid.major = element_line(color = "grey82", linewidth = 0.35, linetype = "dashed"),
    panel.grid.minor = element_blank(),
    axis.text.x = element_text(size = 8.5, angle = 30, hjust = 1),
    axis.text.y = element_text(size = 10, face = "bold"),
    strip.text = element_text(size = 10.5, face = "bold"),
    legend.position = "bottom",
    legend.box = "vertical",
    plot.caption = element_text(size = 9, hjust = 0)
  ) +
  guides(
    fill = guide_legend(order = 1, override.aes = list(size = 5, alpha = 0.9)),
    size = guide_legend(order = 2)
  )
# -------------------------------------------------------------
# 4. Principais grupos de causa básica por Unidade da Federação
# Para preservar legibilidade no relatório, o gráfico exibe os oito principais
# grupos por Unidade da Federação. A tabela top_causas_uf.csv preserva o ranking
# mais amplo e os nomes completos dos agrupamentos.


dados_g04_top_causas <- indicadores_causas %>%
  mutate(
    NO_UF = factor(NO_UF, levels = ordem_uf)
  ) %>%
  group_by(NO_UF) %>%
  slice_max(
    order_by = n_obitos,
    n = 8,
    with_ties = FALSE
  ) %>%
  arrange(NO_UF, n_obitos, .by_group = TRUE) %>%
  mutate(
    grupo_causa_resumido = resumir_grupo_causa(grupo_causa),
    grupo_causa_grafico = paste0(
      grupo_causa_resumido,
      "___",
      as.character(NO_UF),
      "___",
      row_number()
    )
  ) %>%
  ungroup() %>%
  mutate(
    grupo_causa_grafico = factor(
      grupo_causa_grafico,
      levels = unique(grupo_causa_grafico)
    )
  )

g04_top_causas <- dados_g04_top_causas %>%
  ggplot(aes(x = pct_uf, y = grupo_causa_grafico, fill = NO_UF)) +
  geom_col(width = 0.70, show.legend = FALSE) +
  facet_wrap(~ NO_UF, ncol = 1, scales = "free_y") +
  scale_fill_manual(values = paleta_uf, drop = FALSE) +
  scale_y_discrete(
    labels = function(x) stringr::str_remove(x, "___.*$")
  ) +
  scale_x_continuous(
    labels = rotulo_percentual,
    expand = expansion(mult = c(0, 0.10))
  ) +
  labs(
    title = "Principais grupos de causa básica de morte por Unidade da Federação",
    subtitle = "Oito principais grupos por Unidade da Federação.",
    x = "Percentual dos registros da Unidade da Federação",
    y = NULL,
    caption = "Nota: nomes longos foram resumidos apenas no gráfico."
  ) +
  tema_publicacao() +
  theme(
    axis.text.y = element_text(size = 9.5, lineheight = 0.88),
    strip.text = element_text(size = 10.5, face = "bold"),
    plot.caption = element_text(size = 9, hjust = 0)
  )
# ---------------------------------
# 5. Distribuição por escolaridade


dados_g05_escolaridade <- indicadores_escolaridade_uf %>%
  filter(n_obitos > 0) %>%
  mutate(
    NO_UF = factor(NO_UF, levels = ordem_uf),
    escolaridade_curta = str_wrap(escolaridade_tratada, width = 34),
    escolaridade_grafico = paste0(escolaridade_curta, "___", NO_UF)
  ) %>%
  arrange(NO_UF, n_obitos) %>%
  mutate(
    escolaridade_grafico = factor(escolaridade_grafico, levels = unique(escolaridade_grafico))
  )

g05_escolaridade <- dados_g05_escolaridade %>%
  ggplot(aes(x = pct_uf, y = escolaridade_grafico, fill = NO_UF)) +
  geom_col(width = 0.72, show.legend = FALSE) +
  facet_wrap(~ NO_UF, ncol = 1, scales = "free_y") +
  scale_fill_manual(values = paleta_uf, drop = FALSE) +
  scale_y_discrete(labels = function(x) str_remove(x, "___.*$")) +
  scale_x_continuous(
    labels = rotulo_percentual,
    expand = expansion(mult = c(0, 0.08))
  ) +
  labs(
    title = "Distribuição dos óbitos por escolaridade e Unidade da Federação",
    subtitle = "Percentual dentro de cada Unidade da Federação.",
    x = "Percentual dos registros da Unidade da Federação",
    y = NULL,
    caption = "Nota: apenas categorias com registro."
  ) +
  tema_publicacao()


# ------------------------------------------------
# 6. Recorte adicional: local de ocorrência por UF


dados_g06_local_ocorrencia <- indicadores_local_ocorrencia_uf %>%
  filter(n_obitos > 0) %>%
  mutate(
    NO_UF = factor(NO_UF, levels = ordem_uf),
    local_curto = str_wrap(local_ocorrencia_tratado, width = 36),
    local_grafico = paste0(local_curto, "___", NO_UF)
  ) %>%
  arrange(NO_UF, n_obitos) %>%
  mutate(
    local_grafico = factor(local_grafico, levels = unique(local_grafico))
  )

g06_local_ocorrencia <- dados_g06_local_ocorrencia %>%
  ggplot(aes(x = pct_uf, y = local_grafico, fill = NO_UF)) +
  geom_col(width = 0.72, show.legend = FALSE) +
  facet_wrap(~ NO_UF, ncol = 1, scales = "free_y") +
  scale_fill_manual(values = paleta_uf, drop = FALSE) +
  scale_y_discrete(labels = function(x) str_remove(x, "___.*$")) +
  scale_x_continuous(
    labels = rotulo_percentual,
    expand = expansion(mult = c(0, 0.08))
  ) +
  labs(
    title = "Distribuição dos óbitos por local de ocorrência e Unidade da Federação",
    subtitle = "Comparação descritiva entre estados.",
    x = "Percentual dos registros da Unidade da Federação",
    y = NULL,
    caption = "Nota: local de ocorrência não define causa externa."
  ) +
  tema_publicacao()


# ---------------------------
# 7. Salvamento dos gráficos


salvar_grafico(
  g01_total_uf,
  file.path(DIR_IMAGENS_PNG, "g01_total_uf.png"),
  file.path(DIR_IMAGENS_PDF, "g01_total_uf.pdf"),
  largura = 10,
  altura = 6
)

salvar_grafico(
  g02_sexo_raca,
  file.path(DIR_IMAGENS_PNG, "g02_sexo_raca_uf.png"),
  file.path(DIR_IMAGENS_PDF, "g02_sexo_raca_uf.pdf"),
  largura = 10,
  altura = 9
)

salvar_grafico(
  g02b_sexo_raca_escolaridade,
  file.path(DIR_IMAGENS_PNG, "g02b_sexo_raca_escolaridade.png"),
  file.path(DIR_IMAGENS_PDF, "g02b_sexo_raca_escolaridade.pdf"),
  largura = 14,
  altura = 8.5
)

salvar_grafico(
  g02c_sexo_raca_faixa_etaria,
  file.path(DIR_IMAGENS_PNG, "g02c_sexo_raca_faixa_etaria.png"),
  file.path(DIR_IMAGENS_PDF, "g02c_sexo_raca_faixa_etaria.pdf"),
  largura = 14,
  altura = 9
)

salvar_grafico(
  g04_top_causas,
  file.path(DIR_IMAGENS_PNG, "g04_top_causas_uf.png"),
  file.path(DIR_IMAGENS_PDF, "g04_top_causas_uf.pdf"),
  largura = 12,
  altura = 10.5
)

salvar_grafico(
  g05_escolaridade,
  file.path(DIR_IMAGENS_PNG, "g05_escolaridade_uf.png"),
  file.path(DIR_IMAGENS_PDF, "g05_escolaridade_uf.pdf"),
  largura = 11,
  altura = 10
)

salvar_grafico(
  g06_local_ocorrencia,
  file.path(DIR_IMAGENS_PNG, "g06_local_ocorrencia_uf.png"),
  file.path(DIR_IMAGENS_PDF, "g06_local_ocorrencia_uf.pdf"),
  largura = 11,
  altura = 9
)
