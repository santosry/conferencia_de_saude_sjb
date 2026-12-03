# Fontes e documentos

## Documentos baixados

### `ods_sjb.pdf`

Página do IDSC-BR, Índice de Desenvolvimento Sustentável das Cidades Brasil, para São João da Barra. Contém a pontuação geral, a classificação, a população, o código IBGE, os escores dos 17 ODS e a distribuição dos 100 indicadores nas faixas do painel.

Uso: base para `dados/referencia/ods_sjb_idsc_2026.csv` e para a figura dos ODS.

### `plano_de_saude.pdf`

Plano municipal de saúde. Serve para contextualizar a rede de atenção, a vigilância epidemiológica e as prioridades locais de saúde.

Uso: contexto e conferência de indicadores. Não foi feita extração automática de tabelas.

### `plano_de_assistência_social.pdf`

Plano municipal de assistência social. Serve para contextualizar vulnerabilidade social, territórios e população atendida pela proteção social.

Uso: contexto qualitativo e apoio à leitura dos indicadores de saúde e de território.

### `conferência_de_saúde.pdf`

Documento orientador da Conferência Nacional de Saúde, com discussão sobre emergências climáticas, justiça socioambiental, racismo ambiental e fortalecimento do SUS.

Uso: referencial político e conceitual para a relação entre clima, saúde e desigualdade.

### `dinâmica_costeira_atafona.pdf`

Artigo da Revista Brasileira de Geomorfologia sobre a dinâmica da linha de costa no delta do rio Paraíba do Sul, com foco em Atafona e Grussaí. O texto trata de erosão costeira, sedimentação e métodos de análise entre 1954 e 2018.

Uso: contextualiza a vulnerabilidade costeira de São João da Barra e a pressão territorial na região do Açu. As taxas de variação da linha de costa por perfil foram transcritas para `dados/referencia/linha_costa_atafona_taxas.csv` e deram origem à figura `fig04_linha_costa_atafona.png`.

### `Quando a paisagem distópica de Matteo Wong chegar ao Açu.pdf`

Reportagem da Revista Visão Socioambiental, de 4 de setembro de 2026, assinada por Marcos Pedlowski. Discute a infraestrutura material dos data centers de inteligência artificial e o projeto da Yamna no Porto do Açu.

Dados citados na reportagem e registrados no repositório:

- 20 hectares reservados inicialmente pela Yamna no complexo do Açu;
- direito preferencial de expansão para outros 20 hectares;
- 250 MW de capacidade na primeira fase;
- exemplos internacionais de consumo de energia e água em data centers.

Uso: base para `dados/referencia/data_centers_acu.csv` e para as figuras `fig05a_data_centers_area.png`, `fig05b_data_centers_capacidade.png` e `fig05c_data_centers_loudoun.png`.

## Fontes de dados externas

- INMET, estação automática A620, dados horários de 2010 a 2025.
- SINAN/DATASUS, dengue, chikungunya, zika e leptospirose.
- SIM/DATASUS, óbitos por residência.
- SIH/SUS, internações hospitalares.
- SINASC/DATASUS, nascidos vivos.
- CNES/DATASUS, estabelecimentos, equipes e leitos.
- IBGE, Censo 2010, Censo 2022, SIDRA 6803 e 6805.
- geobr e censobr, malhas e dados do Censo 2022 por setor.
- VIGIAR, indicadores de saúde associados à poluição do ar.
- IDSC-BR 2026, Instituto Cidades Sustentáveis.

## Links de contexto

- Reportagem da FENATI sobre o Rio de Janeiro, inteligência artificial e data centers: <https://fenati.org.br/rio-protagonismo-ia-projetos-data-centers-inovacao/>
- Reportagem da Revista Visão Socioambiental: <https://visaosocioambiental.com.br/quando-a-paisagem-distopica-de-matteo-wong-chegar-ao-acu/>

## Cuidados de uso

Os documentos têm naturezas diferentes: plano municipal, documento de conferência, artigo científico e reportagem. O repositório usa cada um para uma finalidade distinta e não trata todos como se fossem dados primários.

Os valores extraídos dos PDFs foram transcritos manualmente. Antes de uso em publicação, recomenda-se conferência contra o documento original.
