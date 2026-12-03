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
 
ALTER TABLE Ciclo_Cultivo ADD CONSTRAINT FK_Ciclo_Cultivo_2
    FOREIGN KEY (fk_Variedade_id_variedade)
    REFERENCES Variedade (id_variedade)
    ON DELETE RESTRICT;
 
ALTER TABLE Ciclo_Cultivo ADD CONSTRAINT FK_Ciclo_Cultivo_3
    FOREIGN KEY (fk_Unidade_Hidroponica_id_unidade)
    REFERENCES Unidade_Hidroponica (id_unidade)
    ON DELETE RESTRICT;
 
ALTER TABLE Variedade ADD CONSTRAINT FK_Variedade_2
    FOREIGN KEY (fk_Cultura_id_cultura)
    REFERENCES Cultura (id_cultura)
    ON DELETE RESTRICT;
 
ALTER TABLE Ocorrencia ADD CONSTRAINT FK_Ocorrencia_2
    FOREIGN KEY (fk_Ciclo_Cultivo_id_ciclo)
    REFERENCES Ciclo_Cultivo (id_ciclo)
    ON DELETE RESTRICT;
 
ALTER TABLE Etapa_Ciclo ADD CONSTRAINT FK_Etapa_Ciclo_2
    FOREIGN KEY (fk_Ciclo_Cultivo_id_ciclo)
    REFERENCES Ciclo_Cultivo (id_ciclo)
    ON DELETE RESTRICT;

CREATE UNIQUE INDEX um_ativo_por_unidade
    ON Ciclo_Cultivo (fk_Unidade_Hidroponica_id_unidade) WHERE situacao = 'ATIVO';

COMMIT;
