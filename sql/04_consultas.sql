-- Consulta 1 — Ciclo ativo de cada unidade
SELECT
    u.id_unidade,
    u.localizacao,
    c.id_ciclo,
    v.nome AS variedade,
    c.quantidade_inicial
FROM Unidade_Hidroponica AS u
LEFT JOIN Ciclo_Cultivo AS c
    ON c.fk_Unidade_Hidroponica_id_unidade = u.id_unidade
   AND c.situacao = 'ATIVO'
LEFT JOIN Variedade AS v
    ON v.id_variedade = c.fk_Variedade_id_variedade
ORDER BY u.id_unidade;

-- Consulta 2 —Ciclos por cultura e período de início.
SELECT
    c.id_ciclo,
    cu.nome AS cultura,
    v.nome AS variedade,
    u.id_unidade,
    c.data_inicio,
    c.situacao
FROM Ciclo_Cultivo AS c
INNER JOIN Variedade AS v
    ON v.id_variedade = c.fk_Variedade_id_variedade
INNER JOIN Cultura AS cu
    ON cu.id_cultura = v.fk_Cultura_id_cultura
INNER JOIN Unidade_Hidroponica AS u
    ON u.id_unidade = c.fk_Unidade_Hidroponica_id_unidade
WHERE cu.nome = 'Alface'
  AND c.data_inicio >= '2026-09-01'
  AND c.data_inicio < '2026-11-01'
ORDER BY c.data_inicio, c.id_ciclo;

-- Consulta 3 — Etapas de um ciclo.
SELECT
    c.id_ciclo,
    e.nome AS etapa,
    e.data_inicio,
    e.data_fim
FROM Ciclo_Cultivo AS c
INNER JOIN Etapa_Ciclo AS e
    ON e.fk_Ciclo_Cultivo_id_ciclo = c.id_ciclo
WHERE c.id_ciclo = 15
ORDER BY e.data_inicio, e.id_etapa;

-- Consulta 4 — Quantidade de ocorrências por ciclo.
SELECT
    c.id_ciclo,
    v.nome AS variedade,
    c.situacao,
    COUNT(o.id_ocorrencia) AS total_ocorrencias
FROM Ciclo_Cultivo AS c
INNER JOIN Variedade AS v
    ON v.id_variedade = c.fk_Variedade_id_variedade
LEFT JOIN Ocorrencia AS o
    ON o.fk_Ciclo_Cultivo_id_ciclo = c.id_ciclo
GROUP BY
    c.id_ciclo,
    v.nome,
    c.situacao
ORDER BY total_ocorrencias DESC, c.id_ciclo;

-- Consulta 5 — Produção por unidade e período de colheita
SELECT
    u.id_unidade,
    u.localizacao,
    COUNT(c.id_ciclo) AS ciclos_com_colheita,
    SUM(c.quantidade_colhida) AS plantas_colhidas,
    COUNT(c.massa_colhida_kg) AS colheitas_com_pesagem,
    SUM(c.massa_colhida_kg) AS massa_registrada_kg
FROM Ciclo_Cultivo AS c
INNER JOIN Unidade_Hidroponica AS u
    ON u.id_unidade = c.fk_Unidade_Hidroponica_id_unidade
WHERE c.situacao = 'ENCERRADO'
  AND c.data_colheita >= '2026-09-01'
  AND c.data_colheita < '2026-12-01'
GROUP BY
    u.id_unidade,
    u.localizacao
ORDER BY u.id_unidade;

-- Consulta 6 — Quantidade de ciclos por variedade e situação
SELECT
    v.nome AS variedade,
    COUNT(c.id_ciclo) AS total_ciclos,
    SUM(
        CASE WHEN c.situacao = 'ATIVO'
             THEN 1 ELSE 0 END
    ) AS ativos,
    SUM(
        CASE WHEN c.situacao = 'ENCERRADO'
             THEN 1 ELSE 0 END
    ) AS encerrados,
    SUM(
        CASE WHEN c.situacao = 'CANCELADO'
             THEN 1 ELSE 0 END
    ) AS cancelados
FROM Variedade AS v
LEFT JOIN Ciclo_Cultivo AS c
    ON c.fk_Variedade_id_variedade = v.id_variedade
GROUP BY
    v.id_variedade,
    v.nome
ORDER BY v.id_variedade;

-- Consulta 7 — Histórico de ocorrências de um ciclo
SELECT
    c.id_ciclo,
    u.id_unidade,
    o.data_hora,
    o.tipo,
    o.descricao
FROM Ocorrencia AS o
INNER JOIN Ciclo_Cultivo AS c
    ON c.id_ciclo = o.fk_Ciclo_Cultivo_id_ciclo
INNER JOIN Unidade_Hidroponica AS u
    ON u.id_unidade = c.fk_Unidade_Hidroponica_id_unidade
WHERE c.id_ciclo = 15
ORDER BY o.data_hora, o.id_ocorrencia;

-- Consulta 8 — Percentual de plantas colhidas por ciclo
SELECT
    c.id_ciclo,
    v.nome AS variedade,
    c.quantidade_inicial,
    c.quantidade_colhida,
    ROUND(
        100.0 * c.quantidade_colhida
        / NULLIF(c.quantidade_inicial, 0),
        2
    ) AS percentual_colhido
FROM Ciclo_Cultivo AS c
INNER JOIN Variedade AS v
    ON v.id_variedade = c.fk_Variedade_id_variedade
WHERE c.situacao = 'ENCERRADO'
  AND c.data_colheita IS NOT NULL
ORDER BY percentual_colhido DESC, c.id_ciclo;
