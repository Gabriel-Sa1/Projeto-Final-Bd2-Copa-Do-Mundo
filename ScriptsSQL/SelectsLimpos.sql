--SELECT 01:
--Mostra um top10 de selecoes que mais fizeram gols em todas as copas, é agrupado por ano da copa, a seleacao e o pais
--Então mesmo que a França 2022 e 2026 fizeram mais de 10 gols, vai aparecer duas diferentes por o idt_selecao é diferente
SELECT 
    co.num_ano AS ano_copa,
    p.nme_pais AS selecao,
    COUNT(DISTINCT d.idt_partida) AS total_partidas,
    SUM(d.num_gols_pro) AS total_gols,
    SUM(d.num_assistencias) AS total_assistencias,
    MIN(pt.dta_partida) AS primeiro_jogo,
    MAX(pt.dta_partida) AS ultimo_jogo
FROM tb_desempenho_jogador_partida d
INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida
INNER JOIN tb_convocacao cv  
    ON cv.idt_jogador = d.idt_jogador 
   AND cv.idt_copa = pt.idt_copa
INNER JOIN tb_selecao s ON cv.idt_selecao = s.idt_selecao 
INNER JOIN tb_pais p ON s.idt_pais = p.idt_pais 
INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa 
GROUP BY co.num_ano, s.idt_selecao, p.nme_pais 
HAVING SUM(d.num_gols_pro) > 0
ORDER BY co.num_ano, total_gols DESC, total_assistencias DESC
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
INNER JOIN tb_estadio e ON pt.idt_estadio = e.idt_estadio
INNER JOIN tb_cidade c ON e.idt_cidade = c.idt_cidade 
INNER JOIN tb_pais pa ON c.idt_pais_cidade = pa.idt_pais 
INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa 
GROUP BY co.num_ano, pa.nme_pais, c.nme_cidade, e.nme_estadio 
HAVING COUNT(pt.idt_partida) >= 3
   AND SUM(pt.vlr_bilheteria) > 450000.00 
ORDER BY co.num_ano, bilheteria_total DESC;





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
INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador 
INNER JOIN tb_pais p ON j.idt_pais = p.idt_pais 
INNER JOIN tb_posicao pos ON j.idt_posicao = pos.idt_posicao 
INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida 
INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa 
GROUP BY co.num_ano, j.idt_jogador, j.nme_jogador, p.nme_pais, pos.nme_descricao 
HAVING COUNT(d.idt_partida) >= 3 
   AND SUM(d.num_gols_pro + d.num_assistencias) > 2 
ORDER BY co.num_ano, total_gols DESC, total_assistencias DESC, media_minutos_jogados DESC;




--SELECT 04:
--Ela mostra as 10 seleções que mais cometeram faltas, com técnico, jogos, média de
--faltas por jogo e cartões.
SELECT 
    co.num_ano AS ano_copa,
    p.nme_pais AS selecao, 
    s.nme_tecnico AS tecnico, 
    COUNT(DISTINCT d.idt_partida) AS jogos_disputados, 
    SUM(d.num_faltas_cometidas) AS total_faltas_cometidas,
    ROUND(SUM(d.num_faltas_cometidas)::DECIMAL / COUNT(DISTINCT d.idt_partida), 2) AS media_faltas_por_jogo, 
    SUM(d.num_cartoes_amarelos) AS total_amarelos, 
    SUM(d.num_cartoes_vermelhos) AS total_vermelhos 
FROM tb_desempenho_jogador_partida d 
INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida 
INNER JOIN tb_convocacao cv 
    ON cv.idt_jogador = d.idt_jogador 
   AND cv.idt_copa = pt.idt_copa
INNER JOIN tb_selecao s ON cv.idt_selecao = s.idt_selecao
INNER JOIN tb_pais p ON s.idt_pais = p.idt_pais
INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa 
GROUP BY co.num_ano, s.idt_selecao, p.nme_pais, s.nme_tecnico 
HAVING SUM(d.num_faltas_cometidas) > 0 
ORDER BY total_faltas_cometidas DESC, total_vermelhos DESC, total_amarelos DESC 
limit 10;





--SELECT 05(CTE01):
--Ela mostra, para cada fase de cada Copa, os 5 jogadores que mais cometeram faltas, com seleção, jogos na fase, média de faltas e cartões.
--Etapa01: Ela vai criar uma tabela temporária com o total de faltas de cada jogador em cada fase e ja numera o ranking
--Etapa02: O Select final le essa tabela temporaria e fica só com os 5 primeiros de cada fase
WITH cte_faltas_por_fase AS (
    SELECT 
        co.num_ano, 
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
            PARTITION BY co.num_ano, f.idt_fase
            ORDER BY 
                SUM(d.num_faltas_cometidas) DESC, 
                SUM(d.num_cartoes_vermelhos) DESC, 
                SUM(d.num_cartoes_amarelos) DESC
        ) AS posicao_ranking 
    FROM tb_desempenho_jogador_partida d 
    INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador 
    INNER JOIN tb_pais p ON j.idt_pais = p.idt_pais 
    INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida 
    INNER JOIN tb_fase f ON pt.idt_fase = f.idt_fase 
    INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa 
    GROUP BY 
        co.num_ano,
        f.idt_fase, 
        f.nme_descricao_fase, 
        j.idt_jogador, 
        j.nme_jogador, 
        p.nme_pais
    HAVING SUM(d.num_faltas_cometidas) > 0 
)
SELECT 
    num_ano AS ano_copa, 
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
        co.num_ano, 
        j.idt_jogador, 
        j.nme_jogador AS jogador, 
        p.nme_pais AS selecao, 
        pos.nme_sigla_posicao AS posicao, 
        SUM(CASE WHEN d.flg_titular = FALSE THEN d.num_gols_pro ELSE 0 END) AS gols_reserva, 
        SUM(CASE WHEN d.flg_titular = FALSE THEN d.num_assistencias ELSE 0 END) AS assistencias_reserva,
        SUM(CASE WHEN d.flg_titular = FALSE THEN d.num_gols_pro + d.num_assistencias ELSE 0 END) AS part_gols_reserva, 
        SUM(CASE WHEN d.flg_titular = FALSE THEN d.num_min_jogados ELSE 0 END) AS min_reserva, 
        SUM(CASE WHEN d.flg_titular = TRUE THEN d.num_gols_pro + d.num_assistencias ELSE 0 END) AS part_gols_titular, 
        SUM(CASE WHEN d.flg_titular = TRUE THEN d.num_min_jogados ELSE 0 END) AS min_titular 
    FROM tb_desempenho_jogador_partida d 
    INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador 
    INNER JOIN tb_pais p ON j.idt_pais = p.idt_pais 
    INNER JOIN tb_posicao pos ON j.idt_posicao = pos.idt_posicao 
    INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida 
    INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa 
    GROUP BY co.num_ano, j.idt_jogador, j.nme_jogador, p.nme_pais, pos.nme_sigla_posicao 
)
SELECT 
    num_ano AS ano_copa, 
    jogador, 
    selecao, 
    posicao, 
    part_gols_reserva, 
    gols_reserva, 
    assistencias_reserva, 
    min_reserva, 
    ROUND(COALESCE((part_gols_reserva::DECIMAL / NULLIF(min_reserva, 0)) * 90, 0), 2) AS participacoes_por_90min_reserva, 
    part_gols_titular, 
    min_titular, 
    ROUND(COALESCE((part_gols_titular::DECIMAL / NULLIF(min_titular, 0)) * 90, 0), 2) AS participacoes_por_90min_titular 
FROM cte_rendimento_condicao
WHERE part_gols_reserva >= 2 
  AND min_reserva > 0 
  AND (part_gols_reserva::DECIMAL / NULLIF(min_reserva, 0)) > COALESCE(part_gols_titular::DECIMAL / NULLIF(min_titular, 0), 0) 
ORDER BY num_ano, participacoes_por_90min_reserva DESC;





--SELECT07(CTE03):
--Ela mostra, para cada seleção em cada Copa, os jogadores responsáveis por 30% ou mais dos gols
--do time, quem carregou a seleção.
--ETAPA01: CTE1 calcula o total de gols de cada seleção em cada COPA
--ETAPA02: CTE2 calcula os gols e assistencias de cada jogador em cada COPA, já com a seleção dele
--ETAPA03: SELECT final junta as duas CTEs e calcula o percentual: gols do jogador / gols da seleção
WITH cte_gols_selecao AS (
    SELECT
        co.num_ano,
        s.idt_selecao, 
        p.nme_pais AS selecao, 
        SUM(d.num_gols_pro) AS total_gols_selecao 
    FROM tb_desempenho_jogador_partida d 
    INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida
    INNER JOIN tb_convocacao cv 
        ON cv.idt_jogador = d.idt_jogador
       AND cv.idt_copa = pt.idt_copa
    INNER JOIN tb_selecao s ON cv.idt_selecao = s.idt_selecao 
    INNER JOIN tb_pais p ON s.idt_pais = p.idt_pais 
    INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa 
    GROUP BY co.num_ano, s.idt_selecao, p.nme_pais 
    HAVING SUM(d.num_gols_pro) > 0 
),
cte_gols_jogador AS (
    SELECT
        co.num_ano, 
        cv.idt_selecao, 
        j.idt_jogador, 
        j.nme_jogador AS jogador, 
        pos.nme_descricao AS posicao,
        COUNT(d.idt_partida) AS partidas_jogadas, 
        SUM(d.num_gols_pro) AS gols_jogador, 
        SUM(d.num_assistencias) AS assistencias_jogador 
    FROM tb_desempenho_jogador_partida d 
    INNER JOIN tb_jogador j ON d.idt_jogador = j.idt_jogador 
    INNER JOIN tb_posicao pos ON j.idt_posicao = pos.idt_posicao 
    INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida 
    INNER JOIN tb_convocacao cv 
        ON cv.idt_jogador = d.idt_jogador
       AND cv.idt_copa = pt.idt_copa
    INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa 
    GROUP BY co.num_ano, cv.idt_selecao, j.idt_jogador, j.nme_jogador, pos.nme_descricao 
)
SELECT
    gs.num_ano AS ano_copa, 
    gs.selecao, 
    gj.jogador, 
    gj.posicao, 
    gj.partidas_jogadas,
    gj.gols_jogador, 
    gs.total_gols_selecao, 
    ROUND((gj.gols_jogador::DECIMAL / gs.total_gols_selecao) * 100, 1) AS percentual_gols_time, 
    gj.assistencias_jogador 
FROM cte_gols_jogador gj 
INNER JOIN cte_gols_selecao gs 
    ON gj.idt_selecao = gs.idt_selecao 
   AND gj.num_ano = gs.num_ano 
WHERE (gj.gols_jogador::DECIMAL / gs.total_gols_selecao) >= 0.30 
ORDER BY gs.num_ano, percentual_gols_time DESC, gj.gols_jogador DESC;





--SELECT08(Win01):
--Ela mostra, para cada função (árbitro principal, assistente, VAR...) de cada Copa, os 3 árbitros com
--a maior nota média, com nacionalidade e número de jogos.
--ETAPA01: A CTE calcula a nota média de cada árbitro em cada função e já numera o ranking.
--ETAPA02: O SELECT final fica só com os 3 primeiros de cada função.
WITH cte_ranking_arbitros AS (
    SELECT
        co.num_ano,
        fu.idt_funcao, 
        fu.nme_descricao_funcao AS funcao,
        a.nme_arbitro AS arbitro,
        pa.nme_pais AS nacionalidade, 
        COUNT(atu.idt_partida) AS partidas_apitadas, 
        ROUND(AVG(atu.vlr_nota_atuacao), 2) AS nota_media, 
        RANK() OVER ( 
    		PARTITION BY co.num_ano, fu.idt_funcao 
    		ORDER BY AVG(atu.vlr_nota_atuacao) DESC 
		) AS posicao_funcao 
    FROM tb_atuacao_arbitro_partida atu 
    INNER JOIN tb_arbitro a ON atu.idt_juiz = a.idt_juiz
    INNER JOIN tb_funcao fu ON atu.idt_funcao = fu.idt_funcao 
    INNER JOIN tb_pais pa ON a.idt_naturalidade = pa.idt_pais 
    INNER JOIN tb_partida pt ON atu.idt_partida = pt.idt_partida 
    INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa 
    GROUP BY co.num_ano, fu.idt_funcao, fu.nme_descricao_funcao, 
             a.idt_juiz, a.nme_arbitro, pa.nme_pais
    HAVING COUNT(atu.idt_partida) >= 2 
)
SELECT
    num_ano AS ano_copa, 
    funcao, 
    posicao_funcao AS top_funcao, 
    arbitro, 
    nacionalidade, 
    partidas_apitadas, 
    nota_media 
FROM cte_ranking_arbitros 
WHERE posicao_funcao <= 3
ORDER BY num_ano, idt_funcao, posicao_funcao, arbitro;





--SELECT09(win02):
--Faz um ranking de gols das seleções dentro de cada grupo (desempate por assistências e depois por ordem alfabética), 
--mostrando a posição real no grupo e a fase alcançada na Copa.
SELECT
    co.num_ano AS ano_copa,
    pc.nme_grupo AS grupo,  
    p.nme_pais AS selecao,
    SUM(d.num_gols_pro) AS total_gols, 
    SUM(d.num_assistencias) AS total_assistencias, 
   	ROW_NUMBER() OVER ( 
        PARTITION BY co.num_ano, pc.nme_grupo 
        ORDER BY SUM(d.num_gols_pro) DESC,
                 SUM(d.num_assistencias) DESC, 
                 p.nme_pais ASC 
    ) AS ranking_gols_grupo, 
    pc.num_pos_grupo AS posicao_real_grupo, 
    f.nme_descricao_fase AS fase_alcancada 
FROM tb_participacao_selecao_copa pc 
INNER JOIN tb_selecao s ON pc.idt_selecao = s.idt_selecao 
INNER JOIN tb_pais p ON s.idt_pais = p.idt_pais 
INNER JOIN tb_copa co ON pc.idt_copa = co.idt_copa 
INNER JOIN tb_fase f ON pc.idt_fase_alcancada = f.idt_fase 
INNER JOIN tb_convocacao cv
    ON cv.idt_selecao = pc.idt_selecao
   AND cv.idt_copa = pc.idt_copa
INNER JOIN tb_desempenho_jogador_partida d ON cv.idt_jogador = d.idt_jogador 
INNER JOIN tb_partida pt 
    ON d.idt_partida = pt.idt_partida
   AND pt.idt_copa = pc.idt_copa
GROUP BY co.num_ano, pc.nme_grupo, s.idt_selecao, p.nme_pais, 
         pc.num_pos_grupo, f.idt_fase, f.nme_descricao_fase
ORDER BY co.num_ano, pc.nme_grupo, ranking_gols_grupo;





--SELECT10(win03):
--Ela mostra cada jogo da Copa com mandante, visitante, placar e estádio, e classifica os jogos de
--cada fase do que teve mais gols para o que teve menos.
--A CTE calcula o placar de cada partida.
--O SELECT final traz os nomes, o estádio, a fase e aplica o RANK().

WITH cte_placar AS ( 
    SELECT
        pt.idt_partida, 
        SUM(CASE WHEN cv.idt_selecao = pt.idt_selecao_mandante
                 THEN d.num_gols_pro ELSE d.num_gols_contra END) AS gols_mandante, 
        SUM(CASE WHEN cv.idt_selecao = pt.idt_selecao_visitante
                 THEN d.num_gols_pro ELSE d.num_gols_contra END) AS gols_visitante 
    FROM tb_partida pt 
    INNER JOIN tb_desempenho_jogador_partida d ON d.idt_partida = pt.idt_partida 
    INNER JOIN tb_convocacao cv 
        ON cv.idt_jogador = d.idt_jogador
       AND cv.idt_copa = pt.idt_copa
    GROUP BY pt.idt_partida 
)
SELECT
    co.num_ano AS ano_copa, 
    f.nme_descricao_fase AS fase, 
    pt.dta_partida AS data_jogo, 
    e.nme_estadio AS estadio, 
    pm.nme_pais AS mandante, 
    pl.gols_mandante, 
    pl.gols_visitante, 
    pv.nme_pais AS visitante, 
    pl.gols_mandante + pl.gols_visitante AS total_gols_jogo, 
    RANK() OVER (
        PARTITION BY co.num_ano, f.idt_fase 
        ORDER BY pl.gols_mandante + pl.gols_visitante DESC,
		pt.dta_partida
    ) AS ranking_gols_na_fase 
FROM cte_placar pl 
INNER JOIN tb_partida pt ON pl.idt_partida = pt.idt_partida 
INNER JOIN tb_copa co ON pt.idt_copa = co.idt_copa 
INNER JOIN tb_fase f ON pt.idt_fase = f.idt_fase 
INNER JOIN tb_estadio e ON pt.idt_estadio = e.idt_estadio 
INNER JOIN tb_selecao sm ON pt.idt_selecao_mandante = sm.idt_selecao 
INNER JOIN tb_pais pm ON sm.idt_pais = pm.idt_pais
INNER JOIN tb_selecao sv ON pt.idt_selecao_visitante = sv.idt_selecao
INNER JOIN tb_pais pv ON sv.idt_pais = pv.idt_pais 
ORDER BY co.num_ano, f.idt_fase, ranking_gols_na_fase, pt.dta_partida;































