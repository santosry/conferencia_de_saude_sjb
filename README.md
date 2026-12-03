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
