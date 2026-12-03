CREATE OR REPLACE FUNCTION verificar_etapas_hidroponia() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE alvo integer;
BEGIN
    IF TG_TABLE_NAME = 'ciclo_cultivo' THEN
        alvo := NEW.id_ciclo;
    ELSE
        alvo := OLD.fk_ciclo_cultivo_id_ciclo;
        -- Serializa remoções concorrentes do mesmo ciclo.
        UPDATE ciclo_cultivo SET id_ciclo = id_ciclo WHERE id_ciclo = alvo;
    END IF;
    IF EXISTS (SELECT FROM ciclo_cultivo WHERE id_ciclo = alvo)
       AND NOT EXISTS (SELECT FROM etapa_ciclo WHERE fk_ciclo_cultivo_id_ciclo = alvo) THEN
        RAISE EXCEPTION 'Todo ciclo precisa de pelo menos uma etapa.' USING ERRCODE = '23514';
    END IF;
    RETURN NULL;
END $$;

