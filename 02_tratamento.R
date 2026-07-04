# 02_tratamento.R
# Tratamento das variáveis principais

DIR_R <- dirname(rstudioapi::getActiveDocumentContext()$path)
source(file.path(DIR_R, "01_importacao.R"), encoding = "UTF-8")


# --------------------------------
# 1. Tratamento da variável IDADE
# Observação:
#   Esta etapa cria:
# - idade_codigo
# - idade_unidade
# - idade_anos
# - faixa_etaria


sim_tratado <- sim %>%
  mutate(
    idade_codigo = str_pad(as.character(IDADE), width = 3, side = "left", pad = "0"),
    idade_num = suppressWarnings(as.integer(idade_codigo)),

    idade_unidade = case_when(
      is.na(idade_num) ~ NA_character_,
      idade_codigo %in% c("000", "999") ~ "Ignorada",
      idade_num >= 1   & idade_num <= 60  ~ "Minutos",
      idade_num == 100 ~ "Menos de 1 hora",
      idade_num >= 101 & idade_num <= 123 ~ "Horas",
      idade_num == 200 ~ "Menos de 1 dia",
      idade_num >= 201 & idade_num <= 229 ~ "Dias",
      idade_num == 300 ~ "Menos de 1 mês",
      idade_num >= 301 & idade_num <= 311 ~ "Meses",
      idade_num == 400 ~ "Menos de 1 ano",
      idade_num >= 401 & idade_num <= 499 ~ "Anos",
      idade_num >= 500 & idade_num <= 599 ~ "Anos",
      TRUE ~ "Código não previsto"
    ),

    idade_anos = case_when(
      is.na(idade_num) ~ NA_real_,
      idade_codigo %in% c("000", "999") ~ NA_real_,
      idade_num >= 1   & idade_num <= 60  ~ 0,
      idade_num == 100 ~ 0,
      idade_num >= 101 & idade_num <= 123 ~ 0,
      idade_num == 200 ~ 0,
      idade_num >= 201 & idade_num <= 229 ~ 0,
      idade_num == 300 ~ 0,
      idade_num >= 301 & idade_num <= 311 ~ 0,
      idade_num == 400 ~ 0,
      idade_num >= 401 & idade_num <= 499 ~ idade_num - 400,
      idade_num >= 500 & idade_num <= 599 ~ idade_num - 400,
      TRUE ~ NA_real_
    ),

    faixa_etaria = case_when(
      is.na(idade_unidade) ~ "Ignorada",
      idade_unidade == "Ignorada" ~ "Ignorada",
      idade_unidade == "Código não previsto" ~ "Código não previsto",
      idade_anos < 1 ~ "Menor de 1 ano",
      idade_anos >= 1  & idade_anos <= 4  ~ "1 a 4 anos",
      idade_anos >= 5  & idade_anos <= 14 ~ "5 a 14 anos",
      idade_anos >= 15 & idade_anos <= 29 ~ "15 a 29 anos",
      idade_anos >= 30 & idade_anos <= 44 ~ "30 a 44 anos",
      idade_anos >= 45 & idade_anos <= 59 ~ "45 a 59 anos",
      idade_anos >= 60 & idade_anos <= 74 ~ "60 a 74 anos",
      idade_anos >= 75 ~ "75 anos ou mais",
      TRUE ~ "Ignorada"
    )
  ) %>%
  select(-idade_num)


# -----------------------------------------------
# 2. Tratamento de sexo, raça/cor e escolaridade
# Observação:
# A variável RACACOR é agregada para consolidar grupos analíticos:
# Branca; Negra = preta + parda; Outras = amarela + indígena;
# Não declarado/ignorado.


sim_tratado <- sim_tratado %>%
  mutate(
    sexo_chr = str_squish(as.character(SEXO)),
    raca_chr = str_squish(as.character(RACACOR)),
    esc2010_chr = str_squish(as.character(ESC2010)),
    esc_chr = str_squish(as.character(ESC)),

    sexo_tratado = case_when(
      sexo_chr %in% c("Homem", "Masculino", "M") ~ "Homem",
      sexo_chr %in% c("Mulher", "Feminino", "F") ~ "Mulher",
      sexo_chr %in% c("Ignorado", "I", "9") ~ "Ignorado",
      is.na(sexo_chr) ~ "Ignorado",
      TRUE ~ "Ignorado"
    ),

    raca_cor_tratada = case_when(
      raca_chr %in% c("Branca", "1") ~ "Branca",
      raca_chr %in% c("Preta", "Parda", "2", "4") ~ "Negra",
      raca_chr %in% c("Amarela", "Indígena", "Indigena", "3", "5") ~ "Outras",
      raca_chr %in% c("Ignorado", "Ignorada", "9") ~ "Não declarado/ignorado",
      is.na(raca_chr) ~ "Não declarado/ignorado",
      TRUE ~ "Não declarado/ignorado"
    ),

    escolaridade_tratada = case_when(
      !is.na(esc2010_chr) & esc2010_chr %in% c("Sem escolaridade", "0") ~ "Sem escolaridade",
      !is.na(esc2010_chr) & esc2010_chr %in% c("Fundamental I", "1") ~ "Fundamental I",
      !is.na(esc2010_chr) & esc2010_chr %in% c("Fundamental II", "2") ~ "Fundamental II",
      !is.na(esc2010_chr) & esc2010_chr %in% c("Médio", "Medio", "3") ~ "Médio",
      !is.na(esc2010_chr) & esc2010_chr %in% c("Superior incompleto", "4") ~ "Superior incompleto",
      !is.na(esc2010_chr) & esc2010_chr %in% c("Superior completo", "5") ~ "Superior completo",
      !is.na(esc2010_chr) & esc2010_chr %in% c("Ignorado", "9") ~ "Ignorado",

      is.na(esc2010_chr) & esc_chr %in% c("Nenhuma", "1") ~ "Sem escolaridade",
      is.na(esc2010_chr) & esc_chr %in% c("de 1 a 3 anos", "2") ~ "1 a 3 anos",
      is.na(esc2010_chr) & esc_chr %in% c("de 4 a 7 anos", "3") ~ "4 a 7 anos",
      is.na(esc2010_chr) & esc_chr %in% c("de 8 a 11 anos", "4") ~ "8 a 11 anos",
      is.na(esc2010_chr) & esc_chr %in% c("12 anos e mais", "5") ~ "12 anos e mais",
      is.na(esc2010_chr) & esc_chr %in% c("Ignorado", "9") ~ "Ignorado",

      TRUE ~ "Não informado"
    )
  ) %>%
  select(-sexo_chr, -raca_chr, -esc2010_chr, -esc_chr)


# ----------------------------------------------------------------
# 3. Tratamento de local de ocorrência, data e chaves territoriais
# Observação :
# Nesta etapa, apenas padronizamos as chaves. O pareamento municipal será feito
# no script de validação geográfica.


sim_tratado <- sim_tratado %>%
  mutate(
    loc_chr = str_squish(as.character(LOCOCOR)),
    CODMUNOCOR_chr = str_replace_all(as.character(CODMUNOCOR), "[^0-9]", ""),
    CODMUNRES_chr = str_replace_all(as.character(CODMUNRES), "[^0-9]", ""),
    CAUSABAS_chr = str_replace_all(str_to_upper(as.character(CAUSABAS)), "[^A-Z0-9]", ""),

    local_ocorrencia_tratado = case_when(
      loc_chr %in% c("hospital", "Hospital", "1") ~ "Hospital",
      loc_chr %in% c("outros estabelecimentos de saúde", "Outros estabelecimentos de saúde", "2") ~ "Outros estabelecimentos de saúde",
      loc_chr %in% c("domicílio", "domicilio", "Domicílio", "Domicilio", "3") ~ "Domicílio",
      loc_chr %in% c("via pública", "via publica", "Via pública", "Via publica", "4") ~ "Via pública",
      loc_chr %in% c("outros", "Outros", "5") ~ "Outros",
      loc_chr %in% c("aldeia indígena", "aldeia indigena", "Aldeia indígena", "Aldeia indigena", "6") ~ "Aldeia indígena",
      loc_chr %in% c("ignorado", "Ignorado", "9") ~ "Ignorado",
      is.na(loc_chr) ~ "Ignorado",
      TRUE ~ "Ignorado"
    ),

    DTOBITO_data = lubridate::dmy(DTOBITO),
    ano_obito = lubridate::year(DTOBITO_data),
    mes_obito = lubridate::month(DTOBITO_data),

    CODMUNOCOR_6 = case_when(
      is.na(CODMUNOCOR_chr) | CODMUNOCOR_chr == "" ~ NA_character_,
      str_length(CODMUNOCOR_chr) >= 6 ~ str_sub(CODMUNOCOR_chr, 1, 6),
      TRUE ~ str_pad(CODMUNOCOR_chr, width = 6, side = "left", pad = "0")
    ),

    CODMUNRES_6 = case_when(
      is.na(CODMUNRES_chr) | CODMUNRES_chr == "" ~ NA_character_,
      str_length(CODMUNRES_chr) >= 6 ~ str_sub(CODMUNRES_chr, 1, 6),
      TRUE ~ str_pad(CODMUNRES_chr, width = 6, side = "left", pad = "0")
    ),

    CAUSABAS_padronizada = case_when(
      is.na(CAUSABAS_chr) | CAUSABAS_chr == "" ~ NA_character_,
      TRUE ~ CAUSABAS_chr
    )
  ) %>%
  select(-loc_chr, -CODMUNOCOR_chr, -CODMUNRES_chr, -CAUSABAS_chr)


# ----------------------------------------
# 4. Tabelas de conferência do tratamento


resumo_idade_tratada <- sim_tratado %>%
  count(idade_unidade, faixa_etaria, name = "n") %>%
  mutate(pct = round(n / sum(n) * 100, 2)) %>%
  arrange(desc(n))

categorias_variaveis_tratadas <- bind_rows(
  sim_tratado %>%
    count(sexo_tratado, name = "n") %>%
    mutate(
      variavel = "sexo_tratado",
      categoria = sexo_tratado
    ) %>%
    select(variavel, categoria, n),

  sim_tratado %>%
    count(raca_cor_tratada, name = "n") %>%
    mutate(
      variavel = "raca_cor_tratada",
      categoria = raca_cor_tratada
    ) %>%
    select(variavel, categoria, n),

  sim_tratado %>%
    count(escolaridade_tratada, name = "n") %>%
    mutate(
      variavel = "escolaridade_tratada",
      categoria = escolaridade_tratada
    ) %>%
    select(variavel, categoria, n),

  sim_tratado %>%
    count(faixa_etaria, name = "n") %>%
    mutate(
      variavel = "faixa_etaria",
      categoria = faixa_etaria
    ) %>%
    select(variavel, categoria, n),

  sim_tratado %>%
    count(local_ocorrencia_tratado, name = "n") %>%
    mutate(
      variavel = "local_ocorrencia_tratado",
      categoria = local_ocorrencia_tratado
    ) %>%
    select(variavel, categoria, n)
) %>%
  group_by(variavel) %>%
  mutate(pct = round(n / sum(n) * 100, 2)) %>%
  ungroup() %>%
  arrange(variavel, desc(n))


# ---------------------------------------
# 5. Qualidade dos dados após tratamento


variaveis_tratadas_principais <- c(
  "DTOBITO_data",
  "ano_obito",
  "mes_obito",
  "idade_codigo",
  "idade_unidade",
  "idade_anos",
  "faixa_etaria",
  "sexo_tratado",
  "raca_cor_tratada",
  "escolaridade_tratada",
  "local_ocorrencia_tratado",
  "CODMUNOCOR_6",
  "CODMUNRES_6",
  "CAUSABAS_padronizada",
  "NO_UF",
  "CO_UF"
)

qualidade_dados_tratados <- qualidade_variaveis(
  dados = sim_tratado,
  nome_base = "sim_tratado",
  variaveis = variaveis_tratadas_principais
)


# ------------------------------------
# 6. Salvamento dos arquivos tratados

saveRDS(
  sim_tratado,
  file.path(DIR_BASES_PROCESSADAS, "sim_tratado.rds")
)

write_csv(
  resumo_idade_tratada,
  file.path(DIR_DICIONARIOS, "resumo_idade_tratada.csv")
)

write_csv(
  categorias_variaveis_tratadas,
  file.path(DIR_DICIONARIOS, "categorias_variaveis_tratadas.csv")
)

write_csv(
  qualidade_dados_tratados,
  file.path(DIR_DICIONARIOS, "qualidade_dados_tratados.csv")
)
