# Dicionário de Dados — Banco de Dados da Copa do Mundo FIFA

> Documento elaborado a partir do script `Creates table MK01.sql` e do script `02_dml_povoamento.sql` fornecidos pelos autores. As descrições funcionais foram redigidas com base nos nomes dos campos e nas restrições presentes no DDL. Campos cuja finalidade não está clara estão sinalizados para validação.

## 1. Visão geral

O projeto modela um banco de dados relacional para organizar informações históricas sobre Copas do Mundo FIFA, países, seleções, jogadores, clubes, árbitros, estádios e partidas. A estrutura permite relacionar os dados e realizar consultas estatísticas, como identificar jogadores com mais gols, analisar o desempenho de seleções e consultar a participaçãoq de jogadores em partidas.

- **SGBD:** PostgreSQL
- **Linguagem:** SQL
- **Ferramenta de administração/consulta:** DBeaver
- **Modelagem:** modelos conceitual e lógico; implementação física por meio de script SQL
- **Normalização informada pelos autores:** Terceira Forma Normal (3FN)
- **Quantidade de tabelas:** 17
- **Registros representados no script de povoamento:** 7.290

## 2. Convenções

- `PK`: chave primária.
- `FK`: chave estrangeira.
- `NOT NULL`: preenchimento obrigatório.
- `UNIQUE`: não permite valores duplicados na coluna ou combinação indicada.
- `CHECK`: valida uma condição definida no banco.
- `DEFAULT`: valor utilizado quando nenhum valor é informado no INSERT.
- Tipos `BIGSERIAL` são identificadores inteiros com geração automática de valores no PostgreSQL.

## 3. Dicionário de tabelas e colunas

### tb_pais

**Finalidade:** Pais — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_pais` | `BIGSERIAL` | PK | Identificador único do país. |
| `nme_pais` | `VARCHAR(100)` | NOT NULL, UNIQUE | Nome do país. |
| `nme_sigla` | `VARCHAR(10)` | NOT NULL, UNIQUE | Sigla utilizada para identificar o país. |
| `vlr_idh` | `DECIMAL(4,3)` | CHECK | Índice de Desenvolvimento Humano (IDH) associado ao país. |

### tb_funcao

**Finalidade:** Funcao — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_funcao` | `BIGSERIAL` | PK | Identificador único da função de arbitragem. |
| `nme_descricao_funcao` | `VARCHAR(100)` | NOT NULL, UNIQUE | Descrição da função exercida pelo árbitro na partida. |
| `vlr_salario` | `DECIMAL(10,2)` | NOT NULL, CHECK | Valor de salário associado à função, conforme o modelo do projeto. |
| `nme_especialidade_exigida` | `VARCHAR(150)` | NOT NULL | Especialidade exigida para a função. |

### tb_posicao

**Finalidade:** Posicao — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_posicao` | `BIGSERIAL` | PK | Identificador único da posição do jogador. |
| `nme_descricao` | `VARCHAR(100)` | NOT NULL, UNIQUE | Nome ou descrição da posição. |
| `nme_sigla_posicao` | `VARCHAR(10)` | NOT NULL, UNIQUE | Sigla da posição. |
| `num_numeracao_classica_padrao` | `INTEGER` | NOT NULL, CHECK | Numeração clássica associada à posição. |

### tb_fase

**Finalidade:** Fase — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_fase` | `BIGSERIAL` | PK | Identificador único da fase da competição. |
| `nme_descricao_fase` | `VARCHAR(100)` | NOT NULL, UNIQUE | Nome ou descrição da fase da competição. |

### tb_cidade

**Finalidade:** Cidade — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_cidade` | `BIGSERIAL` | PK | Identificador único da cidade. |
| `nme_cidade` | `VARCHAR(100)` | NOT NULL | Nome da cidade. |
| `qtd_ct` | `INTEGER` | NOT NULL, CHECK | Quantidade de Centro de Treinamento daquela cidade. |
| `idt_pais_cidade` | `BIGINT` | NOT NULL, FK → tb_pais.idt_pais | País ao qual a cidade está vinculada. |

### tb_estadio

**Finalidade:** Estadio — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_estadio` | `BIGSERIAL` | PK | Identificador único do estádio. |
| `nme_estadio` | `VARCHAR(120)` | NOT NULL, UNIQUE | Nome do estádio. |
| `num_ano_construcao` | `INTEGER` | NOT NULL, CHECK | Ano de construção do estádio. |
| `num_capacidade` | `INTEGER` | NOT NULL, CHECK | Capacidade de público do estádio. |
| `idt_cidade` | `BIGINT` | NOT NULL, FK → tb_cidade.idt_cidade | Cidade onde o estádio está localizado. |

### tb_selecao

**Finalidade:** Selecao — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_selecao` | `BIGSERIAL` | PK | Identificador único da seleção. |
| `idt_pais` | `BIGINT` | NOT NULL, FK → tb_pais.idt_pais | País que a seleção representa. |
| `nme_tecnico` | `VARCHAR(120)` | NOT NULL | Nome do técnico da seleção. |
| `nme_federacao` | `VARCHAR(150)` | NOT NULL | Nome da federação associada à seleção. |
| `num_cortes` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK | Quantidade de cortes/dispensas registrada para a seleção; confirmar a regra de negócio. |

### tb_arbitro

**Finalidade:** Arbitro — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_juiz` | `BIGSERIAL` | PK | Identificador único do árbitro. |
| `nme_arbitro` | `VARCHAR(120)` | NOT NULL, UNIQUE | Nome do árbitro. |
| `idt_naturalidade` | `BIGINT` | NOT NULL, FK → tb_pais.idt_pais | País de naturalidade do árbitro. |
| `dta_nascimento` | `DATE` | NOT NULL | Data de nascimento do árbitro. |

### tb_clube

**Finalidade:** Clube — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_clube` | `BIGSERIAL` | PK | Identificador único do clube. |
| `nme_clube` | `VARCHAR(120)` | NOT NULL, UNIQUE | Nome do clube. |
| `idt_pais_clube` | `BIGINT` | NOT NULL, FK → tb_pais.idt_pais | País ao qual o clube está associado. |
| `nme_sigla` | `VARCHAR(10)` | NOT NULL | Sigla do clube. |

### tb_jogador

**Finalidade:** Jogador — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_jogador` | `BIGSERIAL` | PK | Identificador único do jogador. |
| `nme_jogador` | `VARCHAR(120)` | NOT NULL | Nome do jogador. |
| `dta_nascimento` | `DATE` | NOT NULL | Data de nascimento do jogador. |
| `idt_pais` | `BIGINT` | NOT NULL, FK → tb_pais.idt_pais | País associado ao jogador. |
| `idt_posicao` | `BIGINT` | NOT NULL, FK → tb_posicao.idt_posicao | Posição em que o jogador atua. |

### tb_copa

**Finalidade:** Copa — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_copa` | `BIGSERIAL` | PK | Identificador único da edição da Copa do Mundo. |
| `num_ano` | `INTEGER` | NOT NULL, UNIQUE, CHECK | Ano da edição da Copa do Mundo. |
| `idt_melhor_jogador_copa` | `BIGINT` | FK → tb_jogador.idt_jogador | Jogador associado ao prêmio de melhor jogador da Copa. |
| `idt_chuteira_de_ouro` | `BIGINT` | FK → tb_jogador.idt_jogador | Jogador associado ao prêmio Chuteira de Ouro. |
| `idt_luva_de_ouro` | `BIGINT` | FK → tb_jogador.idt_jogador | Jogador associado ao prêmio Luva de Ouro. |
| `idt_melhor_jogador_jovem` | `BIGINT` | FK → tb_jogador.idt_jogador | Jogador associado ao prêmio de melhor jogador jovem. |
| `idt_podio_primeiro_lugar` | `BIGINT` | FK → tb_selecao.idt_selecao | Seleção associada ao primeiro lugar. |
| `idt_podio_segundo_lugar` | `BIGINT` | FK → tb_selecao.idt_selecao | Seleção associada ao segundo lugar. |
| `idt_podio_terceiro_lugar` | `BIGINT` | FK → tb_selecao.idt_selecao | Seleção associada ao terceiro lugar. |
| `num_max_convocados` | `INTEGER` | NOT NULL, CHECK | Quantidade máxima de jogadores convocados permitida na edição. |

### tb_copa_sede

**Finalidade:** Copa sede — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_copa` | `BIGINT` | NOT NULL, FK → tb_copa.idt_copa | Edição da Copa do Mundo relacionada ao país-sede. |
| `idt_pais` | `BIGINT` | NOT NULL, FK → tb_pais.idt_pais | País que sediou a edição. |
| `vlr_investimento_bilhoes` | `BIGINT` | NOT NULL, CHECK | Valor de investimento registrado, em bilhões, conforme unidade adotada pelo projeto. |
| `vlr_faturamento_economico` | `BIGINT` | NOT NULL, CHECK | Valor de faturamento econômico registrado, conforme unidade adotada pelo projeto. |

**Restrição da tabela:** `PRIMARY KEY (idt_copa, idt_pais)`

### tb_participacao_selecao_copa

**Finalidade:** Participacao selecao copa — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_selecao` | `BIGINT` | NOT NULL, FK → tb_selecao.idt_selecao | Seleção participante. |
| `idt_copa` | `BIGINT` | NOT NULL, FK → tb_copa.idt_copa | Edição da Copa do Mundo da participação. |
| `nme_grupo` | `CHAR(1)` | NOT NULL, CHECK | Grupo em que a seleção foi alocada. |
| `idt_fase_alcancada` | `BIGINT` | NOT NULL, FK → tb_fase.idt_fase | Fase alcançada pela seleção na edição. |
| `num_pos_grupo` | `INTEGER` | NOT NULL, CHECK | Posição final da seleção em seu grupo. |

**Restrição da tabela:** `PRIMARY KEY (idt_selecao, idt_copa)`

### tb_convocacao

**Finalidade:** Convocacao — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_copa` | `BIGINT` | NOT NULL, FK → tb_copa.idt_copa | Edição da Copa do Mundo da convocação. |
| `idt_selecao` | `BIGINT` | NOT NULL, FK → tb_selecao.idt_selecao | Seleção responsável pela convocação. |
| `idt_jogador` | `BIGINT` | NOT NULL, FK → tb_jogador.idt_jogador | Jogador convocado. |
| `idt_clube` | `BIGINT` | NOT NULL, FK → tb_clube.idt_clube | Clube associado ao jogador no registro da convocação. |

**Restrição da tabela:** `PRIMARY KEY (idt_copa, idt_selecao, idt_jogador)`

### tb_partida

**Finalidade:** Partida — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_partida` | `BIGSERIAL` | PK | Identificador único da partida. |
| `dta_partida` | `TIMESTAMP` | NOT NULL | Data e horário da partida. |
| `idt_fase` | `BIGINT` | NOT NULL, FK → tb_fase.idt_fase | Fase da competição em que a partida ocorreu. |
| `vlr_bilheteria` | `DECIMAL(14,2)` | NOT NULL, CHECK | Valor de bilheteria registrado para a partida. |
| `num_acrescimos_1_tempo` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK | Quantidade de minutos de acréscimo no primeiro tempo. |
| `num_acrescimos_2_tempo` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK | Quantidade de minutos de acréscimo no segundo tempo. |
| `idt_copa` | `BIGINT` | NOT NULL, FK → tb_copa.idt_copa | Edição da Copa do Mundo à qual a partida pertence. |
| `idt_estadio` | `BIGINT` | NOT NULL, FK → tb_estadio.idt_estadio | Estádio em que a partida foi realizada. |
| `idt_selecao_mandante` | `BIGINT` | NOT NULL, FK → tb_selecao.idt_selecao | Seleção designada como mandante. |
| `idt_selecao_visitante` | `BIGINT` | NOT NULL, FK → tb_selecao.idt_selecao | Seleção designada como visitante. |

### tb_desempenho_jogador_partida

**Finalidade:** Desempenho jogador partida — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_jogador` | `BIGINT` | NOT NULL, FK → tb_jogador.idt_jogador | Jogador cujo desempenho está sendo registrado. |
| `idt_partida` | `BIGINT` | NOT NULL, FK → tb_partida.idt_partida | Partida à qual o desempenho se refere. |
| `num_gols_pro` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK | Quantidade de gols marcados pelo jogador. |
| `num_faltas_cometidas` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK | Quantidade de faltas cometidas pelo jogador. |
| `num_impedimentos` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK | Quantidade de impedimentos registrados para o jogador. |
| `num_faltas_sofridas` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK | Quantidade de faltas sofridas pelo jogador. |
| `num_cartoes_amarelos` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK | Quantidade de cartões amarelos recebidos. |
| `num_cartoes_vermelhos` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK | Quantidade de cartões vermelhos recebidos. |
| `num_min_jogados` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK | Quantidade de minutos jogados. |
| `flg_titular` | `BOOLEAN` | NOT NULL, DEFAULT FALSE | Indica se o jogador iniciou a partida como titular. |
| `num_gols_contra` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK | Quantidade de gols contra atribuídos ao jogador. |
| `num_assistencias` | `INTEGER` | NOT NULL, DEFAULT 0, CHECK | Quantidade de assistências realizadas pelo jogador. |

**Restrição da tabela:** `PRIMARY KEY (idt_jogador, idt_partida)`

### tb_atuacao_arbitro_partida

**Finalidade:** Atuacao arbitro partida — tabela utilizada para armazenar os dados correspondentes a essa entidade ou relacionamento.

| Coluna | Tipo de dado | Restrições | Descrição |
|---|---|---|---|
| `idt_partida` | `BIGINT` | NOT NULL, FK → tb_partida.idt_partida | Partida em que ocorreu a atuação do árbitro. |
| `idt_juiz` | `BIGINT` | NOT NULL, FK → tb_arbitro.idt_juiz | Árbitro que atuou na partida. |
| `idt_funcao` | `BIGINT` | NOT NULL, FK → tb_funcao.idt_funcao | Função desempenhada pelo árbitro naquela partida. |
| `vlr_nota_atuacao` | `DECIMAL(3,1)` | NOT NULL, CHECK | Nota atribuída à atuação do árbitro. |

**Restrição da tabela:** `PRIMARY KEY (idt_partida, idt_juiz, idt_funcao)`

## 4. Relacionamentos identificados no DDL

Abaixo estão as referências explícitas encontradas no script de criação. As tabelas associativas também possuem chaves primárias compostas.

- **`tb_cidade`:** `idt_pais_cidade` → `tb_pais.idt_pais`.
- **`tb_estadio`:** `idt_cidade` → `tb_cidade.idt_cidade`.
- **`tb_selecao`:** `idt_pais` → `tb_pais.idt_pais`.
- **`tb_arbitro`:** `idt_naturalidade` → `tb_pais.idt_pais`.
- **`tb_clube`:** `idt_pais_clube` → `tb_pais.idt_pais`.
- **`tb_jogador`:** `idt_pais` → `tb_pais.idt_pais`; `idt_posicao` → `tb_posicao.idt_posicao`.
- **`tb_copa`:** `idt_melhor_jogador_copa` → `tb_jogador.idt_jogador`; `idt_chuteira_de_ouro` → `tb_jogador.idt_jogador`; `idt_luva_de_ouro` → `tb_jogador.idt_jogador`; `idt_melhor_jogador_jovem` → `tb_jogador.idt_jogador`; `idt_podio_primeiro_lugar` → `tb_selecao.idt_selecao`; `idt_podio_segundo_lugar` → `tb_selecao.idt_selecao`; `idt_podio_terceiro_lugar` → `tb_selecao.idt_selecao`.
- **`tb_copa_sede`:** `idt_copa` → `tb_copa.idt_copa`; `idt_pais` → `tb_pais.idt_pais`.
- **`tb_participacao_selecao_copa`:** `idt_selecao` → `tb_selecao.idt_selecao`; `idt_copa` → `tb_copa.idt_copa`; `idt_fase_alcancada` → `tb_fase.idt_fase`.
- **`tb_convocacao`:** `idt_copa` → `tb_copa.idt_copa`; `idt_selecao` → `tb_selecao.idt_selecao`; `idt_jogador` → `tb_jogador.idt_jogador`; `idt_clube` → `tb_clube.idt_clube`.
- **`tb_partida`:** `idt_fase` → `tb_fase.idt_fase`; `idt_copa` → `tb_copa.idt_copa`; `idt_estadio` → `tb_estadio.idt_estadio`; `idt_selecao_mandante` → `tb_selecao.idt_selecao`; `idt_selecao_visitante` → `tb_selecao.idt_selecao`.
- **`tb_desempenho_jogador_partida`:** `idt_jogador` → `tb_jogador.idt_jogador`; `idt_partida` → `tb_partida.idt_partida`.
- **`tb_atuacao_arbitro_partida`:** `idt_partida` → `tb_partida.idt_partida`; `idt_juiz` → `tb_arbitro.idt_juiz`; `idt_funcao` → `tb_funcao.idt_funcao`.

### Chaves primárias compostas

- `tb_copa_sede`: (`idt_copa`, `idt_pais`).
- `tb_participacao_selecao_copa`: (`idt_selecao`, `idt_copa`).
- `tb_convocacao`: (`idt_copa`, `idt_selecao`, `idt_jogador`).
- `tb_desempenho_jogador_partida`: (`idt_jogador`, `idt_partida`).
- `tb_atuacao_arbitro_partida`: (`idt_partida`, `idt_juiz`, `idt_funcao`).

## 5. Regras de integridade e validações

O DDL define restrições para proteger a consistência dos dados. Entre elas:

- Identificadores primários nas tabelas principais e chaves compostas nas tabelas associativas.
- Chaves estrangeiras para relacionar países, seleções, jogadores, clubes, Copas, partidas, estádios, fases, árbitros e funções.
- Restrições `NOT NULL` para campos obrigatórios.
- Restrições `UNIQUE` para valores que não devem se repetir, como nomes ou siglas em determinadas tabelas.
- Restrições `CHECK` para validar intervalos e valores permitidos, como IDH, ano da Copa, capacidade de estádio, grupo e estatísticas não negativas.
- Valores padrão (`DEFAULT`) em campos como contagens, acréscimos e indicadores booleanos.
- Regra para impedir que a mesma seleção seja registrada simultaneamente como mandante e visitante de uma partida.

## 6. Normalização

Segundo os autores, o modelo foi normalizado até a **Terceira Forma Normal (3FN)**. A estrutura separa entidades como país, cidade, estádio, seleção, jogador, clube, posição, fase e Copa em tabelas próprias e utiliza tabelas associativas para representar relações muitos-para-muitos e dados dependentes de uma partida ou edição da competição.

> A descrição acima registra o nível de normalização informado pela equipe. Uma validação formal da 3FN exige analisar as dependências funcionais e as regras de negócio do modelo completo.

## 7. Volume de dados no script de povoamento

| Tabela | Registros no script |
|---|---:|
| `tb_pais` | 95 |
| `tb_funcao` | 3 |
| `tb_posicao` | 15 |
| `tb_fase` | 7 |
| `tb_cidade` | 16 |
| `tb_estadio` | 16 |
| `tb_selecao` | 48 |
| `tb_arbitro` | 170 |
| `tb_clube` | 451 |
| `tb_jogador` | 1.248 |
| `tb_copa` | 10 |
| `tb_copa_sede` | 3 |
| `tb_participacao_selecao_copa` | 48 |
| `tb_convocacao` | 1.248 |
| `tb_partida` | 104 |
| `tb_desempenho_jogador_partida` | 3.184 |
| `tb_atuacao_arbitro_partida` | 624 |
| **Total** | **7.290** |

> As quantidades acima foram contabilizadas a partir dos valores presentes nos comandos `INSERT` do arquivo `02_dml_povoamento.sql`. Elas representam o conteúdo do script enviado, não uma contagem executada diretamente em uma instância ativa do PostgreSQL.

## 8. Pontos que os autores devem confirmar

- **`tb_cidade.qtd_ct`:** o nome não permite determinar com segurança o significado do campo. Confirmar a regra de negócio e atualizar a descrição.
- **`tb_selecao.num_cortes`:** confirmar se representa cortes/dispensas de jogadores ou outro indicador.
- **Unidades monetárias:** confirmar a unidade e a moeda dos campos `tb_copa_sede.vlr_investimento_bilhoes`, `tb_copa_sede.vlr_faturamento_economico` e `tb_funcao.vlr_salario`.
- **Índices:** os índices adicionais criados com `CREATE INDEX` devem ser documentados separadamente, informando tabela, coluna(s) e objetivo. Eles não foram inferidos do script de criação de tabelas analisado.

## 9. Arquivos relacionados

- `Creates table MK01.sql` — definição das tabelas e restrições.
- `02_dml_povoamento.sql` — inserção dos dados de exemplo/históricos.

---

*Documento de apoio do projeto acadêmico de Banco de Dados 2 — Copa do Mundo FIFA.*
