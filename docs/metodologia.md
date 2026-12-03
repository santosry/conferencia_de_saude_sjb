# Notas de método

## 1. Recorte territorial

Município: São João da Barra, Rio de Janeiro.
Código IBGE: 3305000.
Código DataSUS de residência: 330500.
Período principal: 2010 a 2025.

## 2. Clima

Fonte: Instituto Nacional de Meteorologia (INMET), dados horários da estação automática A620.

A estação foi escolhida por ser a mais próxima da sede municipal. Se o arquivo horário já estiver em `dados/brutos/clima_horario_A620_2010_2025.rds`, o script não faz nova coleta.

Agregações:

- diária: temperatura máxima, mínima e média, precipitação acumulada e número de horas com dado;
- mensal: média das temperaturas, soma da chuva e dias com dado;
- anual: média da temperatura, chuva total e dias com dado.

A precipitação é tratada como acumulada. A temperatura média é calculada a partir das médias diárias, não pela média de todas as horas do ano.

## 3. População

Fontes:

- Censo 2010, IBGE, SIDRA 202.
- Censo 2022, IBGE, SIDRA 4709.
- Estimativas populacionais, IBGE, SIDRA 6579.

O ano de 2023 é interpolado geometricamente entre a população do Censo 2022 e a estimativa de 2024:

```text
populacao_2023 = raiz_quadrada(populacao_2022 * populacao_2024)
```

A interpolação geométrica é usada porque a população cresce de forma multiplicativa. A escolha está registrada na coluna `fonte_populacao`.

## 4. Arboviroses e outros agravos

Fonte: Sistema de Informação de Agravos de Notificação (SINAN), acessado pelo pacote `microdatasus`.

Sistemas usados:

- `SINAN-DENGUE`;
- `SINAN-CHIKUNGUNYA`;
- `SINAN-ZIKA`;
- `SINAN-LEPTOSPIROSE`.

Filtro: `ID_MN_RESI` igual a 330500.

Data de referência: `DT_SIN_PRI`, com uso de `DT_NOTIFIC` quando a data de sintomas está ausente. O ano epidemiológico é o ano dessa data.

Classificação final considerada confirmada:

| Agravo | Códigos em `CLASSI_FIN` |
| --- | --- |
| Dengue | 1, 2, 3, 4, 10, 11, 12 |
| Chikungunya | 1, 13 |
| Zika | 1 |
| Leptospirose | 1 |

O código 5 é tratado como descartado. Os códigos 8 e 9 são tratados como inconclusivos quando aparecem. A série de chikungunya admite os códigos 1 e 13 porque diferentes versões do sistema usam numeração distinta para caso confirmado.

A série mensal usa o mês da data de referência. Meses sem notificação em anos com arquivo disponível recebem zero. Anos sem arquivo ficam marcados como ausentes, e não como zero.

## 5. Óbitos

Fonte: Sistema de Informação sobre Mortalidade (SIM), arquivo `SIM-DO`.

Filtro: `CODMUNRES` igual a 330500.

Indicadores:

- óbitos por doenças respiratórias: causas CID-10 iniciadas por J;
- óbitos por causas externas relacionadas a desastres: CID-10 X30 a X39.

Esses indicadores são complementares. Eles não esgotam a relação entre clima e saúde.

## 6. ODS

Fonte: Índice de Desenvolvimento Sustentável das Cidades Brasil (IDSC-BR) 2026, PDF baixado em 3 de dezembro de 2026.

Os 17 escores foram transcritos para `dados/referencia/ods_sjb_idsc_2026.csv`. O script `03_ods.R` recalcula a faixa com os mesmos limites do índice:

| Faixa | Intervalo |
| --- | --- |
| Muito baixo | 0 a 39,99 |
| Baixo | 40 a 49,99 |
| Médio | 50 a 59,99 |
| Alto | 60 a 79,99 |
| Muito alto | 80 a 100 |

O índice geral do município é 54,84, classificado como médio.

## 7. Linha de costa

As taxas de variação da linha de costa foram extraídas da Tabela 2 do artigo de Machado et al. (2024), publicado na Revista Brasileira de Geomorfologia. A tabela usa o método DSAS e o indicador de linha de costa para o período de 1954 a 2018.

Foram usados os perfis P3 a P10. A classificação segue o próprio artigo:

| Classe | Taxa |
| --- | --- |
| Acreção | maior que 0,5 m/ano |
| Estabilidade | -0,5 a 0,5 m/ano |
| Erosão | -0,5 a -1,0 m/ano |
| Erosão severa | -1,0 a -3,0 m/ano |
| Erosão extrema | menor que -3,0 m/ano |

A figura `fig04_linha_costa_atafona.png` usa os valores de 1954 a 2018. Os dados ficam em `dados/referencia/linha_costa_atafona_taxas.csv`.

## 8. Data centers de IA

A reportagem usada no projeto trata da infraestrutura material da inteligência artificial e do projeto da empresa Yamna no Porto do Açu. Os dados registrados em `dados/referencia/data_centers_acu.csv` são os divulgados no texto:

- 20 hectares reservados inicialmente;
- direito preferencial para outros 20 hectares;
- 250 MW na primeira fase;
- localização no complexo industrial do Porto do Açu.

Esses valores não substituem estudos de licenciamento, medições de consumo ou análises independentes. Eles servem para dimensionar o debate e orientar perguntas de pesquisa.

## 9. Cache e reprodutibilidade

O cache fica em `dados/brutos/cache`. Cada ano de cada sistema é salvo em um arquivo `.rds`. Se o arquivo existe, o download é ignorado. Isso permite interromper e retomar a coleta sem repetir consultas.

Falhas e anos indisponíveis são registrados em `documentacao/log_erros.txt`. O log não é apagado automaticamente, para preservar o histórico.

## 10. Limites

- A estação meteorológica está fora do município.
- A notificação de arboviroses depende da rede de saúde e do encerramento dos casos.
- A classificação final pode mudar depois da primeira digitação.
- O IDSC-BR é municipal e não capta desigualdades internas.
- O projeto de data center ainda está em planejamento.
- A análise não estabelece causalidade entre clima, arboviroses e empreendimentos. Ela organiza séries e contexto para análises posteriores.

## 11. Dados complementares da conferência

O script `06_dados_conferencia.R` organiza bases adicionais para o debate municipal.

### SIH/SUS

Internações hospitalares de 2023 a 2025, filtradas pelo município de residência 330500. Os grupos de causa usam o diagnóstico principal:

- arboviroses: CID-10 A90 a A92;
- doenças respiratórias: CID-10 J00 a J99;
- doenças de veiculação hídrica: CID-10 A00 a A09 e A27.

A série inclui óbitos, uso de UTI, permanência média e custo total. O recorte de três anos pode ser ampliado no script.

### CNES

Estabelecimentos, equipes e leitos da competência dezembro de 2025. As equipes foram agrupadas pelo nome em ESF, ESB, EAP e NASF.

### SINASC

Nascidos vivos de 2020 a 2024. Foram calculados baixo peso ao nascer, prematuridade e sete ou mais consultas de pré-natal.

### SIM

A base de óbitos já existente no projeto foi usada para calcular óbitos infantis e maternos de 2010 a 2025.

### Censo 2022 e geobr

Os setores censitários foram baixados pelo geobr e as variáveis do Censo 2022 pelo censobr. A malha de setores foi unida à tabela básica para gerar população e densidade por setor.

### Saneamento

As tabelas 6803 e 6805 do SIDRA foram usadas para água e esgoto no Censo 2022. O SNIS ainda depende de coleta no portal da Série Histórica.

### VIGIAR

O VIGIAR fornece indicadores de saúde associados à poluição do ar. A base municipal completa é limitada pela API do painel. Por isso, o repositório guarda os indicadores estaduais do Rio de Janeiro.

### Pendências

SNIS, CEMADEN, ANA, INEA e ANEEL exigem coleta em portais próprios ou solicitação institucional. A lista está em `dados/tratados/conferencia/fontes_pendentes.csv`.
