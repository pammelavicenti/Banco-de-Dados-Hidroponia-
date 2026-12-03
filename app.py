"""HidroponIA — cadastro de culturas."""
import os
import secrets

import psycopg
from dotenv import load_dotenv
from flask import Flask, flash, redirect, render_template, request, session, url_for
from psycopg.rows import dict_row

load_dotenv(interpolate=False)
app = Flask(__name__)
app.config.update(SECRET_KEY=os.getenv("SECRET_KEY") or secrets.token_hex(32),
                  SESSION_COOKIE_SAMESITE="Lax", MAX_CONTENT_LENGTH=32768)


def conectar():
    uri = os.getenv("DATABASE_URL")
    if not uri:
        raise psycopg.OperationalError()
    return psycopg.connect(uri, row_factory=dict_row, connect_timeout=6)


@app.get("/")
def listar():
    session.setdefault("token", secrets.token_hex(24))
    try:
        with conectar() as banco:
            culturas = banco.execute("""
                SELECT c.id_cultura, c.nome, c.descricao, count(v.id_variedade) AS variedades
                FROM cultura c LEFT JOIN variedade v ON v.fk_cultura_id_cultura = c.id_cultura
                GROUP BY c.id_cultura ORDER BY lower(c.nome), c.id_cultura
            """).fetchall()
    except (psycopg.Error, ValueError):
        return render_template("index.html", indisponivel=True, culturas=[]), 503
    return render_template("index.html", culturas=culturas)


def alterar(banco, acao, codigo):
    if acao == "excluir":
        if request.form.get("confirmar") != "sim":
            return "Confirme a exclusão antes de continuar."
        resultado = banco.execute("DELETE FROM cultura WHERE id_cultura = %s", (codigo,))
        return "Cultura excluída." if resultado.rowcount else "Cultura não encontrada."

    nome = request.form.get("nome", "").strip()
    descricao = request.form.get("descricao", "").replace("\r\n", "\n").strip()
    if not 1 <= len(nome) <= 50 or "\x00" in nome:
        return "Informe um nome válido de 1 a 50 caracteres."
    if len(descricao) > 250 or "\x00" in descricao:
        return "Informe uma descrição válida de até 250 caracteres."
    if acao == "nova":
        banco.execute("INSERT INTO cultura (nome, descricao) VALUES (%s, %s)",
                      (nome, descricao or None))
        return "Cultura cadastrada."
    resultado = banco.execute("UPDATE cultura SET nome=%s, descricao=%s WHERE id_cultura=%s",
                              (nome, descricao or None, codigo))
    return "Cultura atualizada." if resultado.rowcount else "Cultura não encontrada."


@app.post("/culturas", defaults={"acao": "nova", "codigo": None})
@app.post("/culturas/<int:codigo>/<any(editar,excluir):acao>")
def gravar(acao, codigo):
    if not session.get("token") or request.form.get("token") != session["token"]:
        flash("Sessão expirada. Tente novamente.", "erro")
    else:
        try:
            with conectar() as banco:
                mensagem = alterar(banco, acao, codigo)
            flash(mensagem, "ok" if mensagem.startswith("Cultura ") and "não" not in mensagem else "erro")
        except (psycopg.errors.ForeignKeyViolation, psycopg.errors.RestrictViolation):
            flash("Exclusão bloqueada. Há variedades cadastradas para esta cultura.", "erro")
        except psycopg.IntegrityError:
            flash("O banco recusou a alteração. Confira os dados e os vínculos.", "erro")
        except (psycopg.Error, ValueError, OverflowError):
            flash("Não foi possível salvar. Confira a conexão e tente novamente.", "erro")
    return redirect(url_for("listar"), code=303)


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=False)

