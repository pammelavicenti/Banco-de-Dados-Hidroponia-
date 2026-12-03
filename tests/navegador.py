"""Roteiro exclusivo para a cópia local com a carga de exemplo."""
from pathlib import Path
from dotenv import dotenv_values
from playwright.sync_api import sync_playwright
import psycopg
from psycopg.conninfo import conninfo_to_dict

uri = dotenv_values(".env")["DATABASE_URL"]
assert conninfo_to_dict(uri)["host"] == "127.0.0.1"
out = Path(".work")
out.mkdir(exist_ok=True)
with psycopg.connect(uri, autocommit=True) as db, sync_playwright() as pw:
    assert not db.execute("select 1 from cultura where nome='Rúcula'").fetchone()
    browser = pw.chromium.launch(channel="chrome", headless=True)
    page = browser.new_page(viewport={"width": 1280, "height": 760})
    page.set_default_timeout(5000)
    page.goto("http://127.0.0.1:5000/")
    def click(nome):
        page.get_by_role("button", name=nome, exact=True).click()
    def conferir(texto):
        page.get_by_text(texto, exact=True).first.wait_for()
        print(texto)
    conferir("Alface")
    page.locator("#nova").click()
    page.locator('[name=nome]').fill("Rúcula")
    click("Cadastrar")
    conferir("Cultura cadastrada.")
    click("Editar Rúcula")
    page.locator("textarea").fill("Folhas de sabor levemente picante.")
    click("Salvar alterações")
    conferir("Cultura atualizada.")
    page.reload()
    conferir("Folhas de sabor levemente picante.")
    registro = db.execute("select id_cultura, descricao from cultura where nome=%s", ("Rúcula",)).fetchone()
    assert registro[1] == "Folhas de sabor levemente picante."
    print(registro)
    page.screenshot(path=out/"edicao.png")
    page.set_viewport_size({"width":390,"height":844})
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
    click("Excluir Rúcula")
    click("Cancelar")
    conferir("Rúcula")
    click("Excluir Rúcula")
    click("Confirmar exclusão")
    conferir("Cultura excluída.")
    click("Excluir Alface")
    click("Confirmar exclusão")
    conferir("Exclusão bloqueada. Há variedades cadastradas para esta cultura.")
    conferir("Alface")
    page.screenshot(path=out/"bloqueio.png")
    assert not db.execute("select 1 from cultura where id_cultura=%s", (registro[0],)).fetchone()
    assert db.execute("select count(*) from variedade join cultura on id_cultura=fk_cultura_id_cultura where cultura.nome='Alface'").fetchone()[0] == 3
    browser.close()

