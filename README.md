# São João da Barra: clima, saúde e território

Repositório de dados e análises sobre São João da Barra, RJ, com foco em clima, saúde pública e pressões territoriais ligadas ao Porto do Açu. O recorte principal é 2010 a 2025.

O trabalho combina três frentes:

1. Clima observado na estação mais próxima do município.
2. Agravos sensíveis ao clima, com destaque para dengue, chikungunya e zika.
3. Indicadores municipais dos Objetivos de Desenvolvimento Sustentável (ODS) e o debate sobre data centers de inteligência artificial no Açu.

## Por que arboviroses

Dengue, chikungunya e zika compartilham o mesmo vetor, o *Aedes aegypti*, e respondem de forma parecida a chuva, temperatura e condições de saneamento. Analisar as três juntas é mais informativo do que olhar apenas para dengue, por quatro motivos:

- permite comparar anos com circulação simultânea dos três vírus;
- reduz o risco de atribuir a dengue mudanças que também aparecem em chikungunya ou zika;
- mostra lacunas de notificação e de diagnóstico;
- aproxima a análise do cotidiano da vigilância municipal.

A leptospirose foi mantida como indicador complementar. Ela não é arbovirose, mas está associada a enchentes e à qualidade do saneamento, temas centrais para um município costeiro.

## Data centers de IA no Açu

O repositório também registra o debate sobre a instalação de data centers de inteligência artificial no Porto do Açu. A reportagem da Revista Visão Socioambiental, indicada no material de trabalho, informa que a empresa britânica Yamna reservou inicialmente 20 hectares, com direito preferencial de expansão para outros 20 hectares. A primeira fase prevê 250 MW de capacidade.

O ponto central não é apenas a energia elétrica. Data centers de grande porte também demandam água para refrigeração, infraestrutura de transmissão, geradores e área. Em São João da Barra, isso se soma a pressões já conhecidas: erosão costeira em Atafona, salinização, alteração de sistemas lagunares e industrialização acelerada.

O repositório não trata o empreendimento como fato consumado nem como solução automática de desenvolvimento. A proposta é organizar dados para perguntar: quanta água, quanta energia e quanto território serão mobilizados, e como esses usos serão avaliados em conjunto com os impactos acumulados já existentes.

Leitura externa sugerida: [reportagem da FENATI sobre o Rio e os data centers](https://fenati.org.br/rio-protagonismo-ia-projetos-data-centers-inovacao/).

## Estrutura

```text
SJB/
├── README.md
├── dados/
│   ├── brutos/                 # arquivos originais e cache de download
│   ├── tratados/               # séries prontas para análise
│   │   └── conferencia/        # dados baixados para a conferência
│   └── referencia/             # dados extraídos dos documentos baixados
├── documentos/                 # PDFs de referência
├── documentacao/               # log de execução e falhas
├── docs/                       # notas de método e fontes
├── figuras/                    # figuras em PNG
├── resultados/                 # logs das execuções
└── scripts/
    ├── 00_setup.R
    ├── 01_clima.R
    ├── 02_saude.R
    ├── 03_ods.R
    ├── 04_figuras.R
    ├── 05_artigos.R
    ├── 06_dados_conferencia.R
    ├── 07_figuras_conferencia.R
    └── run_all.R
```

## Como executar

Requisitos: R 4.5 ou superior e os pacotes `rmet`, `microdatasus`, `sidrar`, `geobr`, `censobr`, `vigiar`, `sf`, `dplyr`, `tidyr`, `readr`, `lubridate`, `ggplot2` e `patchwork`.

No diretório raiz do projeto:

```r
source("scripts/run_all.R")
```

Ou, etapa por etapa:

```bash
Rscript scripts/01_clima.R
Rscript scripts/02_saude.R
Rscript scripts/03_ods.R
Rscript scripts/04_figuras.R
Rscript scripts/05_artigos.R
Rscript scripts/06_dados_conferencia.R
Rscript scripts/07_figuras_conferencia.R
```

Os scripts usam cache. Se o arquivo horário do INMET já existe, o download é ignorado. No caso do SINAN e do SIM, cada ano é guardado em `dados/brutos/cache`, e apenas os anos ausentes são solicitados ao DataSUS.

## Produtos

Todas as figuras usam fundo branco, paleta viridis e saída em PNG a 300 dpi.

### Clima

- `dados/tratados/clima_sjb_2010_2025.csv`: série diária.
- `dados/tratados/clima_sjb_mensal_2010_2025.csv`: série mensal.
- `dados/tratados/clima_sjb_anual_2010_2025.csv`: série anual.
- `figuras/fig01_clima_sjb.png`.

A estação usada é a A620, a mais próxima da sede de São João da Barra. O script busca a série horária dessa estação e mantém o cache local.

### Saúde

- `dados/tratados/saude_sjb_2010_2025.csv`: casos confirmados, notificações, população e incidência por 100 mil habitantes.
- `dados/tratados/saude_arboviroses_sjb_2010_2025.csv`: recorte apenas de dengue, chikungunya e zika. É gravado antes da coleta de leptospirose e óbitos, para permitir conferência intermediária.
- `dados/tratados/arboviroses_sjb_mensal_2010_2025.csv`: série mensal de dengue, chikungunya e zika.
- `figuras/fig02_arboviroses_sjb.png`.

Critérios de classificação no SINAN:

- dengue: códigos de classificação final 1, 2, 3, 4, 10, 11 e 12;
- chikungunya: códigos 1 e 13;
- zika: código 1;
- leptospirose: código 1.

A data de referência é a data de início dos sintomas. Quando ela falta, usa-se a data de notificação.

### ODS

- `dados/referencia/ods_sjb_idsc_2026.csv`: escores dos 17 ODS extraídos do PDF do IDSC-BR 2026.
- `dados/tratados/ods_sjb_2026.csv`: escores com faixa recalculada.
- `dados/tratados/ods_sjb_prioridades_2026.csv`: objetivos ordenados do menor para o maior escore.
- `figuras/fig03_ods_sjb.png`.

O índice geral de São João da Barra é 54,84, classificado como médio. Os maiores escores estão nos ODS 12 (100,0), 7 (94,7) e 6 (83,7). Os menores estão nos ODS 14 (6,2), 15 (25,1) e 9 (33,1).

### Linha de costa

- `dados/referencia/linha_costa_atafona_taxas.csv`: taxas de variação da linha de costa por perfil entre Atafona e Grussaí, extraídas da Tabela 2 do artigo de Machado et al. (2024).
- `figuras/fig04_linha_costa_atafona.png`.

A figura mostra os perfis P3 a P10 no período de 1954 a 2018. Os perfis P3, P4 e P5 aparecem com erosão extrema, com taxas entre -5,39 e -3,88 m/ano. Os perfis P8, P9 e P10 aparecem com acreção, com taxas entre 3,22 e 3,43 m/ano.

### Data centers e infraestrutura

- `dados/referencia/data_centers_acu.csv`: área, capacidade elétrica, água e número de data centers citados na reportagem.
- `figuras/fig05a_data_centers_area.png`.
- `figuras/fig05b_data_centers_capacidade.png`.
- `figuras/fig05c_data_centers_loudoun.png`.

As três figuras usam escalas diferentes: área reservada pela Yamna no Açu, capacidade elétrica anunciada em megawatts e quantidade de data centers em Loudoun County. A comparação de capacidade é apenas indicativa, porque os números se referem a projetos e escopos distintos.

### Dados da conferência

Os dados complementares ficam em `dados/tratados/conferencia` e nos caches de `dados/brutos/conferencia`.

| Base | Período ou recorte | Arquivo principal | Uso |
| --- | --- | --- | --- |
| SIH/SUS | 2023 a 2025 | `sih_sjb_mensal.csv` e `sih_sjb_anual.csv` | Internações por arboviroses, doenças respiratórias e veiculação hídrica, com óbitos, UTI, permanência e custo |
| CNES | dezembro de 2025 | `cnes_estabelecimentos_sjb.csv`, `cnes_equipes_sjb.csv` e `cnes_leitos_sjb.csv` | Oferta de estabelecimentos, equipes e leitos |
| SINASC | 2020 a 2024 | `sinasc_sjb_anual.csv` | Nascimentos, baixo peso, prematuridade e consultas de pré-natal |
| SIM | 2010 a 2025 | `sim_materno_infantil_sjb.csv` | Óbitos infantis e maternos |
| Censo 2022 | setores censitários | `censo2022_setores_basico_sjb.csv`, `censo2022_setores_domicilio_sjb.csv` e `censo2022_setores_pessoas_sjb.csv` | População, domicílios e características dos setores |
| Saneamento | Censo 2022 | `saneamento_sjb_2022.csv` | Água de rede geral, esgoto e ausência de banheiro |
| Geobr | 2019, 2022 e 2025 | `setores_sjb_2022.gpkg` e arquivos de `dados/brutos/conferencia/geobr` | Malha municipal, setores, área urbana e estabelecimentos de saúde |
| VIGIAR | Rio de Janeiro, 2011 a 2025 | `vigiar_indicadores_rj.csv` | Mortalidade atribuível à poluição do ar no estado |

Figuras geradas:

- `figuras/fig06_internacoes_sjb.png`
- `figuras/fig07_saneamento_sjb.png`
- `figuras/fig08_populacao_setores_sjb.png`
- `figuras/fig09_sinasc_sjb.png`
- `figuras/fig10_equipes_sjb.png`
- `figuras/fig11_vigiar_rj.png`

O SIH foi baixado para 2023 a 2025. A série pode ser ampliada mudando `anos_sih` no script. O VIGIAR tem limitação de API para a base municipal. Por isso, os indicadores salvos são estaduais. SNIS, CEMADEN, ANA, INEA e ANEEL ainda dependem de coleta em portais próprios, registrada em `fontes_pendentes.csv`.

### Notas de método

- `docs/metodologia.md`: notas de método, limites e decisões de análise.
- `docs/fontes.md`: descrição dos documentos usados.
- `docs/dados_conferencia.md`: situação dos dados baixados e pendências para a conferência municipal de saúde.

## Resultados

### Clima

![Série anual de temperatura e chuva em São João da Barra](figuras/fig01_clima_sjb.png)

A estação A620 registrou média anual de 24,0 °C entre 2010 e 2025. As médias anuais ficaram entre 23,0 °C e 25,1 °C. A chuva acumulada variou de 327 mm a 980 mm no período. A série mostra anos mais secos e anos mais chuvosos, o que ajuda a comparar os picos de arboviroses com a disponibilidade de água e as condições de temperatura.

### Arboviroses

![Casos confirmados de dengue, chikungunya e zika](figuras/fig02_arboviroses_sjb.png)

Dengue teve o maior pico em 2010, com 131 casos confirmados. Chikungunya cresceu a partir de 2018 e chegou a 198 casos em 2019. Zika teve o maior registro em 2016, com 9 casos. Os anos de 2022 a 2024 não tinham arquivo de dengue disponível no DataSUS no momento da coleta. Chikungunya ficou sem arquivo de 2010 a 2013 e zika de 2010 a 2014.

### ODS

![Desempenho dos ODS em São João da Barra](figuras/fig03_ods_sjb.png)

O índice geral do município é 54,84, classificado como médio. Os melhores resultados estão nos ODS 12 (100,0), 7 (94,7) e 6 (83,7). Os menores escores estão nos ODS 14 (6,2), 15 (25,1) e 9 (33,1). A leitura sugere avanço em energia, água e consumo, mas fragilidade em vida na água, vida terrestre e infraestrutura.

### Linha de costa

![Variação da linha de costa entre Atafona e Grussaí](figuras/fig04_linha_costa_atafona.png)

Os perfis P3, P4 e P5 apresentam erosão extrema no período de 1954 a 2018, com taxas de -5,39, -4,71 e -3,88 m/ano. Os perfis P8, P9 e P10 apresentam acreção, com taxas entre 3,22 e 3,43 m/ano. O contraste mostra que a erosão em Atafona ocorre junto com avanço da linha de costa em Grussaí.

### Data centers

![Área reservada pela Yamna no Açu](figuras/fig05a_data_centers_area.png)

A Yamna reservou 20 hectares no Porto do Açu, com direito preferencial de expansão para outros 20 hectares.

![Capacidade elétrica anunciada de data centers](figuras/fig05b_data_centers_capacidade.png)

A primeira fase do projeto no Açu prevê 250 MW. Os exemplos internacionais citados na reportagem são bem maiores: cerca de 2.000 MW para o complexo Colossus, da xAI, e mais de 30.000 MW nos anúncios agregados da OpenAI. Os números têm escopos diferentes e servem como ordem de grandeza, não como comparação direta.

![Data centers em Loudoun County](figuras/fig05c_data_centers_loudoun.png)

Loudoun County, na Virgínia, tem 199 data centers em operação e cerca de 30 planejados. O caso ajuda a visualizar como a concentração de empreendimentos transforma energia, água e uso do solo em uma mesma região.

### Internações hospitalares

![Internações por grupo de causa em São João da Barra](figuras/fig06_internacoes_sjb.png)

Em 2023, o SIH registrou 76 internações por arboviroses, 527 por doenças respiratórias e 12 por doenças de veiculação hídrica. Em 2024 foram 60, 509 e 14. Em 2025, os valores foram 2, 540 e 28. As doenças respiratórias concentram a maior carga e também o maior número de óbitos: 32 em 2023, 49 em 2024 e 57 em 2025. O ano de 2025 ainda está sujeito a atualização.

### Saneamento

![Indicadores de saneamento em São João da Barra](figuras/fig07_saneamento_sjb.png)

No Censo 2022, 76,8% dos domicílios usavam a rede geral como principal forma de abastecimento de água. Apenas 26,6% tinham esgoto em rede geral, rede pluvial ou fossa ligada à rede. Dois domicílios não tinham banheiro nem sanitário, o que representa 0,01% do total.

### População por setor censitário

![População por setor censitário em São João da Barra](figuras/fig08_populacao_setores_sjb.png)

O município tem 152 setores censitários e 36.573 habitantes no Censo 2022. A densidade mediana é de cerca de 885 habitantes por km². Os setores mais escuros concentram a maior população e ajudam a localizar áreas prioritárias para vigilância, atenção primária e saneamento.

### Saúde da mulher e da criança

![Indicadores de nascimento em São João da Barra](figuras/fig09_sinasc_sjb.png)

O SINASC registrou 2.618 nascimentos entre 2020 e 2024. No conjunto, 8,4% nasceram com baixo peso, 9,5% foram prematuros e 79,6% tiveram sete ou mais consultas de pré-natal. A prematuridade subiu de 6,9% em 2020 para 11,4% em 2024, enquanto a cobertura de sete ou mais consultas passou de 77,7% para 82,8%.

### Equipes de saúde

![Equipes de saúde em São João da Barra](figuras/fig10_equipes_sjb.png)

O CNES de dezembro de 2025 registra 12 equipes de Saúde da Família, 19 equipes de Saúde Bucal e 2 equipes de Atenção Primária. A distribuição ajuda a discutir cobertura e organização territorial da atenção básica.

### Poluição do ar

![Mortalidade atribuível à poluição do ar no Rio de Janeiro](figuras/fig11_vigiar_rj.png)

O VIGIAR estima óbitos atribuíveis à poluição do ar no estado do Rio de Janeiro. Os dados são estaduais porque a API do painel não retornou a base municipal completa de São João da Barra. As estimativas servem como contexto para o debate sobre qualidade do ar e saúde, mas não substituem uma série municipal.

## Fontes

| Arquivo | Uso no projeto |
| --- | --- |
| `documentos/ods_sjb.pdf` | Escores do IDSC-BR 2026 para São João da Barra |
| `documentos/plano_de_saude.pdf` | Contexto municipal de saúde e vigilância |
| `documentos/plano_de_assistência_social.pdf` | Vulnerabilidade social e territorial |
| `documentos/conferência_de_saúde.pdf` | Emergências climáticas, justiça socioambiental e SUS |
| `documentos/dinâmica_costeira_atafona.pdf` | Erosão costeira e dinâmica do delta do Paraíba do Sul |
| `documentos/Quando a paisagem distópica de Matteo Wong chegar ao Açu.pdf` | Data centers de IA, água, energia e território |

Os dados do IDSC-BR e do projeto Yamna foram extraídos dos PDFs e ficam em `dados/referencia`. Não há nova coleta desses valores.

## Método em resumo

O clima é agregado a partir de dados horários do INMET. A saúde vem do SINAN e do SIM, com filtro pelo código de residência de São João da Barra (330500). A população usa Censo 2010, Censo 2022 e estimativas do IBGE, com interpolação geométrica para 2023.

Os indicadores de saúde são apresentados em número de casos e em incidência por 100 mil habitantes. A série mensal de arboviroses foi criada para permitir comparação direta com chuva e temperatura.

## Limites

- A estação A620 é a mais próxima disponível, mas ainda representa a região, não microclimas locais.
- Os dados do SINAN dependem da notificação e do encerramento dos casos. Subnotificação e atraso de digitação afetam as séries.
- Alguns anos de dengue não estavam disponíveis no DataSUS no momento da coleta. O script registra essas falhas em `documentacao/log_erros.txt`.
- O IDSC-BR é um índice municipal. Ele não substitui uma análise intraurbana por bairro, comunidade ou território.
- O projeto de data center está em fase de anúncio e planejamento. Os números de área e capacidade são os divulgados na reportagem, não medições independentes.

## Dados para a conferência municipal de saúde

A conferência pode ganhar mais força se a análise combinar os dados já organizados com outras bases disponíveis publicamente. As prioridades são:

- **Internações e óbitos por arboviroses, doenças respiratórias e doenças de veiculação hídrica.** Fontes: SIH/SUS e SIM, no DataSUS. Ajudam a medir a carga sobre a rede, não apenas a notificação.
- **Cobertura da atenção primária e composição das equipes.** Fontes: CNES e e-SUS APS. Permitem discutir acesso, território e capacidade de resposta.
- **Saneamento e água.** Fontes: SNIS, IBGE e operadores locais. Água tratada, esgoto coletado e resíduos são determinantes para arboviroses, leptospirose e doenças diarreicas.
- **Vigilância de eventos extremos.** Fontes: CEMADEN, Defesa Civil, ANA e INMET. Chuva extrema, nível de rios, maré e alertas de desastre ajudam a cruzar clima com saúde.
- **Vulnerabilidade social.** Fontes: CadÚnico, Bolsa Família, Censo 2022 por setor censitário e Atlas do Desenvolvimento Humano. Permitem olhar bairros, comunidades tradicionais e população rural.
- **Saúde da mulher e da criança.** Fontes: SINASC e SIM. Pré-natal, baixo peso ao nascer, prematuridade e mortalidade infantil são sensíveis a calor, água e acesso.
- **Saúde mental e violência.** Fontes: SINAN, SIM e registros da rede. Desastres, deslocamentos e perda de território afetam diretamente esses indicadores.
- **Vigilância da qualidade da água e do ar.** Fontes: INEA, ANA e monitoramento municipal. Importante para lagunas, costa e áreas industriais.
- **Licenciamento e uso do território.** Fontes: INEA, ANEEL, prefeitura e estudos ambientais do Porto do Açu. Ajudam a discutir data centers, demanda hídrica e impactos cumulativos.

Parte dessa lista já está no repositório: SIH, CNES, SINASC, SIM, Censo 2022 por setor, saneamento do Censo 2022 e indicadores estaduais do VIGIAR. Ainda faltam SNIS, CEMADEN, ANA, INEA e ANEEL, que dependem de portais ou solicitação institucional.

Para a conferência, o recorte mais útil é mensal e por território. A série mensal de arboviroses permite cruzar saúde com chuva e temperatura. O passo seguinte é desagregar os dados por bairro, faixa etária e raça/cor, quando a base permitir.

## Próximos passos

- Ampliar o SIH para os anos anteriores a 2023.
- Buscar SNIS, CEMADEN, ANA, INEA e ANEEL nos portais de origem.
- Comparar a incidência mensal das arboviroses com chuva e temperatura.
- Mapear a sobreposição entre expansão industrial, vulnerabilidade social e risco costeiro.
- Preparar uma nota técnica curta para a conferência municipal de saúde.
