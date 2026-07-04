# Análise de mortalidade do SIM em 2023

Este projeto apresenta uma análise descritiva dos registros de mortalidade do SIM em 2023 para a Bahia, Santa Catarina e São Paulo.

A análise foi feita em R e está organizada em scripts sequenciais. O fluxo contempla importação, inspeção, tratamento das variáveis principais, validação geográfica, classificação das causas básicas de morte, cálculo de indicadores e geração de gráficos.

Este repositório integra meu portfólio de análise de dados, com foco em organização de bases públicas, validação de dados relacionais, construção de indicadores e comunicação de resultados em R.

## Linguagem e versão

-   Linguagem: R;
-   Versão recomendada: R 4.3.0 ou superior;
-   Ambiente usado para execução: RStudio.

O projeto usa caminhos relativos. Para executar, o diretório de trabalho deve ser a pasta principal do projeto.

```         
setwd("caminho/para/Projeto_Mortalidade_Dados_Relacionais_em_R")
```

## Pacotes necessários

Os pacotes são instalados e carregados no script `00_config.R` quando necessário.

```         
readr; readxl; dplyr; tidyr; stringr; purrr; tibble; janitor; 
lubridate; ggplot2; scales
```

O projeto também usa `rstudioapi` para identificar o caminho do script ativo no RStudio.

## Estrutura do projeto

```         
Projeto_Mortalidade_Dados_Relacionais_em_R/
├── 00_config.R
├── 01_importacao.R
├── 02_tratamento.R
├── 03_validacao_geografica.R
├── 04_classificacao_causas.R
├── 05_indicadores.R
├── 06_graficos.R
├── 07_causas_externas.R
├── 08_graficos_causas_externas.R
├── .gitignore
├── README.md
├── DECISOES.md
├── relatorio.md
├── relatorio.html
├── dados_brutos/
└── resultados/
```

A pasta `resultados/` é criada pelo código, caso ainda não exista, e organiza as saídas por tipo de produto.

## Base principal

A base principal `sim_2023_sp_ba_sc.csv` não está versionada no repositório devido ao tamanho do arquivo.

Para reproduzir o projeto:

1.  Baixe a base principal pela seção **Releases** deste repositório.
2.  Salve o arquivo em `dados_brutos/sim_2023_sp_ba_sc.csv`.
3.  Execute os scripts na ordem indicada.

## Arquivos de entrada

Os arquivos abaixo devem estar na pasta `dados_brutos/` antes da execução:

```         
dados_brutos/
├── sim_2023_sp_ba_sc.csv
├── geos.csv
├── CID_agrupado.csv
├── CID.csv
├── vars_label.csv
├── municipios_ibge.csv
├── Mortalidade_GeralEstrutura.pdf
└── RELATORIO_DTB_BRASIL_2025_MUNICIPIOS.xls
```

## Conteúdo dos arquivos usados

-   `sim_2023_sp_ba_sc.csv`: base principal, com registros individuais de óbitos do SIM em 2023 para a Bahia, Santa Catarina e São Paulo;
-   `geos.csv`: base auxiliar com recortes geográficos e totalizadores. Foi usada para validar a quantidade total de registros na base principal por Unidade da Federação de ocorrência;
-   `CID_agrupado.csv`: tabela de intervalos da CID-10. Foi usada para classificar a causa básica de morte em grupos;
-   `CID.csv`: tabela de códigos individuais da CID-10. Foi usada como apoio para descrever códigos não classificados pela tabela de agrupamentos;
-   `vars_label.csv`: dicionário simplificado das variáveis da base principal. Foi usado para conferir tipos esperados e categorias;
-   `municipios_ibge.csv`: tabela auxiliar de municípios. Foi usada para parear os códigos de município de ocorrência e residência com seus nomes;
-   `Mortalidade_GeralEstrutura.pdf`: documento de referência da estrutura do SIM. Foi usado para consulta do significado técnico das variáveis;
-   `RELATORIO_DTB_BRASIL_2025_MUNICIPIOS.xls`: arquivo de referência territorial.

## Ordem de execução

Execute os scripts na ordem abaixo:

```         
source("01_importacao.R", encoding = "UTF-8")
source("02_tratamento.R", encoding = "UTF-8")
source("03_validacao_geografica.R", encoding = "UTF-8")
source("04_classificacao_causas.R", encoding = "UTF-8")
source("05_indicadores.R", encoding = "UTF-8")
source("06_graficos.R", encoding = "UTF-8")
source("07_causas_externas.R", encoding = "UTF-8")
source("08_graficos_causas_externas.R", encoding = "UTF-8")
```

O script `00_config.R` é carregado pelo `01_importacao.R`.

## Descrição dos scripts

### `00_config.R`

Define os pacotes, os caminhos do projeto, os arquivos de entrada e as pastas de saída. Também cria funções auxiliares para leitura de arquivos, inspeção de bases, avaliação de qualidade dos dados, salvamento de gráficos e padronização visual.

### `01_importacao.R`

Verifica a estrutura do projeto, importa as bases como texto e gera tabelas iniciais de inspeção. A importação como texto preserva códigos, zeros à esquerda e chaves territoriais.

Principais saídas:

```         
resultados/dicionarios/
├─ resumo_bases.csv
├─ qualidade_dados.csv
├─ tipos_variaveis_sim.csv
├─ categorias_sexo.csv
├─ categorias_racacor.csv
└─ categorias_uf_ocorrencia.csv
```

### `02_tratamento.R`

Trata as variáveis principais usadas na análise. A variável `IDADE` é interpretada conforme a codificação do SIM, sem conversão direta para número. O script cria `idade_unidade`, `idade_anos` e `faixa_etaria`.

Também são tratadas as variáveis de sexo, raça/cor, escolaridade, local de ocorrência, data do óbito, município de ocorrência, município de residência e causa básica.

A variável raça/cor foi agregada conforme o enunciado:

```         
Branca
Negra: preta + parda
Outras: amarela + indígena
Não declarado/ignorado
```

Principais saídas:

```         
resultados/
├── bases_processadas/sim_tratado.rds
└── dicionarios/
    ├── resumo_idade_tratada.csv
    ├── categorias_variaveis_tratadas.csv
    └── qualidade_dados_tratados.csv
```

### `03_validacao_geografica.R`

Realiza o pareamento municipal com `municipios_ibge.csv` e compara a quantidade total de registros na base principal por Unidade da Federação com `geos.csv`.

Foram mantidas duas chaves territoriais:

-   `CODMUNOCOR`: município onde o óbito ocorreu;
-   `CODMUNRES`: município de residência da pessoa falecida.

A análise principal usa o município de ocorrência, pois `NO_UF` também representa a Unidade da Federação de ocorrência. A tabela de municípios do IBGE usa o código municipal completo de 7 dígitos. Para o pareamento com a base SIM, foi criada uma chave com os 6 primeiros dígitos.

Principais saídas:

```         
resultados/
├── bases_processadas/sim_validado.rds
└── validacoes/
    ├── validacao_geografica_status.csv
    ├── validacao_integridade_join.csv
    ├── validacao_geos.csv
    ├── validacao_municipios.csv
    ├── geos_uf_incompativeis.csv
    ├── chaves_municipios_ibge_duplicadas.csv
    ├── municipios_ocorrencia_nao_pareados.csv
    ├── municipios_residencia_nao_pareados.csv
    ├── municipios_ocorrencia_sem_codigo.csv
    ├── municipios_residencia_sem_codigo.csv
    ├── amostra_registros_municipios_nao_pareados.csv
    └── totais_municipios_ocorrencia.csv
```

### `04_classificacao_causas.R`

Classifica `CAUSABAS` usando os intervalos da tabela `CID_agrupado.csv`. A regra usa os três primeiros caracteres da causa básica padronizada, no formato letra + dois dígitos, e compara esse código com os intervalos `codini` e `codfim`.

Quando um mesmo código se encaixa em mais de um intervalo, as classificações são combinadas em uma única categoria. Essa escolha evita duplicar registros.

A tabela `CID.csv` foi usada como apoio para identificar a descrição de códigos individuais não classificados.

Principais saídas:

```         
resultados/
├── bases_processadas/sim_causas.rds
├── indicadores/indicadores_causas.csv
└── tabelas_resultado/
    ├── cid_nao_classificados.csv
    ├── cid_com_multiplas_classificacoes.csv
    └── resumo_classificacao_causas.csv
```

### `05_indicadores.R`

Gera os indicadores descritivos da análise. Os percentuais são calculados dentro de cada Unidade da Federação de ocorrência. Não são taxas populacionais.

Principais saídas:

```         
resultados/indicadores/
├── indicadores_uf.csv
├── indicadores_sexo_raca.csv
├── indicadores_sexo_raca_escolaridade.csv
├── indicadores_sexo_raca_faixa_etaria.csv
├── indicadores_escolaridade_uf.csv
├── indicadores_faixa_etaria_uf.csv
├── indicadores_local_ocorrencia_uf.csv
├── top_causas_uf.csv
├── top_municipios_ocorrencia_uf.csv
└── resumo_comparativo_uf.csv
```

### `06_graficos.R`

Gera os gráficos descritivos da análise principal. Os gráficos são salvos em PNG e PDF.

Principais saídas:

```         
resultados/imagens/
├── png/
│   ├── g01_total_uf.png
│   ├── g02_sexo_raca_uf.png
│   ├── g03_faixa_etaria_uf.png
│   ├── g04_top_causas_uf.png
│   ├── g05_escolaridade_uf.png
│   └── g06_local_ocorrencia_uf.png
└── pdf/
    ├── g01_total_uf.pdf
    ├── g02_sexo_raca_uf.pdf
    ├── g03_faixa_etaria_uf.pdf
    ├── g04_top_causas_uf.pdf
    ├── g05_escolaridade_uf.pdf
    └── g06_local_ocorrencia_uf.pdf
```

### `07_causas_externas.R`

Identifica registros associados a causas externas ou mortes não naturais.

O critério usado combina três informações:

-   `CAUSABAS`: iniciada por V, W, X ou Y;
-   `CIRCOBITO`: indicando acidente, suicídio, homicídio ou outros;
-   `ACIDTRAB`: preenchido como sim.

`LOCOCOR` foi usado apenas como descrição do local de ocorrência. Ele não foi usado sozinho para classificar causa externa.

Principais saídas:

```         
resultados/
├── bases_processadas/sim_causas_externas.rds
└── tabelas_resultado/
    ├── causas_externas.csv
    ├── resumo_causas_externas_uf.csv
    ├── resumo_causas_externas_perfil.csv
    ├── resumo_divergencia_causas_externas.csv
    └── resumo_acidtrab.csv
```

### `08_graficos_causas_externas.R`

Gera gráficos complementares para a seção de causas externas, mortes não naturais, divergências entre critérios e preenchimento de `ACIDTRAB`.

Principais saídas:

```         
resultados/imagens/
├── png/
│   ├── g07_causas_externas_uf.png
│   ├── g08_divergencia_cid_circ.png
│   ├── g09_acidtrab.png
│   └── g10_causas_externas_faixa.png
└── pdf/
    ├── g07_causas_externas_uf.pdf
    ├── g08_divergencia_cid_circ.pdf
    ├── g09_acidtrab.pdf
    └── g10_causas_externas_faixa.pdf
```

## Principais arquivos gerados pelo projeto

```         
resultados/
├── indicadores/
│   ├── indicadores_uf.csv
│   └── indicadores_causas.csv
├── dicionarios/
│   └── qualidade_dados.csv
├── tabelas_resultado/
│   ├── cid_nao_classificados.csv
│   └── causas_externas.csv
└── validacoes/
    ├── validacao_geos.csv
    └── validacao_municipios.csv
```

## Observações metodológicas

`NO_UF` representa a Unidade da Federação de ocorrência do óbito.

A variável `IDADE` foi tratada a partir da codificação do SIM. Códigos ignorados foram mantidos como ignorados. Idades em minutos, horas, dias e meses foram classificadas como menor de 1 ano.

A classificação de causas usa a causa básica (`CAUSABAS`) e os intervalos de `CID_agrupado.csv`. A análise não usa pareamento exato entre `CAUSABAS` e `codini`.

A validação com `geos.csv` usa apenas o nível de Unidade da Federação, filtrando 2023, plano SIM e linhas sem município ou região metropolitana.

A análise municipal foi feita por município de ocorrência.

Os municípios de residência também foram pareados e validados, mas não são equivalentes aos municípios de ocorrência.

A identificação de causas externas usa critério descritivo. Divergências entre `CAUSABAS`, `CIRCOBITO` e `ACIDTRAB` foram mantidas em tabelas próprias para interpretação no relatório.
