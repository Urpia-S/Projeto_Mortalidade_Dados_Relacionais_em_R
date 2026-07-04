---
title: "Relatório de Análise de Mortalidade"
author: "Simão Urpia"
date: "`r Sys.Date()`"
output:
  html_document:
    toc: true
    theme: united
  pdf_document:
    toc: true
---

# Registros de mortalidade do SIM em 2023: Bahia, Santa Catarina e São Paulo

**Relatório técnico**\
**Autor:** Simão Urpia

## 1. Contextualização

Este relatório apresenta uma análise descritiva dos registros de mortalidade do Sistema de Informação sobre Mortalidade de 2023 para a Bahia, Santa Catarina e São Paulo.

O objetivo principal foi organizar e validar os dados, tratar variáveis codificadas e comunicar os principais resultados.

A análise foi feita por Unidade da Federação de ocorrência do óbito; portanto, `NO_UF`. Não foram calculadas taxas por 100 mil habitantes, pois não foi usada base populacional externa. As comparações entre estados são apresentadas como contagens totais e percentuais internos.

## 2. Bases utilizadas e escopo da análise

A base principal foi `sim_2023_sp_ba_sc.csv`, composta por registros individuais de óbito. As bases auxiliares foram usadas para validação, classificação e interpretação dos campos codificados.

| Base | Linhas | Colunas | Uso no relatório |
|----|----|----|----|
| sim_2023_sp_ba_sc | 469.960 | 86 | Base principal de registros individuais de óbito. |
| geos | 79.222 | 8 | Dados geográficos usados na validação. |
| CID_agrupado | 275 | 3 | Intervalos de códigos CID usados para agrupamento da causa básica. |
| CID | 15.049 | 2 | Apoio para descrição de códigos individuais. |
| vars_label | 132 | 3 | Dicionário de tipos e categorias. |
| municipios_ibge | 5.571 | 2 | Tabela de municípios usada no pareamento territorial. |

*Fonte: `resultados/dicionarios/resumo_bases.csv`.*

O relatório se concentrará nos resultados. As decisões metodológicas completas e detalhadas estão documentadas em `DECISOES.md`. Neste texto, as decisões são retomadas apenas quando necessárias para interpretar tabelas e gráficos.

## 3. Decisões metodológicas essenciais

As bases foram importadas inicialmente como texto, para preservar códigos, zeros à esquerda e chaves territoriais. A variável `IDADE` foi decodificada conforme a estrutura do SIM e convertida em faixas etárias. A variável `RACACOR` foi agregada em quatro grupos: branca, negra, outras e não declarado/ignorado.

A classificação da causa básica foi feita com `CAUSABAS` e `CID_agrupado.csv`. Como a tabela de agrupamentos usa intervalos de códigos, a regra usou os três primeiros caracteres da causa básica padronizada e comparou esse código com os intervalos de início e fim.

A validação geográfica diferenciou município de ocorrência e município de residência. O recorte principal do relatório usa ocorrência, pois `NO_UF` também representa ocorrência.

## 4. Registros por Unidade da Federação de ocorrência

Foram avaliados 469.960 registros de óbito. São Paulo concentrou 325.284 registros (69,22%), seguido da Bahia, com 97.930 (20,84%), e de Santa Catarina, com 46.746 (9,95%).

| UF de ocorrência | Registros | \% do total | Principal grupo de causa | \% da causa na UF | Faixa etária principal | \% da faixa na UF |
|----|----|----|----|----|----|----|
| São Paulo | 325.284 | 69,22% | Doenças isquêmicas do coração | 9,66% | 75 anos ou mais | 43,74% |
| Bahia | 97.930 | 20,84% | Causas mal definidas e desconhecidas | 9,68% | 75 anos ou mais | 39,72% |
| Santa Catarina | 46.746 | 9,95% | Doenças isquêmicas do coração | 7,73% | 75 anos ou mais | 41,21% |

*Fonte: `resultados/indicadores/resumo_comparativo_uf.csv`*.

![Figura 1 – Registros de óbito por Unidade da Federação de ocorrência](resultados/imagens/png/g01_total_uf.png)

O maior volume absoluto em São Paulo não indica, isoladamente, maior risco de mortalidade. Para essa interpretação, seria necessário usar população como denominador. Por isso, as seções seguintes comparam a composição dos registros dentro de cada Unidade da Federação.

Em todos os três estados, a faixa etária de 75 anos ou mais é a predominante entre os óbitos. A representatividade dessa faixa etária é muito consistente, variando apenas entre aproximadamente 39,7% (Bahia) e 43,7% (São Paulo). Isso reflete o perfil esperado de mortalidade por causas naturais relacionadas ao envelhecimento.

"Doenças Isquêmicas do Coração" aparecem como a principal causa de morte em São Paulo (9,66%) e Santa Catarina (7,73%), e "Causas Mal Definidas e Desconhecidas" é um ponto de atenção na Bahia. Avaliar essa informação de forma isolada pode indicar limitações na qualidade ou no preenchimento dos sistemas de notificação de óbitos nessa região, em comparação com os outros estados listados. Para confirmar essa avaliação, será necessário observar as outras causas de morte mais recorrentes em cada um dos estados analisados.

## 5. Distribuição por sexo, raça/cor, escolaridade e faixa etária

### 5.1 Sexo e raça/cor

A distribuição por sexo apresentou maior proporção de registros masculinos nas três Unidades da Federação. A Bahia teve 56,63% de registros masculinos; Santa Catarina, 54,43%; e São Paulo, 53,11%.

| UF de ocorrência | Homens | Ignorado | Mulheres |
|------------------|--------|----------|----------|
| Bahia            | 56,63% | 0,13%    | 43,24%   |
| Santa Catarina   | 54,43% | 0,05%    | 45,52%   |
| São Paulo        | 53,11% | 0,06%    | 46,83%   |

*Fonte: `resultados/indicadores/indicadores_sexo_raca.csv`.*

A distribuição por raça/cor mostrou diferenças mais marcadas entre os estados. Na Bahia, a categoria agregada "Negra" concentrou 74,15% dos registros. Em Santa Catarina, a categoria "Branca" concentrou 87,45%. Em São Paulo, a categoria "Branca" também foi a mais frequente, com 68,14%.

![Figura 2 – Distribuição dos óbitos por sexo e raça/cor](resultados/imagens/png/g02_sexo_raca_uf.png)

As diferenças na autodeclaração de raça/cor entre as regiões podem ser reflexos históricos da ocupação territorial brasileira. Santa Catarina, por exemplo, possui uma composição étnica distinta da Bahia, o que naturalmente pode estar refletindo nos registros de óbito.

Para chegarmos a inferências mais definitivas, seria necessário, em vez de trabalhar apenas com números absolutos ou percentuais do total (que são sensíveis ao tamanho da população do estado), utilizar taxas padronizadas por tamanho populacional de cada um dos recortes demográficos em cada estado. Isso remove o viés do perfil populacional e permite comparar os dados de morte entre os estados diretamente.

### 5.2 Sexo, raça/cor e escolaridade

A combinação entre sexo, raça/cor e escolaridade reforça a diferença de composição entre os estados. Na Bahia, as combinações mais frequentes envolveram pessoas negras, principalmente homens e mulheres com "Fundamental I" ou "Sem escolaridade". Em Santa Catarina e São Paulo, as combinações mais frequentes envolveram pessoas brancas, com maior presença de "Fundamental I" e "Ensino Médio".

A tabela abaixo mostra as duas combinações mais frequentes em cada Unidade da Federação. A tabela completa foi mantida no arquivo `indicadores_sexo_raca_escolaridade.csv`.

| UF de ocorrência | Composição                    | Registros | \% na UF |
|------------------|-------------------------------|-----------|----------|
| Bahia            | Homem/Negra/Fundamental I     | 11.703    | 11,95%   |
| Bahia            | Mulher/Negra/Sem escolaridade | 8.816     | 9,00%    |
| Santa Catarina   | Homem/Branca/Fundamental I    | 9.493     | 20,31%   |
| Santa Catarina   | Mulher/Branca/Fundamental I   | 8.981     | 19,21%   |
| São Paulo        | Mulher/Branca/Fundamental I   | 41.831    | 12,86%   |
| São Paulo        | Homem/Branca/Fundamental I    | 36.704    | 11,28%   |

*Fonte: `resultados/indicadores/indicadores_sexo_raca_escolaridade.csv`.*

![Figura 3 – Distribuição dos óbitos por escolaridade e Unidade da Federação](resultados/imagens/png/g02b_sexo_raca_escolaridade.png)

Em todos os estados e grupos raciais, a maior concentração de óbitos está nas faixas de "Fundamental I" e "Sem escolaridade". Essa diferença se dá provavelmente por conta do perfil educacional da população brasileira, já que em 2024 apenas 56% da população com 25 anos ou mais havia concluído a educação básica obrigatória. O cenário observado no gráfico pode ilustrar a conhecida correlação entre menores níveis de instrução, acesso restrito a cuidados preventivos e maior exposição a riscos que levam ao óbito. Contudo, para afirmar com mais precisão a relação descrita, o estudo precisaria das taxas padronizadas por tamanho populacional de cada um dos recortes demográficos em cada estado.

De modo complementar, a análise estratificada por escolaridade e raça/cor revela disparidades nos registros de óbito. Nota-se uma concentração desproporcional da mortalidade nas faixas de menor escolaridade, afetando a população negra em diferentes contextos regionais. Esse padrão pode indicar que a escolaridade atua como um marcador de vulnerabilidade socioeconômica, indicando que o acesso desigual a recursos, serviços de saúde e condições de vida dignas contribui para a iniquidade no acesso à saúde.

### 5.3 Sexo, raça/cor e faixa etária

A distribuição por sexo, raça/cor e faixa etária mostra a concentração dos registros em idades avançadas. A faixa 75 anos ou mais foi a mais frequente nas três Unidades da Federação. A segunda faixa mais relevante foi de 60 a 74 anos.

![Figura 4 – Distribuição dos óbitos por faixa etária e Unidade da Federação](resultados/imagens/png/g02c_sexo_raca_faixa_etaria.png)

O tamanho das bolhas apresenta um crescimento progressivo à medida que a faixa etária aumenta. Nota-se um aumento expressivo a partir dos 45-59 anos, consolidando a tendência de mortalidade concentrada nas faixas etárias mais avançadas.

Embora a mortalidade seja expressiva entre idosos, os dados indicam que o perfil de óbitos nas faixas etárias intermediárias (15 a 44 anos) apresenta particularidades significativas quanto a recortes de raça/cor e gênero. Tais variações sugerem que essas populações podem estar expostas a determinantes sociais e ambientais distintos daqueles observados no grupo de 75 anos ou mais. Notadamente em São Paulo e na Bahia, observa-se uma desproporcionalidade na mortalidade da população negra, o que evidencia disparidades que merecem atenção em análises de saúde pública e políticas de equidade.

Esses resultados indicam que as diferenças entre estados estão no volume de registros e também na composição por raça/cor, escolaridade e estrutura etária. Ainda assim, sem população de referência, a leitura deve permanecer descritiva.

## 6. Principais grupos de causa básica de morte

A classificação da causa básica com `CID_agrupado.csv` permitiu identificar os principais grupos de morte em cada Unidade da Federação. Na Bahia, o principal grupo foi "Causas mal definidas e desconhecidas", com 9,68% dos registros. Em Santa Catarina e São Paulo, o principal grupo foi "Doenças isquêmicas do coração", com 7,73% e 9,66%, respectivamente.

| UF de ocorrência | Grupo de causa | Registros | \% na UF |
|----|----|----|----|
| Bahia | Causas mal definidas e desconhecidas | 9.482 | 9,68% |
| Bahia | Doenças cerebrovasculares | 7.251 | 7,40% |
| Bahia | Doenças isquêmicas do coração | 5.827 | 5,95% |
| Santa Catarina | Doenças isquêmicas do coração | 3.612 | 7,73% |
| Santa Catarina | Neoplasias malignas dos órgãos digestivos | 3.263 | 6,98% |
| Santa Catarina | Diabetes mellitus | 2.297 | 4,91% |
| São Paulo | Doenças isquêmicas do coração | 31.410 | 9,66% |
| São Paulo | Influenza e pneumonia | 22.975 | 7,06% |
| São Paulo | Doenças cerebrovasculares | 21.213 | 6,52% |

*Fonte: `resultados/indicadores/top_causas_uf.csv`.*

![Figura 5 – Principais grupos de causa básica de morte por Unidade da Federação](resultados/imagens/png/g04_top_causas_uf.png)

Conforme já identificado, a presença de causas mal definidas como principal grupo na Bahia é um ponto relevante, pois reduz a capacidade de interpretar a causa específica de parte dos óbitos (este grupo nem aparece nas principais causas de Santa Catarina e aparece em sétimo colocado em São Paulo). Em Santa Catarina e São Paulo, os principais grupos se concentraram em doenças cardiovasculares, neoplasias, influenza e pneumonia, diabetes e outras doenças do coração.

Diferentemente de São Paulo e Santa Catarina, em que o topo da lista é ocupado quase exclusivamente por doenças crônico-degenerativas (cardiovasculares, respiratórias e neoplasias), a presença do conjunto de causas "agressões" na Bahia sinaliza um possível problema de segurança pública, que inclusive pode ter impacto direto na maior mortalidade precoce de homens negros identificada nos gráficos anteriores.

A classificação não gerou registros sem grupo em `CID_agrupado.csv`, mas 104.008 registros (22,13%) tiveram múltiplos enquadramentos. Esses casos foram mantidos em categoria combinada, evitando duplicidade na contagem de óbitos.

| Situação da classificação        | Registros | \% do total |
|----------------------------------|-----------|-------------|
| Classificada em grupo único      | 365.952   | 77,87%      |
| Classificada em múltiplos grupos | 104.008   | 22,13%      |

*Fonte: `resultados/tabelas_resultado/resumo_classificacao_causas.csv`.*

## 7. Validações realizadas

### 7.1 Comparação com `geos.csv`

A quantidade total de registros na base principal por Unidade da Federação foi comparada com `geos.csv`. Como essa base contém múltiplos níveis geográficos, foram usadas apenas as linhas de 2023, plano SIM, com Unidade da Federação preenchida e sem município ou região metropolitana. Essa filtragem evitou dupla contagem.

A quantidade total de registros na base principal foi compatível para as três Unidades da Federação.

| UF de ocorrência | Total SIM | Total geos.csv | Diferença | Validação        |
|------------------|-----------|----------------|-----------|------------------|
| Bahia            | 97.930    | 97.930         | 0         | Total compatível |
| Santa Catarina   | 46.746    | 46.746         | 0         | Total compatível |
| São Paulo        | 325.284   | 325.284        | 0         | Total compatível |

*Fonte: `resultados/validacoes/validacao_geos.csv`.*

### 7.2 Pareamento com `municipios_ibge.csv`

O pareamento municipal foi feito com `municipios_ibge.csv`, usando uma chave de seis dígitos. A tabela auxiliar possuía código municipal completo de sete dígitos (o ultimo dígito é um dígito verificador, cuja remoção não compromete o uso da chave como identificador único dos municípios), enquanto os códigos da base SIM estavam no padrão de seis dígitos. Por isso, foram usados os seis primeiros dígitos do código IBGE para compatibilização.

Foram pareados separadamente município de ocorrência (`CODMUNOCOR`) e município de residência (`CODMUNRES`). O número de linhas foi preservado: 469.960 linhas antes e 469.960 linhas depois do pareamento.

| Tipo       | Registros | Pareados | Sem correspondência | Sem código | \% pareados |
|------------|-----------|----------|---------------------|------------|-------------|
| Ocorrência | 469.960   | 469.956  | 4                   | 0          | \~100,00%   |
| Residência | 469.960   | 469.321  | 639                 | 0          | 99,86%      |

*Fonte: `resultados/validacoes/validacao_municipios.csv`.*

A análise municipal principal foi feita por ocorrência. O município de residência foi validado, mas não substituiu o recorte de ocorrência, pois os dois campos respondem a perguntas territoriais diferentes.

Os quatro valores sem correspondência identificados para o município de ocorrência possuiam códigos com os dois primeiros dígitos da UF, e os quatro dígitos que identificam o município continham zeros "0". Devido à baixa quantidade percentual relativa aos demais registros, esses valores foram considerados como erros de preenchimento, ou possíveis casos incomuns em que a informação foi comprometida antes do momento do registro do óbito.

## 8. Causas externas e mortes não naturais

Os registros associados a causas externas ou mortes não naturais foram identificados por uma combinação de três critérios: `CAUSABAS`, iniciada por V, W, X ou Y; `CIRCOBITO`, indicando acidente, suicídio, homicídio ou outros; ou `ACIDTRAB`, preenchido como sim. O local de ocorrência (`LOCOCOR`) não foi usado como critério isolado.

A Bahia teve a maior participação relativa desses registros, com 12.517 casos (12,78%). Santa Catarina teve 4.577 casos (9,79%), e São Paulo teve 22.935 casos (7,05%).

| UF de ocorrência | Total de óbitos | Causas externas ou mortes não naturais | \% na UF | Por causa básica externa | Por circunstância não natural | Com acidente de trabalho |
|----|----|----|----|----|----|----|
| São Paulo | 325.284 | 22.935 | 7,05% | 22.933 | 15.475 | 552 |
| Bahia | 97.930 | 12.517 | 12,78% | 12.513 | 10.770 | 207 |
| Santa Catarina | 46.746 | 4.577 | 9,79% | 4.577 | 4.200 | 299 |

*Fonte: `resultados/tabelas_resultado/resumo_causas_externas_uf.csv`.*

![Figura 6 – Causas externas ou mortes não naturais por Unidade da Federação](resultados/imagens/png/g07_causas_externas_uf.png)

Embora São Paulo tenha o maior número absoluto de casos de mortes não naturais (22.935), a Bahia apresenta a maior participação relativa dessas mortes em relação ao total de óbitos no estado (12,78%), seguida por Santa Catarina (9,79%) e São Paulo (7,05%). A tabela diferencia o total de "causas externas ou mortes não naturais" entre aquelas classificadas como "causa básica externa" e "circunstância não natural". Chama a atenção a alta proporção de mortes sob "circunstância não natural" na Bahia (10.770 de 12.517) em comparação com São Paulo (15.475 de 22.935).

A alta incidência de causas não naturais (12,78%) na Bahia reforça a observação sobre a Figura 5, em que as "Agressões" aparecem como uma causa de morte relevante. Isso fortalece a hipótese de que o perfil de mortalidade baiano está sendo impactado por causas externas, diferentemente do padrão de doenças crônicas observado nos outros estados. Contudo, ainda será necessária uma análise de dados sociais mais aprofundada para confirmar a tese em construção de que a mortalidade não natural na Bahia está concentrada nas populações jovens e negras com menor nível de escolaridade.

A comparação entre causa básica e circunstância do óbito indicou divergências entre os critérios. Houve registros com causa básica externa sem circunstância não natural e também registros com circunstância não natural sem causa básica externa. Essas situações foram mantidas como evidência de inconsistência ou diferença de preenchimento entre campos relacionados.

| UF de ocorrência | Situação | Registros | \% na UF |
|----|----|----|----|
| Bahia | Causa básica externa sem circunstância não natural | 1.747 | 1,78% |
| Bahia | Circunstância não natural sem causa básica externa | 4 | 0,00% |
| Santa Catarina | Causa básica externa sem circunstância não natural | 377 | 0,81% |
| São Paulo | Causa básica externa sem circunstância não natural | 7.460 | 2,29% |
| São Paulo | Circunstância não natural sem causa básica externa | 2 | 0,00% |

*Fonte: `resultados/tabelas_resultado/resumo_divergencia_causas_externas.csv`.*

`ACIDTRAB` foi usada como critério complementar. A categoria `Sim` foi pouco frequente, enquanto a ausência de preenchimento foi elevada. Isso limita conclusões sobre acidente de trabalho e justifica seu uso apenas como apoio.

| UF de ocorrência | Sim   | Não   | Ignorado | Não preenchido |
|------------------|-------|-------|----------|----------------|
| Bahia            | 0,21% | 1,98% | 1,03%    | 96,78%         |
| Santa Catarina   | 0,64% | 3,63% | 1,04%    | 94,69%         |
| São Paulo        | 0,17% | 1,44% | 0,89%    | 97,50%         |

*Fonte: `resultados/tabelas_resultado/resumo_acidtrab.csv`.*

## 9. Evidências diretas da base

A tabela abaixo reúne problemas ou particularidades observados diretamente nas saídas do projeto. Em todos os casos, a opção adotada foi preservar os registros e explicitar a limitação, em vez de excluir ou corrigir automaticamente informações sem evidência suficiente.

| Problema ou particularidade | Registros afetados | Tratamento adotado |
|----|----|----|
| Município de ocorrência sem correspondência no pareamento | 4 | Os registros foram preservados. A análise estadual não foi afetada, a limitação foi reportada e investigada. |
| Município de residência sem correspondência no pareamento | 639 | A variável de residência foi mantida como apoio, sem substituir o recorte principal por ocorrência. |
| `ACIDTRAB` não preenchido | 456.190 (97,07%) | `ACIDTRAB` foi usado apenas como evidência complementar de causas externas ou mortes não naturais. |
| `CIRCOBITO` não preenchido | 430.025 (91,50%) | A divergência entre `CAUSABAS` e `CIRCOBITO` foi analisada em tabela própria. |
| CIDs com múltiplas classificações | 104.008 (22,13%) | As classificações foram combinadas em uma única categoria para evitar duplicação de registros. |

*Fontes: `resultados/dicionarios/qualidade_dados.csv`, `resultados/validacoes/validacao_municipios.csv`, `resultados/tabelas_resultado/resumo_classificacao_causas.csv` e `resultados/tabelas_resultado/resumo_divergencia_causas_externas.csv`.*

A validação cruzada com `geos.csv` foi uma evidência positiva da consistência da quantidade total de registros na base principal por Unidade da Federação. Por outro lado, a presença de campos não preenchidos em `ACIDTRAB` e `CIRCOBITO`, além da existência de causas mal definidas e CIDs com múltiplos enquadramentos, impede conclusões mais fortes sobre mecanismos causais ou risco populacional.

## 10. Limitações

A análise deste relatório deve ser considerada apenas como descritiva. Não foram utilizadas populações estaduais ou municipais como denominador. Portanto, os resultados não representam taxas de mortalidade e não devem ser usados para afirmar maior ou menor risco populacional entre estados.

Os resultados por Unidade da Federação e município representam o local de ocorrência do óbito. Eles não descrevem necessariamente o local de residência da pessoa falecida. Além disso, a coluna que descreve essa informação possui elevado número de registros incompatíveis, o que prejudica a sua interpretação e discussão.

A classificação dos grupos de causa depende do preenchimento de `CAUSABAS` e da estrutura de `CID_agrupado.csv`. A categoria de causas mal definidas, especialmente na Bahia, limita a interpretação de parte dos óbitos, mas também é uma informação relevante e, portanto, foi mantida e destacada neste relatório.

A identificação de causas externas ou mortes não naturais é a mais complexa e depende de como a combinação entre `CAUSABAS`, `CIRCOBITO` e `ACIDTRAB` é proposta, podendo variar a depender do caminho definido.

## 11. Conclusão

A análise avaliou 469.960 registros de óbito em 2023 para a Bahia, Santa Catarina e São Paulo. São Paulo concentrou o maior volume absoluto, mas as comparações entre estados foram feitas por composição percentual, pois não foi utilizada a base populacional.

Os resultados indicam concentração dos óbitos em idades avançadas, com predominância da faixa de 75 anos ou mais nos três estados. A composição por raça/cor mostrou diferença entre as Unidades da Federação: a categoria "Negra" predominou na Bahia, enquanto a categoria "Branca" predominou em Santa Catarina e São Paulo. Na escolaridade, "Fundamental I" foi a categoria mais frequente.

Os principais grupos de causa básica também diferiram entre os estados. A Bahia apresentou maior peso relativo de "causas mal definidas e desconhecidas", enquanto Santa Catarina e São Paulo tiveram "doenças isquêmicas do coração" como principal grupo.

A discussão crítica sobre disparidade racial e de gênero nos números de óbitos foi desenvolvida ao longo da exposição dos resultados, porém ainda precisa de mais informações para se tornar uma conclusão forte.

As validações confirmaram compatibilidade dos dados por Unidade da Federação com `geos.csv` e preservação do número de linhas no pareamento com `municipios_ibge.csv`. A análise de causas externas ou mortes não naturais indicou maior participação relativa na Bahia, mas também mostrou divergências entre causa básica e circunstância do óbito.

Como próxima etapa, seria necessário incluir base populacional externa, comparar ocorrência e residência de forma mais detalhada e explorar padrões municipais com suporte geográfico.
