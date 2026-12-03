BEGIN;

CREATE TABLE Ciclo_Cultivo (
    id_ciclo INTEGER PRIMARY KEY,
    data_inicio DATE NOT NULL,
    quantidade_inicial INTEGER NOT NULL,
    massa_colhida_kg DECIMAL(10,3),
    situacao VARCHAR(100) NOT NULL,
    data_fim_prevista DATE NOT NULL,
    data_fim_real DATE,
    data_colheita DATE,
    quantidade_colhida INTEGER,
    fk_Variedade_id_variedade INTEGER NOT NULL,
    fk_Unidade_Hidroponica_id_unidade INTEGER NOT NULL,
    CHECK (quantidade_inicial > 0),
    CHECK (situacao IN ('ATIVO','ENCERRADO','CANCELADO')),
    CHECK ((situacao = 'ATIVO') = (data_fim_real IS NULL)),
    CHECK (data_fim_prevista >= data_inicio AND data_fim_real >= data_inicio),
    CHECK ((data_colheita IS NULL AND quantidade_colhida IS NULL AND massa_colhida_kg IS NULL)
        OR (situacao = 'ENCERRADO' AND data_colheita IS NOT NULL
            AND data_colheita BETWEEN data_inicio AND data_fim_real
            AND quantidade_colhida IS NOT NULL AND quantidade_colhida BETWEEN 1 AND quantidade_inicial
            AND (massa_colhida_kg IS NULL OR massa_colhida_kg BETWEEN 0 AND 9999999.999)))
);

CREATE TABLE Variedade (
    id_variedade INTEGER PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao VARCHAR(250),
    fk_Cultura_id_cultura INTEGER NOT NULL
);

CREATE TABLE Cultura (
    id_cultura INTEGER PRIMARY KEY,
    nome VARCHAR(50) NOT NULL CHECK (btrim(nome) <> ''),
    descricao VARCHAR(250)
);

CREATE TABLE Unidade_Hidroponica (
    id_unidade INTEGER PRIMARY KEY,
    localizacao VARCHAR(100) NOT NULL,
    capacidade_plantas INTEGER NOT NULL CHECK (capacidade_plantas > 0)
);

CREATE TABLE Ocorrencia (
    descricao VARCHAR(250) NOT NULL,
    id_ocorrencia INTEGER PRIMARY KEY,
    data_hora TIMESTAMP NOT NULL,
    tipo VARCHAR(100) NOT NULL,
    fk_Ciclo_Cultivo_id_ciclo INTEGER NOT NULL
);

CREATE TABLE Etapa_Ciclo (
    id_etapa INTEGER PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    data_inicio DATE NOT NULL,
    data_fim DATE CHECK (data_fim >= data_inicio),
    fk_Ciclo_Cultivo_id_ciclo INTEGER NOT NULL
);
 
COMMIT;
