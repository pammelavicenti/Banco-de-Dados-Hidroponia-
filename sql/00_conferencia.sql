SELECT current_database(), current_user, current_schema();
SELECT table_name, column_name, data_type, character_maximum_length, is_nullable, is_identity
FROM information_schema.columns
WHERE table_schema = current_schema() AND table_name IN
('cultura','variedade','unidade_hidroponica','ciclo_cultivo','etapa_ciclo','ocorrencia')
ORDER BY table_name, ordinal_position;

SELECT conrelid::regclass AS tabela, conname, pg_get_constraintdef(oid) AS vinculo
FROM pg_constraint WHERE connamespace = current_schema()::regnamespace AND contype = 'f'
AND conrelid::regclass::text IN ('variedade','ciclo_cultivo','ocorrencia','etapa_ciclo');

-- Só execute as consultas seguintes se as tabelas já existirem.
SELECT * FROM cultura ORDER BY id_cultura;
SELECT * FROM variedade ORDER BY id_variedade;
SELECT c.id_ciclo AS ciclo_sem_etapa FROM ciclo_cultivo c
WHERE NOT EXISTS (SELECT FROM etapa_ciclo e WHERE e.fk_ciclo_cultivo_id_ciclo=c.id_ciclo);
