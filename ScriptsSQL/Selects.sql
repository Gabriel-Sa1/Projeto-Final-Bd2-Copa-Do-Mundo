--SELECT 01:
--Mostra as selecoes que fizeram mais de 10 gols na copa, é agrupado por ano da copa, a seleacao e o pais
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
HAVING SUM(d.num_gols_pro) > 10 --puxando quem tem mais de 10 gols só
ORDER BY co.num_ano, total_gols DESC, total_assistencias DESC; --Ordena pelo ano da copa, e quem tem mais gols e assitencias para quem tem menos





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





---CTE para pegar top 5 jogadores com mais faltas em cada fase
---

WITH cte_faltas_por_fase AS (
    SELECT 
        f.idt_fase,
        f.nme_descricao_fase AS fase,
        j.nme_jogador AS jogador,
        p.nme_pais AS selecao,
        COUNT(d.idt_partida) AS partidas_na_fase,
        SUM(d.num_faltas_cometidas) AS total_faltas_cometidas,
        SUM(d.num_cartoes_amarelos) AS total_amarelos,
        SUM(d.num_cartoes_vermelhos) AS total_vermelhos,
        ROUND(AVG(d.num_faltas_cometidas), 2) AS media_faltas_jogo,
        ROW_NUMBER() OVER (
            PARTITION BY f.idt_fase 
            ORDER BY 
                SUM(d.num_faltas_cometidas) DESC, 
                SUM(d.num_cartoes_vermelhos) DESC, 
                SUM(d.num_cartoes_amarelos) DESC
        ) AS posicao_ranking
    FROM tb_desempenho_jogador_partida d
    INNER JOIN tb_jogador j 
        ON d.idt_jogador = j.idt_jogador
    INNER JOIN tb_pais p 
        ON j.idt_pais = p.idt_pais
    INNER JOIN tb_partida pt 
        ON d.idt_partida = pt.idt_partida
    INNER JOIN tb_fase f 
        ON pt.idt_fase = f.idt_fase
    GROUP BY 
        f.idt_fase, 
        f.nme_descricao_fase, 
        j.idt_jogador, 
        j.nme_jogador, 
        p.nme_pais
    HAVING SUM(d.num_faltas_cometidas) > 0
)
SELECT 
    fase,
    posicao_ranking AS top_fase,
    jogador,
    selecao,
    partidas_na_fase,
    total_faltas_cometidas,
    media_faltas_jogo,
    total_amarelos,
    total_vermelhos
FROM cte_faltas_por_fase
WHERE posicao_ranking <= 5
ORDER BY 
    idt_fase ASC, 
    posicao_ranking ASC;



--1. Impacto dos "Super-Subs" (Gols e Assistências Vindo do Banco)
--Compara o rendimento ofensivo de cada jogador quando entra como reserva (flg_titular = FALSE) versus quando começa jogando (flg_titular = TRUE), 
--filtrando aqueles que têm uma taxa de participação em gols por minuto melhor vindo do banco.
WITH cte_rendimento_condicao AS (
    SELECT 
        j.idt_jogador,
        j.nme_jogador AS jogador,
        p.nme_pais AS selecao,
        pos.nme_sigla_posicao AS posicao,
        SUM(CASE WHEN d.flg_titular = FALSE THEN d.num_gols_pro + d.num_assistencias ELSE 0 END) AS part_gols_reserva,
        SUM(CASE WHEN d.flg_titular = FALSE THEN d.num_min_jogados ELSE 0 END) AS min_reserva,
        SUM(CASE WHEN d.flg_titular = TRUE THEN d.num_gols_pro + d.num_assistencias ELSE 0 END) AS part_gols_titular,
        SUM(CASE WHEN d.flg_titular = TRUE THEN d.num_min_jogados ELSE 0 END) AS min_titular
    FROM tb_desempenho_jogador_partida d
    INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador
    INNER JOIN tb_pais p ON j.idt_pais = p.idt_pais
    INNER JOIN tb_posicao pos ON j.idt_posicao = pos.idt_posicao
    GROUP BY j.idt_jogador, j.nme_jogador, p.nme_pais, pos.nme_sigla_posicao
)
SELECT 
    jogador,
    selecao,
    posicao,
    part_gols_reserva,
    min_reserva,
    ROUND(COALESCE((part_gols_reserva::DECIMAL / NULLIF(min_reserva, 0)) * 90, 0), 2) AS participacoes_por_90min_reserva,
    part_gols_titular,
    min_titular,
    ROUND(COALESCE((part_gols_titular::DECIMAL / NULLIF(min_titular, 0)) * 90, 0), 2) AS participacoes_por_90min_titular
FROM cte_rendimento_condicao
WHERE part_gols_reserva >= 2 
  AND min_reserva > 0
  AND (part_gols_reserva::DECIMAL / NULLIF(min_reserva, 0)) > COALESCE(part_gols_titular::DECIMAL / NULLIF(min_titular, 0), 0)
ORDER BY participacoes_por_90min_reserva DESC;


--Dependência Ofensiva das Seleções (Protagonismo Individual): calcular qual percentual dos gols totais de cada seleção foi 
--marcado por um único jogador (o "carregador" do time naquela Copa), 
--mostrando apenas atletas responsáveis por 30% ou mais dos gols da própria equipe.
WITH cte_gols_selecao AS (
    SELECT 
        p.idt_pais,
        p.nme_pais AS selecao,
        SUM(d.num_gols_pro) AS total_gols_selecao
    FROM tb_desempenho_jogador_partida d
    INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador
    INNER JOIN tb_pais p ON j.idt_pais = p.idt_pais
    GROUP BY p.idt_pais, p.nme_pais
    HAVING SUM(d.num_gols_pro) > 0
),
cte_gols_jogador AS (
    SELECT 
        j.idt_pais,
        j.nme_jogador AS jogador,
        pos.nme_descricao AS posicao,
        COUNT(d.idt_partida) AS partidas_jogadas,
        SUM(d.num_gols_pro) AS gols_jogador,
        SUM(d.num_assistencias) AS assistencias_jogador
    FROM tb_desempenho_jogador_partida d
    INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador
    INNER JOIN tb_posicao pos ON j.idt_posicao = pos.idt_posicao
    GROUP BY j.idt_pais, j.idt_jogador, j.nme_jogador, pos.nme_descricao
)
SELECT 
    gs.selecao,
    gj.jogador,
    gj.posicao,
    gj.partidas_jogadas,
    gj.gols_jogador,
    gs.total_gols_selecao,
    ROUND((gj.gols_jogador::DECIMAL / gs.total_gols_selecao) * 100, 1) AS percentual_gols_time,
    gj.assistencias_jogador
FROM cte_gols_jogador gj
INNER JOIN cte_gols_selecao gs ON gj.idt_pais = gs.idt_pais
WHERE (gj.gols_jogador::DECIMAL / gs.total_gols_selecao) >= 0.30
ORDER BY percentual_gols_time DESC, gj.gols_jogador DESC;


--Window fuctions01: . Ranking de Artilheiros por Posição (DENSE_RANK)
--Calcula a colocação de cada jogador dentro da sua própria posição tática 
--(PARTITION BY pos.nme_descricao), mantendo os detalhes de cada atleta sem esconder ninguém.
SELECT 
    pos.nme_descricao AS posicao,
    j.nme_jogador AS jogador,
    p.nme_pais AS selecao,
    SUM(d.num_gols_pro) AS total_gols,
    DENSE_RANK() OVER (
        PARTITION BY pos.nme_descricao 
        ORDER BY SUM(d.num_gols_pro) DESC, SUM(d.num_assistencias) DESC
    ) AS ranking_posicao
FROM tb_desempenho_jogador_partida d
INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador
INNER JOIN tb_posicao pos ON j.idt_posicao = pos.idt_posicao
INNER JOIN tb_pais p ON j.idt_pais = p.idt_pais
GROUP BY pos.nme_descricao, j.nme_jogador, p.nme_pais
HAVING SUM(d.num_gols_pro) > 0
ORDER BY posicao, ranking_posicao;




--2. Evolução de Minutagem e Gols Jogo a Jogo por Jogador (LAG)
--Mostra o histórico partida a partida de cada jogador em ordem cronológica, 
--comparando os minutos jogados na partida atual com a partida anterior (LAG) do mesmo atleta.
SELECT 
    j.nme_jogador AS jogador,
    pt.dta_partida AS data_jogo,
    d.num_min_jogados AS minutos_jogo_atual,
    LAG(d.num_min_jogados, 1, 0) OVER (
        PARTITION BY j.idt_jogador 
        ORDER BY pt.dta_partida ASC
    ) AS minutos_jogo_anterior,
    d.num_min_jogados - LAG(d.num_min_jogados, 1, 0) OVER (
        PARTITION BY j.idt_jogador 
        ORDER BY pt.dta_partida ASC
    ) AS variacao_minutos,
    d.num_gols_pro AS gols_na_partida
FROM tb_desempenho_jogador_partida d
INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador
INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida
ORDER BY j.nme_jogador, pt.dta_partida;




--3. Destaque Individual (Craque) de Cada Partida (ROW_NUMBER)
--Numera os jogadores que atuaram em cada partida (PARTITION BY pt.idt_partida) do melhor para o pior desempenho ofensivo, 
--filtrando apenas o 1º de cada jogo.
WITH cte_desempenho_jogo AS (
    SELECT 
        pt.idt_partida,
        pt.dta_partida,
        j.nme_jogador AS jogador,
        p.nme_pais AS selecao,
        d.num_gols_pro AS gols,
        d.num_assistencias AS assistencias,
        ROW_NUMBER() OVER (
            PARTITION BY pt.idt_partida 
            ORDER BY d.num_gols_pro DESC, d.num_assistencias DESC, d.num_min_jogados DESC
        ) AS rank_partida
    FROM tb_desempenho_jogador_partida d
    INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida
    INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador
    INNER JOIN tb_pais p ON j.idt_pais = p.idt_pais
)
SELECT 
    idt_partida,
    dta_partida,
    jogador AS destaque_partida,
    selecao,
    gols,
    assistencias
FROM cte_desempenho_jogo
WHERE rank_partida = 1
ORDER BY idt_partida;









































