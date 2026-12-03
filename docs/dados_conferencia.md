# Dados da conferência municipal de saúde

Este documento registra o que já foi baixado, o que está em tratamento e o que ainda depende de coleta em portais externos.

## Baixado e organizado

| Tema | Base | Recorte | Saída |
| --- | --- | --- | --- |
| Internações por arboviroses, respiratórias e veiculação hídrica | SIH/SUS, via microdatasus | 2023 a 2025 | `dados/tratados/conferencia/sih_sjb_anual.csv` e `sih_sjb_mensal.csv` |
| Estabelecimentos, equipes e leitos | CNES, via microdatasus | dezembro de 2025 | `cnes_estabelecimentos_sjb.csv`, `cnes_equipes_sjb.csv` e `cnes_leitos_sjb.csv` |
| Nascimentos, baixo peso, prematuridade e pré-natal | SINASC, via microdatasus | 2020 a 2024 | `sinasc_sjb_anual.csv` |
| Óbitos infantis e maternos | SIM, base já existente no projeto | 2010 a 2025 | `sim_materno_infantil_sjb.csv` |
| População e domicílios por setor censitário | Censo 2022, via censobr | 2022 | `censo2022_setores_basico_sjb.csv` |
| Domicílios e pessoas por setor censitário | Censo 2022, via censobr | 2022 | `censo2022_setores_domicilio_sjb.csv` e `censo2022_setores_pessoas_sjb.csv` |
| Malha, setores, área urbana e saúde | geobr | 2019, 2022 e 2025 | `setores_sjb_2022.gpkg` e arquivos de `dados/brutos/conferencia/geobr` |
| Água e esgoto | IBGE, Censo 2022, SIDRA 6803 e 6805 | 2022 | `saneamento_sjb_2022.csv` |
| Mortalidade atribuível à poluição do ar | VIGIAR | Rio de Janeiro, 2011 a 2025 | `vigiar_indicadores_rj.csv` |

## Figuras geradas

- `figuras/fig06_internacoes_sjb.png`
- `figuras/fig07_saneamento_sjb.png`
- `figuras/fig08_populacao_setores_sjb.png`
- `figuras/fig09_sinasc_sjb.png`
- `figuras/fig10_equipes_sjb.png`
- `figuras/fig11_vigiar_rj.png`

## Pendências e limites

| Tema | Situação | Próximo passo |
| --- | --- | --- |
| SNIS | O portal da Série Histórica não tem endpoint estável no script. O Censo 2022 cobre água e esgoto no nível municipal. | Baixar a série histórica no portal e cruzar com SIDRA |
| CEMADEN | Painel web com URLs sujeitas a mudança | Solicitar série municipal de alertas e eventos extremos |
| ANA | HidroWeb exige código de estação e tratamento próprio | Baixar cota e vazão da estação mais próxima do Paraíba do Sul |
| INEA | Licenciamento e qualidade da água em sistemas distintos | Solicitar dados ao INEA e ao município |
| ANEEL | Dados abertos de geração e distribuição | Consultar licenciamento e demanda do projeto no Açu |
| VIGIAR municipal | A API do painel limita a resposta e não retornou São João da Barra | Solicitar a base municipal ou usar estimativas estaduais com cautela |

## Como usar na conferência

1. Apresentar o panorama de clima, arboviroses e ODS.
2. Mostrar as internações por grupo de causa e a pressão sobre leitos e custos.
3. Discutir saneamento, água e esgoto com os setores censitários.
4. Comparar nascimentos, pré-natal, baixo peso e prematuridade.
5. Relacionar equipes de saúde e territórios descobertos.
6. Discutir os grandes empreendimentos e os impactos cumulativos no Açu.
7. Terminar com propostas que possam ser monitoradas por indicadores.

## Cuidados

- Bases municipais podem ter defasagem e subnotificação.
- Dados por setor censitário exigem cuidado com sigilo estatístico.
- Internações e óbitos não medem todos os casos.
- Indicadores de saneamento nem sempre refletem a área rural e as comunidades tradicionais.
- A conferência deve ouvir os territórios antes de transformar ausência de dado em ausência de problema.
