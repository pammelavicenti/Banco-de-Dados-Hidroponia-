"""Testes de integração em esquema isolado, com rollback ao final."""
from pathlib import Path
from uuid import uuid4
from unittest.mock import patch
import os
import psycopg
from psycopg.conninfo import conninfo_to_dict
from app import app, conectar


def aplicar(db, arquivo):
    sql = arquivo.read_text(encoding="utf8").replace("BEGIN;", "").replace("COMMIT;", "")
    return db.execute(sql)


def verificar(db, pasta, legado=False):
    esquema = "teste_" + uuid4().hex
    db.execute("CREATE SCHEMA " + esquema)
    db.execute("SET LOCAL search_path TO " + esquema)
    aplicar(db, pasta / "01_esquema.sql")
    aplicar(db, pasta / "02_carga.sql")
    if legado:
        db.execute("INSERT INTO cultura VALUES (85, 'Teste', NULL)")
    for _ in range(2):
        aplicar(db, Path("sql/03_ajuste.sql"))
    codigo = db.execute("INSERT INTO cultura(nome) VALUES ('Nova') RETURNING id_cultura").fetchone()["id_cultura"]
    assert codigo == (86 if legado else 2)
    assert db.execute("""SELECT count(*) AS n FROM pg_constraint
        WHERE connamespace=current_schema()::regnamespace AND contype='f' AND confdeltype='r'""").fetchone()["n"] == 5
    consultas = aplicar(db, Path("sql/04_consultas.sql"))
    contagens = []
    while True:
        contagens.append(len(consultas.fetchall()))
        if not consultas.nextset():
            break
    assert contagens == [3,3,3,6,2,3,2,3]
    for comando in ["DELETE FROM cultura WHERE id_cultura=1",
                    "DELETE FROM variedade WHERE id_variedade=10",
                    "DELETE FROM unidade_hidroponica WHERE id_unidade=1",
                    "DELETE FROM ciclo_cultivo WHERE id_ciclo=15",
                    "DELETE FROM etapa_ciclo WHERE id_etapa=43",
                    "UPDATE etapa_ciclo SET fk_ciclo_cultivo_id_ciclo=15 WHERE id_etapa=43"]:
        try:
            with db.transaction():
                db.execute(comando)
                db.execute("SET CONSTRAINTS ALL IMMEDIATE")
        except psycopg.IntegrityError as erro:
            assert erro.sqlstate in ("23503","23001","23514")
        else:
            raise AssertionError(comando)
    print(pasta, codigo, contagens, "RN15 OK")
    db.rollback()


if __name__ == "__main__":
    assert conninfo_to_dict(os.environ["DATABASE_URL"])["host"] == "127.0.0.1"
    with conectar() as banco:
        verificar(banco, Path("sql"))
        original = Path(".work/hidroponia-aiven/sql")
        if original.exists():
            verificar(banco, original, True)
    cliente = app.test_client()
    assert cliente.get("/").status_code == 200
    with cliente.session_transaction() as sessao:
        token = sessao["token"]
    for rota, dados, esperado in [
        ("", {"nome":"  "}, "nome válido"),
        ("", {"nome":"x"*51}, "nome válido"),
        ("", {"nome":"A","descricao":"a"*251}, "descrição válida"),
        ("/2147483648/editar", {"nome":"A"}, "não encontrada"),
        ("/2147483648/excluir", {"confirmar":"sim"}, "não encontrada"),
        ("/1/excluir", {}, "Confirme a exclusão")]:
        resp = cliente.post("/culturas"+rota, data=dict(token=token, **dados), follow_redirects=True)
        assert esperado in resp.get_data(as_text=True)
    with patch("app.conectar", side_effect=psycopg.OperationalError("segredo-teste")):
        resp = cliente.get("/")
        assert resp.status_code == 503 and b"segredo-teste" not in resp.data
    print("Validações, IDs, confirmação e erro de conexão OK")
