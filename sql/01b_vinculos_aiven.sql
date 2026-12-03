BEGIN;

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
