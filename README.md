# HidroponIA

Aplicação acadêmica em português para gerenciar culturas. A tela lista ID, nome, descrição e quantidade de variedades, busca por nome e permite cadastrar, editar e excluir com confirmação. O nome é obrigatório (até 50 caracteres) e a descrição é opcional (até 250). Requer JavaScript. O servidor de desenvolvimento atende somente na máquina local.

## Executar no Windows

O projeto precisa de Python e de um banco PostgreSQL. Para a demonstração do trabalho, o aplicativo e o DBeaver foram conectados ao mesmo serviço Aiven. Cada pessoa que executar o programa deve configurar sua própria conexão de forma privada.

### Preparar o projeto no Windows

Instale Python 3.11 ou superior e baixe o projeto pelo botão **Code → Download ZIP** no GitHub. Extraia o arquivo, abra a pasta extraída no Explorador de Arquivos, digite `powershell` na barra de endereço e aperte Enter. Execute os comandos abaixo. A cópia do exemplo só acontece se ainda não houver arquivo de configuração.

~~~powershell
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
if (!(Test-Path .env)) { Copy-Item .env.example .env }
notepad .env
~~~

No Bloco de Notas aberto pelo último comando, substitua a linha de exemplo por `DATABASE_URL=` seguido da URI do seu PostgreSQL e salve. Use um banco próprio ou uma conexão fornecida de forma privada. O arquivo `.env.example` contém dados fictícios, então precisa ser configurado para funcionar.

Prepare o banco conforme a seção “Ordem dos scripts”. Se ele já contiver as tabelas e os dados do trabalho, não execute a carga novamente. Em seguida rode `.\.venv\Scripts\python.exe app.py` e abra http://127.0.0.1:5000/. Reinicie o Flask após mudar o arquivo. Uma DATABASE_URL definida no ambiente tem precedência sobre o arquivo. O app não cria tabelas nem recarrega dados ao iniciar.

## Aiven e DBeaver

1. No console do Aiven, abra o serviço PostgreSQL e localize os dados de conexão em Overview. Guarde em local privado a configuração local se quiser voltar à demonstração depois. Em .env, defina DATABASE_URL com a Service URI completa do banco escolhido. Preserve a codificação da senha na URI. Nunca publique o arquivo, a URI ou capturas com credenciais.
2. Use o modo TLS indicado pelo serviço. O padrão `sslmode=require` cifra o tráfego. Para validar também a autoridade e o nome do servidor, baixe o certificado CA do serviço e use, por exemplo, `?sslmode=verify-full&sslrootcert=C:/certificados/ca.pem` no lugar do parâmetro anterior. Use o hostname fornecido. Veja a [documentação de conexão e TLS do Aiven](https://aiven.io/docs/products/postgresql/howto/list-code-samples).
3. No DBeaver, selecione Banco de dados → Nova conexão → PostgreSQL. Copie host, porta, banco, usuário e senha do mesmo serviço. Na aba SSL, habilite SSL e selecione o mesmo modo. Para verify-full, indique o arquivo da CA em certificado raiz. Teste e conclua. Selecione a conexão e abra um editor SQL no esquema public.
4. Execute `SELECT current_database();` e compare com o banco da URI. Confira também host, porta e esquema, pois serviços distintos podem ter o mesmo nome de banco. Para consultar pelo lado do aplicativo, na pasta do projeto use o comando abaixo.

~~~powershell
.\.venv\Scripts\python.exe -c "from app import conectar; b=conectar(); print(b.execute('SELECT current_database(), current_schema()').fetchone()); b.close()"
~~~

### Ordem dos scripts

Abra cada arquivo no editor da conexão correta. Use **Executar script SQL** (Alt+X), aguarde o fim e interrompa em caso de erro. Execute ROLLBACK se a transação ficar abortada. Use uma conta proprietária das tabelas para os ajustes.

* Primeiro rode as três primeiras instruções de [00_conferencia.sql](sql/00_conferencia.sql). Em base existente, rode também as últimas. Compare colunas, chaves e ações de exclusão com o modelo. Faça backup antes de alterar uma base usada e reserve uma janela sem gravações para o ajuste.
* **Banco vazio** — execute [01_esquema.sql](sql/01_esquema.sql), [02_carga.sql](sql/02_carga.sql) e [03_ajuste.sql](sql/03_ajuste.sql), nessa ordem. Não use a aplicação entre esses passos. A carga usa IDs explícitos. O terceiro script cria a identidade de Cultura quando necessário e avança a sequência sem reduzi-la.
* **Banco já carregado com o esquema do ZIP** — execute somente 03, mesmo que já tenha aplicado o antigo 03_crud_cultura. Não repita a carga. O ajuste não apaga registros nem recria tabelas. Ele substitui cascatas nos cinco vínculos esperados e instala as verificações de etapas. Não corrige inconsistências antigas nem acrescenta todos os CHECK e NOT NULL do novo 01. Se faltarem vínculos, houver colunas diferentes ou carga parcial, compare com 01 e faça uma migração específica antes de usar o CRUD.
* Por fim rode 00 inteiro e [04_consultas.sql](sql/04_consultas.sql). Espere cinco vínculos RESTRICT, identidade em id_cultura e nenhum ciclo sem etapa na carga nova. As oito consultas cobrem unidades ativas ou livres, ciclos por período, etapas, contagem de ocorrências, produção, situação por variedade, histórico e percentual colhido.

## Demonstração

1. Mostre Alface na tela e rode as consultas abaixo no DBeaver. Confira Crespa, Americana e Lollo Rossa.
2. Clique em Nova cultura, informe um nome de teste que ainda não exista e cadastre. Se Rúcula já estiver cadastrada, use outro nome. Anote o ID retornado na lista. Lacunas entre IDs são normais.
3. Edite a descrição para “Folhas de sabor levemente picante.”, salve e recarregue. Execute novamente o SELECT de Cultura no DBeaver para mostrar a persistência.
4. Exclua a cultura de teste criada no passo 2 e confirme. Tente excluir Alface. Mostre a mensagem de bloqueio e repita as consultas para comprovar que Alface e as três variedades permanecem. Registre capturas sem dados da conexão.

~~~sql
SELECT current_database();
SELECT id_cultura, nome, descricao FROM Cultura ORDER BY id_cultura;
SELECT id_variedade, nome, fk_Cultura_id_cultura FROM Variedade ORDER BY id_variedade;
~~~

## Modelagem no brModelo

Os dois desenhos do relatório coincidem nas seis entidades e nas cinco relações. Os rótulos abaixo indicam quantos registros da entidade daquela ponta correspondem a um registro da outra ponta. O arquivo nativo ainda precisa ser salvo no editor.

1. Crie um modelo conceitual. Com a ferramenta Entidade, coloque Cultura no alto à esquerda, Variedade à direita, Unidade_Hidroponica no meio à esquerda, Ciclo_Cultivo ao centro e Etapa_Ciclo e Ocorrencia na base. Adicione os atributos de cada tabela de 01, exceto as colunas fk_. Marque cada id próprio como atributo identificador. Deixe data_colheita, quantidade_colhida e massa_colhida_kg em Ciclo_Cultivo.
2. Insira os relacionamentos, conecte cada losango às duas entidades e ajuste as cardinalidades nas propriedades de cada ligação conforme a tabela. Salve o conceitual pelo menu Arquivo → Salvar como.

| Primeira ponta | Relação | Segunda ponta | FK na segunda tabela |
|---|---|---|---|
| Cultura (1,1) | possui | Variedade (0,n) | fk_Cultura_id_cultura |
| Variedade (1,1) | cultivada em | Ciclo_Cultivo (0,n) | fk_Variedade_id_variedade |
| Unidade_Hidroponica (1,1) | recebe | Ciclo_Cultivo (0,n) | fk_Unidade_Hidroponica_id_unidade |
| Ciclo_Cultivo (1,1) | possui | Etapa_Ciclo (1,n) | fk_Ciclo_Cultivo_id_ciclo |
| Ciclo_Cultivo (1,1) | apresenta | Ocorrencia (0,n) | fk_Ciclo_Cultivo_id_ciclo |

3. Gere o modelo lógico a partir do conceitual. Confira as seis PK INTEGER e as cinco FK INTEGER obrigatórias da tabela acima. Ajuste nomes, tamanhos e nulabilidade segundo 01. Amplie as caixas para exibir os nomes completos que ficaram cortados no relatório. Salve o lógico separadamente no formato nativo e exporte ambos como imagens para o relatório. Ao gerar SQL, confira RESTRICT e mantenha os complementos dos scripts revisados.

### Cobertura das regras no banco novo

* RN01 e RN02 usam FKs obrigatórias. RN03 usa índice único parcial. RN04 valida inteiros positivos, mas ainda exige comparar quantidade e capacidade entre tabelas.
* RN05 e RN06 validam situação e datas. RN07 e a última parte de RN15 usam gatilhos adiados até o COMMIT. Insira um ciclo e sua primeira etapa na mesma transação. As cinco FKs RESTRICT impedem apagar pais com dependentes, inclusive quando se exclui diretamente via SQL.
* RN08 valida a ordem das datas da etapa. RN09 exige ciclo, data e hora, tipo e descrição. Faltam validar os períodos de etapas e ocorrências contra o ciclo e impedir etapas abertas em ciclos finalizados.
* RN10 a RN13 usam colheita única no ciclo, datas e quantidades coerentes, massa opcional DECIMAL(10,3) e campos nulos sem colheita. RN14 ainda exige implementar a verificação do motivo de encerramento ou cancelamento sem colheita.
* A interface cobre RF01 e a parte de RF12 relativa a culturas. Demais cadastros, sensores e agentes não fazem parte da interface entregue.

## Testes e evidências locais

Windows, Python 3.13, Flask, Chrome e PostgreSQL 19 local. As oito consultas retornaram respectivamente 3, 3, 3, 6, 2, 3, 2 e 3 linhas. A migração foi aplicada duas vezes em esquema isolado do ZIP com ID 85 inserido para teste e gerou 86. Foram conferidos os bloqueios de pais com dependentes, remoção e transferência da última etapa, campos inválidos, IDs inexistentes, falta de confirmação e indisponibilidade simulada. A conexão independente por Psycopg confirmou a descrição após recarregar, a remoção de Rúcula e as três variedades de Alface. Veja [edição no Chrome](evidencias/edicao.png) e [bloqueio em tela estreita](evidencias/bloqueio.png). Na demonstração com o Aiven, uma Rúcula cadastrada pelo aplicativo foi consultada no editor do Aiven e no DBeaver. A proteção da última etapa também foi testada no Aiven em uma transação revertida. As imagens vinculadas acima são dos testes locais.

Para repetir, use exclusivamente uma base local de testes com a carga inicial, sem Rúcula, com Flask na porta 5000 conectado à mesma base e Chrome instalado. O teste do navegador grava e exclui dados. O teste da migração antiga só roda quando o ZIP original estiver extraído em .work/hidroponia-aiven.

~~~powershell
.\.venv\Scripts\python.exe -m tests.integracao
.\.venv\Scripts\python.exe -m pip install playwright
.\.venv\Scripts\python.exe tests/navegador.py
~~~

## Programa com acesso ao banco de dados

O HidroponIA permite cadastrar, consultar, editar e excluir culturas por uma interface web desenvolvida em Python com Flask, Jinja, HTML, CSS e JavaScript. O programa usa Psycopg para executar consultas parametrizadas e transações no PostgreSQL. A tela apresenta o nome, a descrição e a quantidade de variedades de cada cultura. Ao tentar excluir uma cultura com variedades vinculadas, o PostgreSQL preserva os registros e o sistema informa o motivo do bloqueio. A implementação atende ao RF01, à exclusão de culturas prevista no RF12 e à proteção do vínculo entre cultura e variedade definida na RN15.

**Repositório GitHub** — https://github.com/pammelavicenti/Banco-de-Dados-Hidroponia-
