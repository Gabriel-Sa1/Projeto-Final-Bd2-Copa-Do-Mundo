--SELECT 01:
--Mostra um top selecoes que fizeram mais gols nas copas, é agrupado por ano da copa, a seleacao e o pais
--Então mesmo que a França 2022 e 2026 fizeram mais d e10 gols, vai aparecer duas diferentes por o idt_selecao é diferente
SELECT 
    co.num_ano AS ano_copa,
    p.nme_pais AS selecao,
    COUNT(DISTINCT d.idt_partida) AS total_partidas,
    SUM(d.num_gols_pro) AS total_gols,
    SUM(d.num_assistencias) AS total_assistencias,
    MIN(pt.dta_partida) AS primeiro_jogo,
    MAX(pt.dta_partida) AS ultimo_jogo
FROM tb_desempenho_jogador_partida d
INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida --idt_Copa e Data da partida, o idt_copa e para juntar com o idt_copa de copa depois
INNER JOIN tb_convocacao cv   --Jogador de tb_desempenho = e a mesma copa da partida
    ON cv.idt_jogador = d.idt_jogador 
   AND cv.idt_copa = pt.idt_copa
INNER JOIN tb_selecao s ON cv.idt_selecao = s.idt_selecao --puxa a selecao da tb_convoca para puxar o nme_pais depois
INNER JOIN tb_pais p ON s.idt_pais = p.idt_pais --puxa o nme_pais
INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa --puxar o ano da copa juntando o idt_copa da partida 
GROUP BY co.num_ano, s.idt_selecao, p.nme_pais --Agrupado pelos tres para n ter problema com mais de uma copa
HAVING SUM(d.num_gols_pro) > 0--puxando quem tem mais de 10 gols só
ORDER BY total_gols DESC, total_assistencias DESC, co.num_ano--Ordena pelo ano da copa, e quem tem mais gols e assitencias para quem tem menos
LIMIT 10;




--SELECT 02:
--Puxa o ano, o pais, a cidade do estadio e a arrecadação dele nessa edição, as partidas também e mostrada
--Fazendo um panorama de arrecadações com a media e a total de bilheteria(apenas para estadios com 3 ou mais partidas e mais de 450000 arrecadados)
SELECT 
    co.num_ano AS ano_copa,
    pa.nme_pais AS pais,
    c.nme_cidade AS cidade,
    e.nme_estadio AS estadio,
    COUNT(pt.idt_partida) AS qtd_partidas,
    SUM(pt.vlr_bilheteria) AS bilheteria_total,
    ROUND(AVG(pt.vlr_bilheteria), 2) AS media_bilheteria
FROM tb_partida pt
INNER JOIN tb_estadio e ON pt.idt_estadio = e.idt_estadio --pega o estadio por meio da partida para puxar a o nome dele e os dados da cidade depois
INNER JOIN tb_cidade c ON e.idt_cidade = c.idt_cidade --junta o estadio puxado ao nome da cidade
INNER JOIN tb_pais pa ON c.idt_pais_cidade = pa.idt_pais -- junta a cidade puxada ao pais da cidade para puxar o nome do pais
INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa --Junta o idt_copa(FK) de partida a copa para puxar seu ano
GROUP BY co.num_ano, pa.nme_pais, c.nme_cidade, e.nme_estadio -- Agrupa o ano, o pais, a cidade e o estadio. 
--Para que o mesmo etadio não tenha as mesmas informacoes em duas copas diferentes
HAVING COUNT(pt.idt_partida) >= 3 --puxa estadios com 3 ou mais partidas
   AND SUM(pt.vlr_bilheteria) > 450000.00 --puxa estadios com apenas mais de 450000 arrecadados
ORDER BY co.num_ano, bilheteria_total DESC; --Ordena pelo ano do estadio e pelos com mais bilheteria com os que tem menos bilheteria





--SELECT 03:
-- Ela mostra, para cada jogador(em cada Copa), a seleção, a posição, quantos jogos fez (e quantos como titular), gols,
-- assistências, média de minutos e a média de bilheteria dos jogos em que atuou. Só entram
-- jogadores com pelo menos 3 jogos e mais de 2 participações em gols (gols + assistências).
-- Agrupa por Copa + jogador, porque o mesmo jogador (tb_jogador) aparece em várias Copas.
-- Sem o ano no GROUP BY, os gols de todas as Copas seriam somados em uma linha só.
SELECT 
    co.num_ano AS ano_copa,
    j.nme_jogador AS jogador,
    p.nme_pais AS Nacionalidade,
    pos.nme_descricao AS posicao,
    COUNT(d.idt_partida) AS qtd_partidas,
    SUM(CASE WHEN d.flg_titular THEN 1 ELSE 0 END) AS jogos_como_titular,
    SUM(d.num_gols_pro) AS total_gols,
    SUM(d.num_assistencias) AS total_assistencias,
    ROUND(AVG(d.num_min_jogados), 1) AS media_minutos_jogados,
    ROUND(AVG(pt.vlr_bilheteria), 2) AS media_bilheteria_dos_jogos
FROM tb_desempenho_jogador_partida d
INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador --liga o desempenho ao jogador, para pegar o nome, o país e a posição
INNER JOIN tb_pais p ON j.idt_pais = p.idt_pais -- junta a tabela_pais com o idt_pais da tabela jogador para pxuar o pais do jogador
INNER JOIN tb_posicao pos ON j.idt_posicao = pos.idt_posicao --Puxa a posicao diretamente do idt_posicao na tb_jogador
INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida --Puxa os dados da tb_partida pelo idt_partida da tabela desempenho(bilheteria)
INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa --junta a partida conectada a copa, para puxar o ano da copa
GROUP BY co.num_ano, j.idt_jogador, j.nme_jogador, p.nme_pais, pos.nme_descricao --É agrupado pelo ano e o jogador.
HAVING COUNT(d.idt_partida) >= 3 --puxa so os com 3 ou mais partidas
   AND SUM(d.num_gols_pro + d.num_assistencias) > 2 --puxa com so os com mais de 2 assitencias ou gols juntos,a soma dos dois
ORDER BY co.num_ano, total_gols DESC, total_assistencias DESC, media_minutos_jogados DESC; -- ordena por ano da copa e por quem tem mais gols, assitencias e media de minutos para quem tem menos





--SELECT 04:
--Ela mostra as 10 seleções (por Copa) que mais cometeram faltas, com técnico, jogos, média de
--faltas por jogo e cartões.
SELECT 
    co.num_ano AS ano_copa, --puxa o ano da copa como primeira coluna
    p.nme_pais AS selecao, --Na segunda o nome do pais como Selecao
    s.nme_tecnico AS tecnico, --Puxa o nome do tecnico na Terceira
    COUNT(DISTINCT d.idt_partida) AS jogos_disputados, --Conta o num de partidas com DISTINCT por ter varios jogadores da mesma selecao com diversos registro em tb desempenho
    SUM(d.num_faltas_cometidas) AS total_faltas_cometidas, --Faz a soma de faltas cometidas pelos jogadores de cada selecao na quinta coluna
    ROUND(SUM(d.num_faltas_cometidas)::DECIMAL / COUNT(DISTINCT d.idt_partida), 2) AS media_faltas_por_jogo, 
    --Média de faltas por jogo: soma todas as faltas cometidas pela seleção na Copa e divide pelo número de jogos diferentes dela.
	--O ::DECIMAL converte a soma para número com casas decimais; sem isso, o PostgreSQL faria divisão inteira e cortaria a parte fracionada (ex: 25 faltas / 3 jogos daria 8 em vez de 8,33).
	--O COUNT(DISTINCT ...) é necessário porque cada jogo tem uma linha por jogador, então sem o DISTINCT o mesmo jogo seria contado várias vezes.
	--O ROUND(..., 2) arredonda o resultado para 2 casas decimais.
    SUM(d.num_cartoes_amarelos) AS total_amarelos, --pega a soma de cartoes amarelos 
    SUM(d.num_cartoes_vermelhos) AS total_vermelhos --pega a soma de cartoes vermelhos
FROM tb_desempenho_jogador_partida d --Ponto de partida a tb_desempenho(dnv)
INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida -- Junta a tabela desempenho com partida.
INNER JOIN tb_convocacao cv --mesmo jogador do desempenho E mesma Copa da partida, para descobrir a seleção que ele defendeu
    ON cv.idt_jogador = d.idt_jogador 
   AND cv.idt_copa = pt.idt_copa
INNER JOIN tb_selecao s ON cv.idt_selecao = s.idt_selecao --junta a selecao dos jogadores na tb-convocacao com a tabela selecao
INNER JOIN tb_pais p ON s.idt_pais = p.idt_pais --com a tabela selecao relacionada ele vai juntar ela coma  tabela pais para puxar o nome do pais
INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa --junta a tabela de partida com a de copa para puxar o ano
GROUP BY co.num_ano, s.idt_selecao, p.nme_pais, s.nme_tecnico --Agrupado pelo idt_selecao, para não juntar ex: Brasil 2022 com Brasil 2026
HAVING SUM(d.num_faltas_cometidas) > 0 --Para puxar so as selecoes que fizeram faltas
ORDER BY total_faltas_cometidas DESC, total_vermelhos DESC, total_amarelos DESC --Ordena por aquelas que mais fizeram faltas e cartoes
limit 10; --Limite de 10 porque e pra ser um TOP10, vai ter muitas selecoes com mais de 60 faltas com varias copas registradas





--SELECT 05(CTE01):
--Ela mostra, para cada fase de cada Copa, os 5 jogadores que mais cometeram faltas, com seleção, jogos na fase, média de faltas e cartões.
--Etapa01: Ela vai criar uma tabela temporária com o total de faltas de cada jogador em cada fase e ja numera o ranking
--Etapa02: O Select final le essa tabela temporaria e fica só com os 5 primeiros de cada fase
WITH cte_faltas_por_fase AS (
    SELECT 
        co.num_ano, --puxa o ano da copa
        f.idt_fase, --código da fase, usado para ordenar as fases (não aparece no resultado final)
        f.nme_descricao_fase AS fase, --puxa o nome da fase
        j.nme_jogador AS jogador, --O jogador
        p.nme_pais AS selecao, -- O pais do jogador como selecao
        COUNT(d.idt_partida) AS partidas_na_fase, --partidas que ele fez em cada fase
        SUM(d.num_faltas_cometidas) AS total_faltas_cometidas, --o total de faltas cometidas
        SUM(d.num_cartoes_amarelos) AS total_amarelos, --o total de cartoes amarelos
        SUM(d.num_cartoes_vermelhos) AS total_vermelhos, --o total de cartoes vermelhos
        ROUND(AVG(d.num_faltas_cometidas), 2) AS media_faltas_jogo, --media de faltas por jogos com so duas casas decimais
        ROW_NUMBER() OVER (
            PARTITION BY co.num_ano, f.idt_fase --Aqui é o Rank, divide em blocos (cada fase de cada Copa) e reinicia o ranking no 1 em cada bloco, para não misturar fases e Copas diferentes
            ORDER BY 
                SUM(d.num_faltas_cometidas) DESC, --define quem fica em 1º: mais faltas, depois mais vermelhos, depois mais amarelos
                SUM(d.num_cartoes_vermelhos) DESC, 
                SUM(d.num_cartoes_amarelos) DESC
        ) AS posicao_ranking --isso tudo vai virar um ranking
    FROM tb_desempenho_jogador_partida d --puxa a tabela principal
    INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador --junta a tabela de desempenho com jogador(nme_jogador)
    INNER JOIN tb_pais p ON j.idt_pais = p.idt_pais --Junta a tabela de jogador com pais(nme_pais)
    INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida --junta a tabela de desempenho com partida(que guarda a fase e a Copa)
    INNER JOIN tb_fase f ON pt.idt_fase = f.idt_fase --junta a tabela de partida com a tabela de fase(idt_fase e nme_descricao_fase)
    INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa --junta a tabela de partida com copa(num.ano)
    GROUP BY --Agrupados por ano da copa + fase + jogador + pais (pegar o jogador a fase e a copa especifica dos dados)
        co.num_ano,
        f.idt_fase, 
        f.nme_descricao_fase, 
        j.idt_jogador, 
        j.nme_jogador, 
        p.nme_pais
    HAVING SUM(d.num_faltas_cometidas) > 0 --puxa so quem tem falta
)
SELECT --Select Final, ele vai ler o Select temporario de cima
    num_ano AS ano_copa, --puxar o ano do select de cima
    fase, --a descriacao(que ja ta como fase pq tem o as la emcima)
    posicao_ranking AS top_fase, --puxa a posição do ranking
  	jogador, -- O jogador
    selecao, -- A selecao
    partidas_na_fase, 
    total_faltas_cometidas,
    media_faltas_jogo,
    total_amarelos,
    total_vermelhos
FROM cte_faltas_por_fase --da Cte acima
WHERE posicao_ranking <= 5 --puxando so os top5 de cada fase
ORDER BY --ordendando pelo ano da copa(2026 apareceiria acima de 2022) e das fases mais iniciais para as finais e do top1 da fase ate o top5 de mais faltas
    num_ano DESC,
    idt_fase ASC, 
    posicao_ranking ASC;





--SELECT 06(CTE02):
--Ela mostra, para cada jogador em cada Copa, a participação em gols (gols + assistências) por 90
--minutos como reserva e como titular. Só aparecem os que rendem mais saindo do banco do que
--como titular.
--Também mostra quantas das participações como reserva foram gols e quantas foram assistências.
--ETAPA01: A CTE separa o que cada jogador fez como titular e como reserva e soma gols e minutos de cada grupo
--ETAPA02: O SELECT final calcula a taxa por 90 minutos e filtra quem mais rende como reserva
WITH cte_rendimento_condicao AS (
    SELECT
        co.num_ano, --ano da copa em questao
        j.idt_jogador, --código do jogador, usado no GROUP BY para não misturar jogadores com o mesmo nome (não aparece no resultado final)
        j.nme_jogador AS jogador, --nome do jogador
        p.nme_pais AS selecao, --selecao dele
        pos.nme_sigla_posicao AS posicao, --posicao dele
        SUM(CASE WHEN d.flg_titular = FALSE THEN d.num_gols_pro ELSE 0 END) AS gols_reserva, --gols marcados só nos jogos em que entrou como reserva
        SUM(CASE WHEN d.flg_titular = FALSE THEN d.num_assistencias ELSE 0 END) AS assistencias_reserva, --assistências só nos jogos em que entrou como reserva
        SUM(CASE WHEN d.flg_titular = FALSE THEN d.num_gols_pro + d.num_assistencias ELSE 0 END) AS part_gols_reserva, --usa um case para pegar a soma de gols e assistencias quando ele e reserva
        SUM(CASE WHEN d.flg_titular = FALSE THEN d.num_min_jogados ELSE 0 END) AS min_reserva, --puxa os minutos quando ele for reserva
        SUM(CASE WHEN d.flg_titular = TRUE THEN d.num_gols_pro + d.num_assistencias ELSE 0 END) AS part_gols_titular, --puxa os gols + assistencias quando titular
        SUM(CASE WHEN d.flg_titular = TRUE THEN d.num_min_jogados ELSE 0 END) AS min_titular --puxa os minutos quando ele for titular
    FROM tb_desempenho_jogador_partida d --comeca com a tabela desempenho
    INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador --junta desempenho com jogador para puxar(nme e o idt) alem de precisar jogador para os outros joins
    INNER JOIN tb_pais p ON j.idt_pais = p.idt_pais --junta a tabela jogador com a tabela pais para puxar o nome da selecao
    INNER JOIN tb_posicao pos ON j.idt_posicao = pos.idt_posicao --junta a tabela jogador com a tabela posicao para pegar a sigla da posicao do jogador
    INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida --junta a tabela desempenho com a tabela partida para chegar em copa
    INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa -- junta partida com a copa para puxar o ano da copa
    GROUP BY co.num_ano, j.idt_jogador, j.nme_jogador, p.nme_pais, pos.nme_sigla_posicao --agrupamento com ano + dados jogador + pais para diferenciar os super-subs de copas diferentes, mesmo tendo jogadores que atuaram em mais de uma copa
)
SELECT --Puxa os dados da cte acima
    num_ano AS ano_copa, --ano da copa
    jogador, --nome do jogador
    selecao, --selecao dele
    posicao, --posicao dele
    part_gols_reserva, --participacao em gols como reserva
    gols_reserva, --gols como reserva
    assistencias_reserva, --assistências como reserva
    min_reserva, --minutagem reserva
    ROUND(COALESCE((part_gols_reserva::DECIMAL / NULLIF(min_reserva, 0)) * 90, 0), 2) AS participacoes_por_90min_reserva, -- faz um tratamento completo com os dados, gira em torno de part_gols_reserva ; por minutos(com nullif para previnir divisao por 0) * 90 para pegar os gols por 90 minutos
    part_gols_titular, --gols e assistencias como titular
    min_titular, --min sendo titular
    ROUND(COALESCE((part_gols_titular::DECIMAL / NULLIF(min_titular, 0)) * 90, 0), 2) AS participacoes_por_90min_titular --mesma coisa doque a participacao_por_90min_reserva mas usando os dados dele titular
FROM cte_rendimento_condicao
WHERE part_gols_reserva >= 2 --puxa os que tem pelo o menos 2 gols + assistencias como reserva como um filtro
  AND min_reserva > 0 --puxa quem tem minutagem como reserva
  AND (part_gols_reserva::DECIMAL / NULLIF(min_reserva, 0)) > COALESCE(part_gols_titular::DECIMAL / NULLIF(min_titular, 0), 0) --puxa quem tem mais gols + assistencias por 90 min sendo reserva doque titular
ORDER BY num_ano, participacoes_por_90min_reserva DESC; --ordenado por ano da copa e quem tem mais desempenho sendo reserva





--SELECT07(CTE03):
--Ela mostra, para cada seleção em cada Copa, os jogadores responsáveis por 30% ou mais dos gols
--do time, quem carregou a seleção.
--ETAPA01: CTE1 calcula o total de gols de cada seleção em cada COPA
--ETAPA02: CTE2 calcula os gols e assistencias de cada jogador em cada COPA, já com a seleção dele
--ETAPA03: SELECT final junta as duas CTEs e calcula o percentual: gols do jogador / gols da seleção
WITH cte_gols_selecao AS (
    SELECT
        co.num_ano, --puxa o ano da copa e a chave que junta as duas cte
        s.idt_selecao, --O idt selecao para o agrupamento e a chave que junta as duas cte
        p.nme_pais AS selecao, --puxa o nome do pais como selecao
        SUM(d.num_gols_pro) AS total_gols_selecao --soma dos gols da selecao
    FROM tb_desempenho_jogador_partida d --começa com a tabela desempenho
    INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida --junta a tabela de desempenho com a tabela partida
    INNER JOIN tb_convocacao cv --mesmo jogador do desempenho E mesma Copa da partida, para descobrir a seleção dele
        ON cv.idt_jogador = d.idt_jogador
       AND cv.idt_copa = pt.idt_copa
    INNER JOIN tb_selecao s ON cv.idt_selecao = s.idt_selecao -- junta a tabela convocacao com a tabela selecao 
    INNER JOIN tb_pais p ON s.idt_pais = p.idt_pais -- junta a tabela de selecao com a tabela pais
    INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa --junta a tabela de partida com copa
    GROUP BY co.num_ano, s.idt_selecao, p.nme_pais --agrupa por copa + idt_selecao + pais para ter diferença entre selecoes com o mesmo pais de copas diferentes
    HAVING SUM(d.num_gols_pro) > 0 --puxando apenas aquelas que fizeram ao menos um gol na copa
),
cte_gols_jogador AS (
    SELECT
        co.num_ano, --puxa o ano da copa e a chave que junta as duas cte
        cv.idt_selecao, --O idt selecao para o agrupamento e a chave que junta as duas cte
        j.idt_jogador, --O idt jogador para o agrupamento
        j.nme_jogador AS jogador, --puxa o nome do jogador
        pos.nme_descricao AS posicao, -- puxa a posição(descrição)
        COUNT(d.idt_partida) AS partidas_jogadas, --Count de idt.partida para saber quantas partidas ele jogou
        SUM(d.num_gols_pro) AS gols_jogador, --total de gols do jogador
        SUM(d.num_assistencias) AS assistencias_jogador --total de assistencias do jogador
    FROM tb_desempenho_jogador_partida d --comeca com a tabela desempenho
    INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador --junta a tabela desempenho com a tabela jogador
    INNER JOIN tb_posicao pos ON j.idt_posicao = pos.idt_posicao --junta a tabela jogador com a posicao
    INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida --junta desempenho com partida
    INNER JOIN tb_convocacao cv --mesmo jogador do desempenho E mesma Copa da partida, para descobrir a seleção dele
        ON cv.idt_jogador = d.idt_jogador
       AND cv.idt_copa = pt.idt_copa
    INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa --junta a partida com a copa
    GROUP BY co.num_ano, cv.idt_selecao, j.idt_jogador, j.nme_jogador, pos.nme_descricao --Agrupa por copa + idt_selecao + idt_jogador + nme_jogador posição, para separar o mesmo jogador em copas diferentes e jogadores com nomes iguais
)
SELECT
    gs.num_ano AS ano_copa, --ano da copa da CTE01
    gs.selecao, --a selecao do jogador da CTE01
    gj.jogador, --o nome do jogador da CTE02
    gj.posicao, --a posicao dele da CTE02
    gj.partidas_jogadas, --total de partidas da CTE02
    gj.gols_jogador, --total de gols que ele fez da CTE02
    gs.total_gols_selecao, --total de gols da selecao da CTE01
    ROUND((gj.gols_jogador::DECIMAL / gs.total_gols_selecao) * 100, 1) AS percentual_gols_time, --divide os gols que ele fez pelos gols da selecao sendo por exemplo
    --(fez 3 gols e a selecao 10, fica 0,3 ai multiplica por 100 para ter a porcentagem, que nesse exemplo seria 30%) da CTE01
    gj.assistencias_jogador --total de assistencias do jogador da CTE02
FROM cte_gols_jogador gj --pega a CTE02
INNER JOIN cte_gols_selecao gs --junta com a CTE01
    ON gj.idt_selecao = gs.idt_selecao --junta as cte pelo idt_selecao
   AND gj.num_ano = gs.num_ano --e os anos iguais tambem
WHERE (gj.gols_jogador::DECIMAL / gs.total_gols_selecao) >= 0.30 --onde o percentual de gols do jogador sobre os da selecao supera ou iguala 30%
ORDER BY gs.num_ano, percentual_gols_time DESC, gj.gols_jogador DESC; --Ordena pelo ano da copa, e por quem fez mais gols e tem o maior percentual





--SELECT08(Win01):
--Ela mostra, para cada função (árbitro principal, assistente, VAR...) de cada Copa, os 3 árbitros com
--a maior nota média, com nacionalidade e número de jogos.
--ETAPA01: A CTE calcula a nota média de cada árbitro em cada função e já numera o ranking.
--ETAPA02: O SELECT final fica só com os 3 primeiros de cada função.
WITH cte_ranking_arbitros AS (
    SELECT
        co.num_ano, --puxar o ano da copa
        fu.idt_funcao, --código da função, usado no PARTITION BY e para ordenar as funções no final (não aparece no resultado)
        fu.nme_descricao_funcao AS funcao, --o nome da funcao
        a.nme_arbitro AS arbitro, --o nome do arbitro
        pa.nme_pais AS nacionalidade, -- o pais dele
        COUNT(atu.idt_partida) AS partidas_apitadas, --total de partidas apitadas
        ROUND(AVG(atu.vlr_nota_atuacao), 2) AS nota_media, --media da nota
        RANK() OVER ( --RANK() numera as linhas (1º, 2º, 3º...); o OVER define COMO esse ranking é calculado
    		PARTITION BY co.num_ano, fu.idt_funcao --separa em blocos: um para cada função de cada Copa; o ranking recomeça do 1 em cada bloco
    		ORDER BY AVG(atu.vlr_nota_atuacao) DESC --dentro de cada bloco, a maior nota média fica em 1º (DESC = do maior para o menor)
		) AS posicao_funcao --nome da coluna nova com a posição; não junta nem esconde nenhuma linha, só acrescenta a coluna	
    FROM tb_atuacao_arbitro_partida atu --puxa a tabela inicial atuacao_arbitro
    INNER JOIN tb_arbitro a ON atu.idt_juiz = a.idt_juiz -- junta a tabela atuacao com a tabela juiz
    INNER JOIN tb_funcao fu ON atu.idt_funcao = fu.idt_funcao --junta a tabela atuacao com a funcao dele
    INNER JOIN tb_pais pa ON a.idt_naturalidade = pa.idt_pais --junta a tabela juiz com pais
    INNER JOIN tb_partida pt ON atu.idt_partida = pt.idt_partida --junta a tabela de atuacao com a partida
    INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa --junta a partida com a copa
    GROUP BY co.num_ano, fu.idt_funcao, fu.nme_descricao_funcao, --um grupo por árbitro em cada função de cada Copa (o idt_juiz evita misturar árbitros com o mesmo nome)
             a.idt_juiz, a.nme_arbitro, pa.nme_pais
    HAVING COUNT(atu.idt_partida) >= 2 --puxa pelo quem tem pelo o menos duas partidas
)
SELECT
    num_ano AS ano_copa, --puxa o ano da copa da cte
    funcao, --puxa o nome da funcao da cte
    posicao_funcao AS top_funcao, --puxa o ranking das funcao cada arbitro tendo o seu em cada copa
    arbitro, --puxa o nome do juiz
    nacionalidade, -- puxa a nascionalidade
    partidas_apitadas, --puxa quantas aprtidas ele apitou
    nota_media --puxa qual e a media da nota dele
FROM cte_ranking_arbitros --puxa a cte
WHERE posicao_funcao <= 3 --pega so o top3 de cada funcao
ORDER BY num_ano, idt_funcao, posicao_funcao, arbitro; --ordena por Copa, função, posição no ranking e nome do árbitro





--SELECT09(win02):
--Faz um ranking de gols das seleções dentro de cada grupo (desempate por assistências e depois por ordem alfabética), 
--mostrando a posição real no grupo e a fase alcançada na Copa.
SELECT
    co.num_ano AS ano_copa,--puxa o ano da copa
    pc.nme_grupo AS grupo,  -- puxa o nome do grupo um (EXP: A)
    p.nme_pais AS selecao,-- o nome do pais como selecao 
    SUM(d.num_gols_pro) AS total_gols, --total de gols da selecao
    SUM(d.num_assistencias) AS total_assistencias, --total de assistencias da selecao
   	ROW_NUMBER() OVER ( --numera as seleções; o OVER define COMO o ranking é calculado
        PARTITION BY co.num_ano, pc.nme_grupo --um bloco para cada grupo de cada Copa; o ranking recomeça do 1 em cada grupo
        ORDER BY SUM(d.num_gols_pro) DESC, --1º critério: mais gols fica em 1º
                 SUM(d.num_assistencias) DESC, --2º critério (desempate): mais assistências
                 p.nme_pais ASC --3º critério (desempate final): ordem alfabética do país
    ) AS ranking_gols_grupo, --coluna do ranking
    pc.num_pos_grupo AS posicao_real_grupo, --puxa a posicao que ele ficou no grupo, nao pelo ranking do select e sim pelos pontos
    f.nme_descricao_fase AS fase_alcancada --puxa ate ele onde foi naquela copa
FROM tb_participacao_selecao_copa pc --puxa primeiramente a tabela participacao copa
INNER JOIN tb_selecao s ON pc.idt_selecao = s.idt_selecao --junta a tabela participacao com a tabela selecao
INNER JOIN tb_pais p ON s.idt_pais = p.idt_pais --junta a tabela selecao com a tabela pais
INNER JOIN tb_copa co ON pc.idt_copa = co.idt_copa --junta a tabela participacao com a tabela copa
INNER JOIN tb_fase f ON pc.idt_fase_alcancada = f.idt_fase --junta a tabela participacao com a tabela fase
INNER JOIN tb_convocacao cv--liga o desempenho à partida; o AND garante que só jogos da mesma Copa entrem na soma
    ON cv.idt_selecao = pc.idt_selecao
   AND cv.idt_copa = pc.idt_copa
INNER JOIN tb_desempenho_jogador_partida d ON cv.idt_jogador = d.idt_jogador --puxa o desempenho dos jogadores pela tabela convocacao
INNER JOIN tb_partida pt --junta desempenho e participacao com partida com a mesma copa 
    ON d.idt_partida = pt.idt_partida
   AND pt.idt_copa = pc.idt_copa
GROUP BY co.num_ano, pc.nme_grupo, s.idt_selecao, p.nme_pais, --um grupo por seleção em cada Copa (inclui posição e fase porque aparecem no SELECT sem ser soma)
         pc.num_pos_grupo, f.idt_fase, f.nme_descricao_fase
ORDER BY co.num_ano, pc.nme_grupo, ranking_gols_grupo; --ordena por Copa, grupo (A, B, C...) e posição no ranking





--SELECT10(win03):
--Ela mostra cada jogo da Copa com mandante, visitante, placar e estádio, e classifica os jogos de
--cada fase do que teve mais gols para o que teve menos.
--A CTE calcula o placar de cada partida.
--O SELECT final traz os nomes, o estádio, a fase e aplica o RANK().

WITH cte_placar AS ( --cte que vai puxar o placar de cada partida
    SELECT
        pt.idt_partida, --idt partida pro group by
        SUM(CASE WHEN cv.idt_selecao = pt.idt_selecao_mandante
                 THEN d.num_gols_pro ELSE d.num_gols_contra END) AS gols_mandante, --gols do mandante = gols a favor dos jogadores do mandante + gols contra feitos pelos jogadores do visitante
        SUM(CASE WHEN cv.idt_selecao = pt.idt_selecao_visitante
                 THEN d.num_gols_pro ELSE d.num_gols_contra END) AS gols_visitante ---gols do visitante = gols a favor dos jogadores do visitante + gols contra feitos pelos jogadores do mandante
    FROM tb_partida pt --comeca com a tabela de partida
    INNER JOIN tb_desempenho_jogador_partida d ON d.idt_partida = pt.idt_partida --junta com desempenho para pegar os gols a favor e os gols contra de cada jogador
    INNER JOIN tb_convocacao cv --mesmo jogador do desempenho E mesma Copa da partida, para descobrir a seleção dele (de que lado do jogo ele está)
        ON cv.idt_jogador = d.idt_jogador
       AND cv.idt_copa = pt.idt_copa
    GROUP BY pt.idt_partida --código da partida; o GROUP BY junta todos os jogadores do mesmo jogo para somar o placar
)
SELECT
    co.num_ano AS ano_copa, --pega o ano da partida
    f.nme_descricao_fase AS fase, -- a fase
    pt.dta_partida AS data_jogo, -- a data do jogo
    e.nme_estadio AS estadio, -- o estadio
    pm.nme_pais AS mandante, --selecao mandante
    pl.gols_mandante, --gols do mandante
    pl.gols_visitante, --gols do visitante
    pv.nme_pais AS visitante, --pais visitante
    pl.gols_mandante + pl.gols_visitante AS total_gols_jogo, --total de gols no jogo
    RANK() OVER (
        PARTITION BY co.num_ano, f.idt_fase --um bloco para cada fase de cada Copa; o ranking recomeça do 1 em cada bloco
        ORDER BY pl.gols_mandante + pl.gols_visitante DESC --dentro de cada bloco, o jogo com mais gols fica em 1º (DESC = do maior para o menor)
    ) AS ranking_gols_na_fase --posição do jogo no ranking de gols da sua fase; jogos com o mesmo total dividem a posição e a seguinte pula (RANK)
FROM cte_placar pl --relaciona com a cte acima
INNER JOIN tb_partida pt ON pl.idt_partida = pt.idt_partida --volta à tb_partida para pegar data, Copa, fase, estádio e as seleções (a CTE só guarda o placar)
INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa --junta essa partida que veio da juncao emcima e junta a copa
INNER JOIN tb_fase f ON pt.idt_fase = f.idt_fase --junta a partida com a fase
INNER JOIN tb_estadio e ON pt.idt_estadio = e.idt_estadio --junta a partida com o estadio
INNER JOIN tb_selecao sm ON pt.idt_selecao_mandante = sm.idt_selecao -- junta partida com os idt de selecao mandante
INNER JOIN tb_pais pm ON sm.idt_pais = pm.idt_pais -- junta os idt de selecao mandante com o paises dessas selecoes
INNER JOIN tb_selecao sv ON pt.idt_selecao_visitante = sv.idt_selecao -- junta partida com os idt de selecao visitante
INNER JOIN tb_pais pv ON sv.idt_pais = pv.idt_pais -- junta os idt de selecao visitante com o paises dessas selecoes
ORDER BY co.num_ano, f.idt_fase, ranking_gols_na_fase, pt.dta_partida; --ordena por Copa, fase, posição no ranking de gols e data









































