--- 03_otimizacao_indices.sql

-- Índice 1: B-Tree (JOIN por partida em quase todas as consultas)
-- Quase todas as consultas ligam d.idt_partida = pt.idt_partida
-- A PK da tabela é (idt_jogador, idt_partida), que começa por idt_jogador e não ajuda numa busca só por partida.
CREATE INDEX idx_desempenho_partida
    ON tb_desempenho_jogador_partida (idt_partida);

-- Índice 2: B-Tree composto com INCLUDE (JOIN jogador + Copa na convocação)
-- É o JOIN "mesmo jogador e mesma Copa" das Consultas 1, 4, 7 e da Window 03.
-- A PK da tabela começa por idt_copa, idt_selecao, então esse padrão de busca não a aproveita.
-- O INCLUDE permite que a consulta leia a seleção direto do índice, sem ir à tabela.
CREATE INDEX idx_convocacao_jogador_copa
    ON tb_convocacao (idt_jogador, idt_copa) INCLUDE (idt_selecao);

-- Índice 3: Hash (JOIN por igualdade partida -> estádio)
--Serve ao JOIN por igualdade da Consulta 2 (bilheteria por estádio).
--Hash só suporta =, e é justamente o caso aqui.
CREATE INDEX idx_partida_estadio_hash
    ON tb_partida USING HASH (idt_estadio);

--Para refazer a medição "antes":
--DROP INDEX idx_desempenho_partida;
--DROP INDEX idx_convocacao_jogador_copa;
--DROP INDEX idx_partida_estadio_hash;

ANALYZE;

--Medição A
EXPLAIN (ANALYZE, BUFFERS)
SELECT pt.idt_copa, SUM(d.num_gols_pro) AS gols
FROM tb_desempenho_jogador_partida d
INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida
WHERE d.idt_partida = 10 
GROUP BY pt.idt_copa;


--Medição B
EXPLAIN (ANALYZE, BUFFERS)
SELECT cv.idt_selecao, SUM(d.num_gols_pro) AS gols
FROM tb_desempenho_jogador_partida d
INNER JOIN tb_partida pt ON d.idt_partida = pt.idt_partida
INNER JOIN tb_convocacao cv
    ON cv.idt_jogador = d.idt_jogador
   AND cv.idt_copa = pt.idt_copa
WHERE d.idt_jogador = 100  -- troque por um idt_jogador que exista
GROUP BY cv.idt_selecao;


--Medição C
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*), SUM(vlr_bilheteria)
FROM tb_partida
WHERE idt_estadio = 5;
