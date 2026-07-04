# DECISOES.md

Este documento registra as principais decisões metodológicas adotadas no projeto. A organização segue a ordem de execução dos scripts, deixando `00_config.R` ao final por ser um arquivo de configuração e de apoio ao fluxo.

## `01_importacao.R` — Importação e inspeção inicial

### Bases importadas

Foram importadas as bases usadas no projeto:

-   `sim_2023_sp_ba_sc.csv`;
-   `geos.csv`;
-   `CID_agrupado.csv`;
-   `CID.csv`;
-   `vars_label.csv`;
-   `municipios_ibge.csv`.

O arquivo `Mortalidade_GeralEstrutura.pdf` foi usado como documento de apoio para interpretação das variáveis do SIM. O arquivo `RELATORIO_DTB_BRASIL_2025_MUNICIPIOS.xls` foi mantido na estrutura de entrada como referência territorial, mas a análise municipal principal foi realizada com `municipios_ibge.csv`.

### Regra de importação

As bases em `.csv` foram importadas inicialmente como texto. Essa decisão foi tomada para preservar códigos, zeros à esquerda e chaves territoriais. A conversão para datas ou números foi feita apenas nas etapas em que isso era necessário.

### Inspeção inicial

Foram geradas tabelas de inspeção com número de linhas, número de colunas, classe importada das variáveis, número e percentual de dados ausentes, número de valores distintos e comparação entre tipos importados e tipos esperados no dicionário `vars_label.csv`.

A tabela `qualidade_dados.csv` foi criada como evidência inicial da qualidade e da completude das principais variáveis.

### Variáveis priorizadas

Na inspeção inicial foram priorizadas as variáveis necessárias para a análise:

-   identificação do registro: `contador`;
-   data e ano do óbito: `DTOBITO`, `ANO`;
-   tipo de óbito: `TIPOBITO`;
-   idade: `IDADE`;
-   sexo: `SEXO`;
-   raça/cor: `RACACOR`;
-   escolaridade: `ESC`, `ESC2010`;
-   local de ocorrência: `LOCOCOR`;
-   causa básica: `CAUSABAS`;
-   circunstância e acidente de trabalho: `CIRCOBITO`, `ACIDTRAB`;
-   município de residência e ocorrência: `CODMUNRES`, `CODMUNOCOR`;
-   Unidade da Federação de ocorrência: `CO_UF`, `NO_UF`.

## `02_tratamento.R` — Tratamento das variáveis principais

### Tratamento da variável `IDADE`

A variável `IDADE` não foi convertida diretamente para número, pois segue a codificação do SIM. Foi criada uma variável auxiliar `idade_codigo`, com três caracteres, e depois foram derivadas `idade_unidade`, `idade_anos` e `faixa_etaria`.

A regra adotada foi:

-   `000` e `999`: classificados como idade ignorada;
-   `001` a `060`: minutos, convertidos para `idade_anos = 0`;
-   `100`: menos de 1 hora, convertido para `idade_anos = 0`;
-   `101` a `123`: horas, convertido para `idade_anos = 0`;
-   `200`: menos de 1 dia, convertido para `idade_anos = 0`;
-   `201` a `229`: dias, convertido para `idade_anos = 0`;
-   `300`: menos de 1 mês, convertido para `idade_anos = 0`;
-   `301` a `311`: meses, convertido para `idade_anos = 0`;
-   `400`: menos de 1 ano, convertido para `idade_anos = 0`;
-   `401` a `599`: idade em anos, calculada por `idade_num - 400`;
-   demais códigos: classificados como código não previsto.

A decisão de converter todas as idades menores de 1 ano para `0` em `idade_anos` foi adotada para permitir a criação de faixas etárias, que eram o foco principal dessa variável na análise. Por conta disso, a interpretação detalhada da idade infantil fica limitada, já que a análise envolveria unidades de medida de idade diferentes. Caso seja relevante o seu uso, seria necessária uma codificação em categorias próprias (como, por exemplo, frações de ano) para ser usada juntamente com a idade em anos.

### Faixas etárias

As faixas etárias foram criadas da seguinte forma:

-   menor de 1 ano;
-   1 a 4 anos;
-   5 a 14 anos;
-   15 a 29 anos;
-   30 a 44 anos;
-   45 a 59 anos;
-   60 a 74 anos;
-   75 anos ou mais;
-   ignorada;
-   código não previsto.

Essa divisão foi usada para produzir indicadores comparáveis entre as Unidades da Federação.

### Tratamento da variável sexo

A variável `SEXO` foi padronizada em homem, mulher e ignorado. Valores ausentes, ignorados ou não previstos foram mantidos como `Ignorado`. Essa decisão evita excluir registros e deixa explícito o volume de informação sem classificação prevista para a base, que pode inclusive conter pessoas não binárias ou outros grupos diversos.

### Tratamento da variável raça/cor

A variável `RACACOR` foi agregada para consolidar grupos analíticos:

-   `Branca`;
-   `Negra`: preta + parda;
-   `Outras`: amarela + indígena;
-   `Não declarado/ignorado`.

Valores ausentes, ignorados ou fora do previsto foram classificados como `Não declarado/ignorado`.

### Tratamento da variável escolaridade

A variável de escolaridade foi construída a partir da integração das bases `ESC2010` e `ESC`. A `ESC2010` foi adotada como fonte primária pois possui um método de classificação mais atualizado. A base `ESC` foi utilizada como suporte para mitigar a perda de dados, aproveitando informações que, de outra forma, seriam descartadas.

Registros sem informação ou que não se enquadraram no mapeamento foram categorizados como 'Não informado' ou 'Ignorado'.

Esta abordagem teve como objetivo maximizar o aproveitamento dos dados e manter a transparência sobre as lacunas na coleta de dados.

### Tratamento da variável local de ocorrência

A variável `LOCOCOR` (local de ocorrência) foi padronizada e usada como recorte descritivo. Ele não foi usado sozinha para classificar causa externa ou morte não natural.

### Tratamento da variável data

A variável `DTOBITO` foi convertida para data, usando o formato dia, mês e ano. A partir dela foram criadas `DTOBITO_data`, `ano_obito` e `mes_obito`, permitindo análises com referência em diferentes escalas de tempo.

### Padronização das chaves territoriais

Para viabilizar o pareamento entre os dados das Unidades Federativas, os códigos de município foram padronizados para seis dígitos. O código do IBGE possui 7 dígitos, sendo o último apenas um verificador, foi feita a remoção de caracteres não numéricos e exclusão do dígito verificador (o 7º dígito da chave original). A extração dos seis primeiros mantém a identidade única do município, permitindo a compatibilidade entre as bases de dados.

## `03_validacao_geografica.R` — Validação geográfica e pareamento municipal

### Diferença entre `CODMUNOCOR` e `CODMUNRES`

-   `CODMUNOCOR`: representa o município onde o óbito ocorreu;

-   `CODMUNRES`: representa o município de residência da pessoa falecida.

Essas variáveis foram mantidas separadas, pois não têm o mesmo significado territorial. A análise principal usa município de ocorrência, com `NO_UF`.

### Pareamento com `municipios_ibge.csv`

A tabela `municipios_ibge.csv` foi usada para adicionar o nome do município de ocorrência e de residência. A base auxiliar possuía código municipal completo de sete dígitos. Na base SIM, os códigos municipais aparecem no padrão de seis dígitos. Por isso, a chave usada no pareamento foi formada pelos seis primeiros dígitos do código IBGE.

Foram criadas duas tabelas auxiliares: uma para município de ocorrência e uma para município de residência. O pareamento foi feito por `left_join` para preservar todos os registros da base principal.

### Validação do pareamento

Foram criadas tabelas para verificar se `join` preservou o número de linhas, a quantidade de registros que tinham código municipal, a quantidade de registros que foram pareados, a quantidade de registros que tinham código mas não foram encontrados em `municipios_ibge.csv`, a quantidade de registros que estavam sem código e se a chave municipal de seis dígitos ficou duplicada na base auxiliar.

Também foram geradas tabelas específicas para códigos não pareados para permitir a tomada de decisão e a abordagem de manipulação e visualização dos dados.

### Validação com `geos.csv`

A base `geos.csv` contém múltiplos níveis geográficos. Por isso, não foi feita soma direta de todas as linhas. Para comparar a quantidade total de registros na base principal por Unidade da Federação, foram filtradas apenas as linhas:

-   ano igual a 2023;
-   plano/base igual a `sim`;
-   Unidade da Federação preenchida;
-   região metropolitana vazia;
-   município vazio;
-   Unidade da Federação presente na base principal.

Essa filtragem foi usada para evitar dupla contagem.

## `04_classificacao_causas.R` — Classificação das causas básicas de morte

### Uso de `CID_agrupado.csv`

A classificação da causa básica foi feita com `CAUSABAS` e `CID_agrupado.csv`.

### Regra de classificação

A regra adotada foi:

1.  padronizar `CAUSABAS`;
2.  usar os três primeiros caracteres do código;
3.  converter o código CID em uma ordem comparável;
4.  comparar o código da causa básica com os intervalos `codini` e `codfim`;
5.  atribuir o grupo de causa correspondente.

A ordenação foi feita convertendo a letra do CID em número e agregando-a aos dois dígitos seguintes. Essa regra permite comparar códigos como intervalos.

### Códigos não classificados

Foi gerada a tabela `cid_nao_classificados.csv` com códigos de `CAUSABAS` que não encontraram grupo em `CID_agrupado.csv`. Essa tabela foi mantida como evidência de validação e como limitação da classificação.

## `05_indicadores.R` — Indicadores descritivos

### Distribuições solicitadas

Foram geradas tabelas para sexo e raça/cor; sexo, raça/cor e escolaridade; sexo, raça/cor e faixa etária; escolaridade por Unidade da Federação; faixa etária por Unidade da Federação; e local de ocorrência por Unidade da Federação.

Os percentuais foram calculados dentro de cada Unidade da Federação. Essa decisão permite comparar a composição dos registros entre a Bahia, Santa Catarina e São Paulo, sem a necessidade de uma base populacional. Contudo, dados sobre o perfil socioeconômico dos estados iriam fortalecer ainda mais as possibilidades de análises comparativas.

### Principais grupos de causas

Foram identificados os principais grupos de causas por Unidade da Federação a partir de `indicadores_causas`. A tabela `top_causas_uf.csv` mantém os principais grupos por Unidade da Federação com nomes completos.

### Municípios de ocorrência

Foi criada a tabela de principais municípios de ocorrência por Unidade da Federação. Essa tabela usa `NO_MUNICIPIO_OCOR`, não município de residência.

## `06_graficos.R` — Visualizações descritivas

### Decisão geral dos gráficos

O gráfico da quantidade total de registros na base principal por Unidade da Federação usa contagem absoluta para apresentar o volume de óbitos por Unidade da Federação de ocorrência. Os demais gráficos usam percentuais dentro da Unidade da Federação. Essa decisão reduz o efeito do tamanho diferente das bases estaduais e evita interpretar os resultados como taxas populacionais.

### Grupos de causa no gráfico

No gráfico dos principais grupos de causa, foram exibidos os oito principais grupos por Unidade da Federação. Essa decisão foi tomada para manter a legibilidade. Os nomes longos foram resumidos apenas no gráfico. As tabelas preservam os nomes completos e permitem análises de causas específicas.

## `07_causas_externas.R` — Causas externas, mortes não naturais e circunstâncias do óbito

### Critério de identificação

Foram classificados como causas externas ou mortes não naturais os registros que atenderam a pelo menos um dos critérios:

-   `CAUSABAS`: iniciada por V, W, X ou Y;
-   `CIRCOBITO`: indicando acidente, suicídio, homicídio ou outros;
-   `ACIDTRAB`: igual a sim.

A variável `CIRCOBITO` foi padronizada em acidente, suicídio, homicídio, outros, ignorado, não preenchido e valor não previsto. Os quatro primeiros grupos foram considerados como morte não natural. A variável `ACIDTRAB` foi padronizada em sim, não, ignorado, não preenchido e valor não previsto. Por conta disso, apenas `Sim` foi usado como evidência de relação com acidente de trabalho.

### Divergências entre critérios

Foi criada uma classificação para comparar `CAUSABAS` e `CIRCOBITO`:

-   causa básica externa e circunstância não natural;
-   causa básica externa sem circunstância não natural;
-   circunstância não natural sem causa básica externa;
-   sem evidência pelos dois critérios.

Essa tabela foi criada porque `CAUSABAS` e `CIRCOBITO` são variáveis relacionadas, mas não equivalentes.

### Limitações da classificação

O critério é descritivo e depende do preenchimento das variáveis. Divergências entre causa básica, circunstância do óbito e acidente de trabalho não foram corrigidas automaticamente. Elas foram mantidas como resultado de validação.

## `08_graficos_causas_externas.R` — Visualizações de causas externas

### Gráficos gerados

Foram criados gráficos para percentual de causas externas ou mortes não naturais por Unidade da Federação, concordância e divergência entre causa básica e circunstância do óbito, preenchimento de `ACIDTRAB` e perfil etário dos registros classificados como causas externas ou mortes não naturais.

## `00_config.R` — Configuração, caminhos e funções auxiliares

### Pacotes, Caminhos e Organização das saídas

O script define os pacotes usados no projeto e instala os pacotes ausentes com `installed.packages()` e `install.packages()`. O projeto usa caminhos relativos a partir do diretório de trabalho. A pasta principal esperada é a pasta do projeto. As entradas ficam em `dados_brutos/` e as saídas em `resultados/`. Essa decisão evita caminhos absolutos e facilita a reprodução do projeto em outro computador.

### Organização das saídas

As saídas foram organizadas em subpastas: `bases_processadas`; `dicionarios`; `validacoes`; `indicadores`; `tabelas_resultado`; `imagens/png`; `imagens/pdf`. Essa separação foi adotada para facilitar a conferência dos produtos gerados e a montagem do relatório.

### Funções auxiliares

Foram criadas funções para tarefas que seriam executadas mais de uma vez, como criar diretórios de saída, verificar a estrutura do projeto, ler arquivos `.csv`, resumir dimensões das bases, calcular qualidade das variáveis e salvar gráficos em PNG e PDF.

### Padrão visual

O tema dos gráficos foi definido no `00_config.R`, com fundo branco, grade discreta, paletas fixas e rótulos numéricos em formato brasileiro. As cores e rótulos foram padronizados para manter consistência entre os gráficos.

## Limitações gerais

A análise é descritiva. Não foram calculadas taxas de mortalidade por população.

Os resultados por Unidade da Federação se referem ao local de ocorrência do óbito.

A classificação de causas depende da qualidade do preenchimento de `CAUSABAS` e da cobertura da tabela `CID_agrupado.csv`.

As variáveis `CIRCOBITO` e `ACIDTRAB` foram usadas como apoio para classificar causas externas ou mortes não naturais, mas podem ter ausência, preenchimento ignorado ou divergência em relação à causa básica.

## O que eu faria diferente com mais tempo

Com mais tempo, eu incluiria uma base populacional externa validada para calcular taxas por 100 mil habitantes. Também buscaria o perfil socioeconômico de cada estado para poder comparar as análises percentuais com maior criticidade.

Faria uma comparação mais detalhada entre município de ocorrência e município de residência, principalmente para identificar deslocamentos territoriais em registros de óbito. Realizaria também uma análise mais detalhada dos registros de pessoas com menos de 1 ano e tentaria explorar mais as variáveis do banco de dados que não foram utilizadas na análise, para compreender melhor o comportamento do banco e tentar extrair mais informações dos dados.

Iria também propor visualizações georreferenciadas dentro dos estados, cruzando as variáveis com as malhas do IBGE, para tentar identificar possíveis padrões geográficos nos dados.
