# ==========================================================================
# Jornada Engenharia de Dados (Liga Sudoers) - atalhos
#
#   make ajuda      lista tudo
#
# Nada aqui e obrigatorio: os roteiros continuam usando `docker compose` e
# `docker exec`. O Makefile poupa digitacao e responde a duas perguntas:
# "onde eu parei?" (make status) e "fiz certo?" (make conferir e=N).
# ==========================================================================
.DEFAULT_GOAL := ajuda
SHELL := /bin/bash
DC    := docker compose

# ---------------------------------------------------------- familia + momento
# Pecas comuns da Jornada (imagens da familia 2027.1 e momento da Liga): os
# alvos instalar, atualizar, restaurar-momento e conferir-momento vem do
# liga.mk. O banco carregado pelo momento e o PostgreSQL transacional, com o
# OLTP no schema public e o universo inteiro no schema liga.
LIGA_SERVICO_BANCO := postgres-oltp
LIGA_VOLUME_BANCO  := postgres_oltp_data_pg16
LIGA_DB_USER       := sudoers
LIGA_DB_NAME       := liga_sudoers
LIGA_CMD_MOMENTO   := $(DC) exec -T postgres-oltp psql -tAqX -U sudoers -d liga_sudoers -c "SELECT nome FROM liga.momento LIMIT 1"
# Acompanha o LIGA_CMD_MOMENTO: sai 0 se o banco responde (mesmo sem a tabela liga.momento),
# para o conferir-momento dizer "Sua base e de antes do momento" em vez de "banco fora do ar".
LIGA_CMD_BANCO_RESPONDE := $(DC) exec -T postgres-oltp psql -tAqX -U sudoers -d liga_sudoers -c "SELECT 1" >/dev/null 2>&1
LIGA_CMD_CONFERIR  := bash scripts/conferir_momento.sh
include liga.mk

# os containers que gravam em pasta montada rodam com o seu usuario
export UID := $(shell id -u)
export GID := $(shell id -g)

.PHONY: ajuda verificar instalar subir parar derruba limpar status conferir logs cenario dica cenarios sql spark-sql dbt \
        testar-cenarios testar-docs testar-sem-solucao testar-com-solucao guarda-prova solucoes-existem trilha-existe

ajuda:  ## mostra esta ajuda
	@echo ""
	@echo "  Jornada Engenharia de Dados - Liga Sudoers"
	@echo "  ---------------------------------------------------------------"
	@grep -hE '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
	  | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[1m%-10s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "  Etapas do make conferir: 0 ambiente, 1 quickstart, 2 delta_lake,"
	@echo "  3 debezium, 4 dbt, 5 airflow, 6 formatos, 7 plataforma"
	@echo "  Chamados do dia a dia (depois da trilha): make cenarios"
	@echo ""

verificar:   ## confere Docker, portas e memoria ANTES de subir
	@bash scripts/verificar.sh

subir: .liga.lock liga-aviso ## sobe os servicos em segundo plano (retoma de onde parou)
	$(DC) up -d --remove-orphans
	@echo ""
	@echo "  Servicos subindo. Debezium e Airflow levam cerca de 1 minuto."
	@echo "  Veja onde voce parou com: make status"
	@echo ""

parar:       ## para os servicos (MANTEM os dados dos volumes)
	$(DC) stop

# Nos outros repositorios da Jornada o `derruba` e um `docker compose down`. Aqui nao:
# o down apagaria o catalogo do Spark, o dbt instalado e os conectores do aluno.
derruba: parar  ## o mesmo que make parar (MANTEM tudo)

limpar:      ## para tudo e APAGA os dados (recomeca do zero)
	@SIM=$(SIM) bash scripts/limpar.sh

status:      ## mostra os servicos e o que ja foi feito em cada etapa
	@bash scripts/status.sh

conferir:    ## confere uma etapa (make conferir e=2) ou um chamado (make conferir c=j1)
	@if [ -n "$(c)" ]; then bash scripts/cenario.sh conferir "$(c)"; \
	 elif [ -n "$(e)" ]; then bash scripts/conferir.sh "$(e)"; \
	 else echo "uso: make conferir e=0   (a etapa: 0 ambiente, 1 quickstart, 2 delta_lake, 3 debezium, 4 dbt, 5 airflow, 6 formatos, 7 plataforma)"; \
	      echo "     make conferir c=j1  (um chamado do dia a dia: make cenarios lista todos)"; exit 1; fi

logs:        ## mostra o log de um servico (make logs s=debezium)
	@test -n "$(s)" || (echo "uso: make logs s=debezium   (postgres_oltp, postgres_olap, minio, spark, kafka, debezium, airflow)" && exit 1)
	@docker logs --tail 80 $(s)

# ---------------------------------------------------------- chamados do dia a dia
cenario:     ## abre um chamado do dia a dia (make cenario c=j1); c=0 desfaz os abertos
	@test -n "$(c)" || (echo "uso: make cenario c=j1   (c=0 desfaz os abertos; a lista: make cenarios)" && exit 1)
	@bash scripts/cenario.sh abrir "$(c)"

dica:        ## a proxima dica de um chamado (make dica c=j1)
	@test -n "$(c)" || (echo "uso: make dica c=j1" && exit 1)
	@bash scripts/cenario.sh dica "$(c)"

cenarios:    ## os chamados do dia a dia: abertos, resolvidos e as dicas vistas
	@bash scripts/cenario.sh listar

sql:         ## roda um arquivo .sql no DW, o postgres_olap (make sql f=chamados/j3.sql)
	@test -n "$(f)" || (echo "uso: make sql f=caminho/do/arquivo.sql" && exit 1)
	@docker exec -i -e PGOPTIONS=--client-min-messages=warning postgres_olap psql -X -v ON_ERROR_STOP=1 -U sudoers -d liga_sudoers_dw < $(f)

spark-sql:   ## roda um arquivo .sql no spark-sql (make spark-sql f=chamados/j2.sql)
	@test -n "$(f)" || (echo "uso: make spark-sql f=caminho/do/arquivo.sql" && exit 1)
	@docker exec -i spark bash -c 'cat > /tmp/arquivo.sql && spark-sql -S -f /tmp/arquivo.sql 2>/tmp/spark-sql.log || { tail -5 /tmp/spark-sql.log; exit 1; }' < $(f) \
	  && echo "spark-sql: $(f) rodou sem erro"

dbt:         ## roda o dbt como a DAG dbt_run_dag: bronze, silver e gold (make dbt m=gold, so uma camada)
	@bash scripts/dbt.sh $(m)

testar-cenarios: ## (manutencao) abre, reprova e desfaz cada chamado; s=PASTA testa tambem as solucoes
	@bash scripts/testar_cenarios.sh $(s)


# ---- atualizar: recusa com chamado aberto (.cenarios/<c>.aberto) ----
# A receita e a do liga.mk, que procura o estado em .cenarios.json; aqui o estado dos
# chamados fica em .cenarios/ (um arquivo <c>.aberto por chamado, escrito por
# scripts/cenario.sh), e este pre-requisito confere isso antes dela.
atualizar: guarda-chamados
.PHONY: guarda-chamados
guarda-chamados:
	@if ls .cenarios/*.aberto >/dev/null 2>&1; then \
	  echo "  Feche o chamado antes: make cenario c=0"; exit 1; \
	fi

# -------------------------------------------------------- provas (publico/privado)
# Guarda: as provas abaixo mexem no que e do aluno (chamados/, .cenarios/, tabelas
# dos bancos). So rodam com CI=true (o GitHub ja define) ou SIM=1; sem isso o
# scripts/guarda_prova.sh explica e sai com erro sem apagar nada.
guarda-prova:
	@SIM='$(SIM)' bash scripts/guarda_prova.sh

# A pasta das solucoes tem de existir: antes, uma pasta errada saia 0 sem testar nada.
solucoes-existem:
	@test -n "$(SOLUCOES)" || { echo "uso: make testar-com-solucao SOLUCOES=<pasta das solucoes>"; exit 1; }
	@test -d "$(SOLUCOES)" || { echo "  A pasta de soluções não existe: $(SOLUCOES)"; echo "  Use: make testar-com-solucao SOLUCOES=<pasta das solucoes>"; exit 1; }

testar-docs: ## (manutencao) sentinela da familia de imagens e das secoes de video
	@python3 checar_familia.py
	@bash scripts/testar_guardas.sh
	@$(MAKE) --no-print-directory conferir-videos

# Os chamados que abrem sem a trilha feita: so eles entram na prova publica.
CHAMADOS_SEM_TRILHA := j2 j3 s3

trilha-existe:
	@test -f "$(SOLUCOES)/trilha/aplicar.sh" || { echo "  Falta o trilha/aplicar.sh na pasta de soluções: $(SOLUCOES)"; exit 1; }

testar-sem-solucao: guarda-prova subir ## (prova publica) etapas reprovam sem nada feito + chamados que abrem sem a trilha + docs
	@echo "  aguardando os servicos ficarem prontos..."
	@bash scripts/esperar.sh
	@bash scripts/testar_etapas_reprova.sh
	@CHAMADOS="$(CHAMADOS_SEM_TRILHA)" bash scripts/testar_cenarios.sh
	@$(MAKE) --no-print-directory testar-docs

testar-com-solucao: guarda-prova solucoes-existem trilha-existe subir ## (prova privada) com a pasta privada: as solucoes aprovam (SOLUCOES=<pasta>)
	@bash "$(SOLUCOES)/trilha/aplicar.sh" "$(CURDIR)"
	@bash scripts/testar_cenarios.sh "$(SOLUCOES)"

# ---- restaurar-momento: o Airflow reinicia no fim ----
# Sobrescreve o alvo do liga.mk (copia fiel, que nao se edita). O banco de
# metadados do Airflow mora no volume do PostgreSQL transacional: ao recriar o
# volume, o Airflow ficaria ligado a um banco que nao existe mais. Por isso o
# banco e esperado de pe e o Airflow reinicia depois.
# O volume "momento" tambem sai: o Docker so o preenche quando esta vazio, e com
# o antigo nele um momento novo nao chega ao banco, que entao nao sobe.
restaurar-momento: liga-env ## recarrega o momento (APAGA o banco; SIM=1 pula a confirmacao)
	@if [ "$(SIM)" != "1" ]; then \
	  echo "  Isto APAGA o banco e recarrega o momento $(MOMENTO)."; \
	  printf "  Para confirmar, digite SIM: "; read r; \
	  [ "$$r" = "SIM" ] || { echo "  Cancelado."; exit 1; }; \
	fi
	@$(DC) rm -sfv $(LIGA_SERVICO_BANCO) liga-dados >/dev/null 2>&1 || true
	@proj='$(LIGA_PROJETO)'; proj=$${proj:-$$(basename "$$PWD")}; \
	 docker volume rm -f "$${proj}_$(LIGA_VOLUME_BANCO)" "$${proj}_momento" >/dev/null
	@$(DC) up -d $(LIGA_SERVICO_BANCO)
	@echo "  Momento $(MOMENTO) sera recarregado na subida do banco; aguardando..."
	@n=0; until $(DC) exec -T $(LIGA_SERVICO_BANCO) pg_isready -q -h 127.0.0.1 -U $(LIGA_DB_USER) -d $(LIGA_DB_NAME); do \
	  n=$$((n+1)); \
	  [ $$n -le 90 ] || { echo "  O banco nao subiu em 3 minutos: veja make logs s=postgres_oltp"; exit 1; }; \
	  sleep 2; \
	done
	@if [ -n "$$($(DC) ps -aq airflow)" ]; then \
	  echo "  Reiniciando o Airflow (o banco dele mora neste volume)..."; \
	  $(DC) restart airflow || exit 1; \
	fi
	@echo "  Pronto."
