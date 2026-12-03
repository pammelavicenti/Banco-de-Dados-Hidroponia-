BEGIN;

-- 1. Cultura
INSERT INTO Cultura (id_cultura, nome, descricao)
VALUES
    (1, 'Alface',
     'Hortaliça folhosa de ciclo curto, adaptada ao cultivo hidropônico.');

-- 2. Variedades
INSERT INTO Variedade
    (id_variedade, nome, descricao, fk_Cultura_id_cultura)
VALUES
    (10, 'Crespa', 'Alface de folhas crespas verdes.', 1),
    (11, 'Americana', 'Alface com formação de cabeça.', 1),
    (12, 'Lollo Rossa', 'Alface de folhas crespas arroxeadas.', 1);

-- 3. Unidades hidropônicas
INSERT INTO Unidade_Hidroponica
    (id_unidade, localizacao, capacidade_plantas)
VALUES
    (1, 'Estufa A, setor norte', 600),
    (2, 'Estufa B', 300),
    (3, 'Estufa C', 200);

-- 4. Ciclos de cultivo
-- Cada unidade possui, no máximo, um ciclo ativo.
-- A quantidade inicial respeita a capacidade da unidade.
INSERT INTO Ciclo_Cultivo (
    id_ciclo,
    data_inicio,
    quantidade_inicial,
    massa_colhida_kg,
    situacao,
    data_fim_prevista,
    data_fim_real,
    data_colheita,
    quantidade_colhida,
    fk_Variedade_id_variedade,
    fk_Unidade_Hidroponica_id_unidade
)
VALUES
    -- Encerrado com colheita e pesagem.
    (10, '2026-08-01', 200, 47.500, 'ENCERRADO',
     '2026-09-15', '2026-09-15', '2026-09-15', 190, 10, 1),

    -- Segundo ciclo da unidade 1, também encerrado.
    (11, '2026-09-16', 200, 45.000, 'ENCERRADO',
     '2026-10-31', '2026-10-30', '2026-10-30', 180, 11, 1),

    -- Cancelado sem colheita; motivo registrado em ocorrência.
    (12, '2026-10-01', 100, NULL, 'CANCELADO',
     '2026-11-15', '2026-10-10', NULL, NULL, 10, 2),

    -- Encerrado com colheita, mas sem pesagem.
    (13, '2026-10-15', 150, NULL, 'ENCERRADO',
     '2026-11-20', '2026-11-20', '2026-11-20', 140, 11, 2),

    -- Ciclo ativo da unidade 1.
    (15, '2026-11-03', 200, NULL, 'ATIVO',
     '2026-12-08', NULL, NULL, NULL, 10, 1),

    -- Ciclo ativo da unidade 2.
    (16, '2026-11-22', 180, NULL, 'ATIVO',
     '2026-12-27', NULL, NULL, NULL, 10, 2);

-- 5. Etapas dos ciclos
-- Todos os ciclos possuem pelo menos uma etapa.
-- Apenas ciclos ativos possuem etapas em andamento.
INSERT INTO Etapa_Ciclo (
    id_etapa,
    nome,
    data_inicio,
    data_fim,
    fk_Ciclo_Cultivo_id_ciclo
)
VALUES
    (30, 'Berçário',
     '2026-08-01', '2026-08-15', 10),

    (31, 'Crescimento final',
     '2026-08-15', '2026-09-15', 10),

    (32, 'Berçário',
     '2026-09-16', '2026-09-30', 11),

    (33, 'Crescimento final',
     '2026-09-30', '2026-10-30', 11),

    (34, 'Berçário',
     '2026-10-01', '2026-10-10', 12),

    (35, 'Berçário',
     '2026-10-15', '2026-10-29', 13),

    (36, 'Crescimento final',
     '2026-10-29', '2026-11-20', 13),

    (40, 'Germinação',
     '2026-11-03', '2026-11-10', 15),

    (41, 'Berçário',
     '2026-11-10', '2026-11-24', 15),

    (42, 'Crescimento final',
     '2026-11-24', NULL, 15),

    (43, 'Germinação',
     '2026-11-22', NULL, 16);

-- 6. Ocorrências
-- As datas das ocorrências respeitam o período de cada ciclo.
INSERT INTO Ocorrencia (
    id_ocorrencia,
    data_hora,
    tipo,
    descricao,
    fk_Ciclo_Cultivo_id_ciclo
)
VALUES
    (1, '2026-08-20 09:00:00', 'PERDA',
     'Perda de 10 plantas durante o cultivo.', 10),

    (2, '2026-10-05 10:00:00', 'PERDA',
     'Perda de 20 plantas durante o cultivo.', 11),

    (3, '2026-10-10 14:00:00', 'CANCELAMENTO',
     'Ciclo cancelado por falha prolongada na circulação de água.', 12),

    (4, '2026-11-05 09:00:00', 'PERDA',
     'Perda de 10 plantas durante o cultivo.', 13),

    (5, '2026-11-12 14:30:00', 'PRAGA',
     'Presença de pulgões nas folhas das bancadas 3 e 4.', 15),

    (6, '2026-11-15 08:00:00', 'FALHA_EQUIPAMENTO',
     'Bomba de circulação parada por 3 horas.', 15);

COMMIT;
