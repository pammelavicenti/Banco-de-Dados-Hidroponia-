DROP TRIGGER IF EXISTS validar_novo_ciclo ON ciclo_cultivo;
CREATE CONSTRAINT TRIGGER validar_novo_ciclo AFTER INSERT OR UPDATE OF id_ciclo ON ciclo_cultivo
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION verificar_etapas_hidroponia();
DROP TRIGGER IF EXISTS preservar_etapa ON etapa_ciclo;
CREATE CONSTRAINT TRIGGER preservar_etapa AFTER DELETE OR UPDATE OF fk_ciclo_cultivo_id_ciclo ON etapa_ciclo
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION verificar_etapas_hidroponia();
