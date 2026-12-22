# ❓ FAQ de Aula (Erros Comuns & Soluções Rápidas)

**1) “Não consigo acessar `http://localhost:9000`.”**

* Verifique se a stack está de pé: `docker compose ps`.
* Confirme se a porta 9000 não está em uso por outro serviço (pare o serviço conflitante).
* Rode `docker compose logs -f minio` para ver erros.

**2) “Criei os buckets, mas a AWS CLI não lista nada.”**

* Confira o **endpoint**: `--endpoint-url http://localhost:9000`.
* Use o **profile** correto: `--profile minio`.
* Refaça o `aws configure --profile minio` (Access/Secret ok?).

**3) “Debezium não captura alterações.”**

* Certifique-se que o Postgres está com `wal_level=logical` e demais configs ativadas (vide `debezium/01_enable_replication.sql`).
* Veja se o **conector** foi registrado e está `RUNNING` nos logs.
* Gere uma alteração **real** no banco transacional para testar.

**4) “Kafka sem eventos.”**

* Cheque se os tópicos foram criados.
* Veja se o Kafka está de pé: `docker compose ps -a`. Com a máquina carregada, ele pode cair na subida e volta sozinho em um ou dois minutos. Se continuar como `Exited`, rode `make subir`.
* Garanta que o Debezium está apontando para o Kafka correto.
* Revise variáveis de ambiente nos containers relacionados.

**5) “DBT falhando por perfil.”**

* Verifique `dbt_project/profiles.yml` e o path do profile local.
* Confirme permissões/credenciais do destino.
* A causa exata aparece na saída do `dbt run`. O log fica dentro do container `spark`: `docker exec spark cat /tmp/dbt_logs/dbt.log/dbt.log`.

**6) “Spark executa mas não vejo dados no refined.”**

* Valide primeiro **raw** e **trusted** (pipeline pode ter parado antes).
* Cheque contagens de linha e schemas intermediários.
* Logs do Spark indicam se houve erro silencioso no write.

**7) “Não acho os pedidos fora do padrão.”**

* Nenhuma tabela marca a fraude: você aplica a regra com SQL (geohash fora de SP/MG/RJ, ou dispositivo diferente do habitual do cliente).
* Compare com o dispositivo **mais usado** pelo cliente. Comparando só com o pedido anterior, a volta ao aparelho de sempre também aparece, e a conta sobe (na base carregada, de 3,5% para 5,0%).
* Na base que já vem carregada (`id_pedido` até 5000; filtre antes de achar o aparelho mais usado): pela localização, **0,9%** dos pedidos; pelo aparelho, **3,5%**; um ou outro, **4,4%**.
* Os pedidos do streaming são os de `id_pedido` acima de 5000. O gerador sorteia 5% deles para fugir do padrão, metade no aparelho e metade na localização: pela localização você acha perto de 2,5%. A regra do aparelho não serve ali: o streaming grava `Samsung` e `Iphone`, nomes que a base não usa, e quase todo pedido novo de cliente da base sai como diferente.

**8) “Containers reiniciam em loop.”**

* `docker compose logs -f <serviço>` e procure por: variável ausente, porta em uso, credencial inválida.
* Verifique dependências (ex.: serviço A sobe antes do B?).
* Pare tudo e suba novamente: `docker compose stop` → `docker compose up`.

**9) “Permissão negada no Docker (Linux).”**

* Adicione seu usuário ao grupo `docker`:
  `sudo usermod -aG docker $USER` (efetive logoff/login).
* Ou rode com `sudo`.

**10) “`make: command not found`.”**

* Falta instalar o `make`: `sudo apt install make` (no Windows, no terminal do **Ubuntu**, não no PowerShell).
* O passo a passo completo está em [windows.md](./windows.md) e [linux.md](./linux.md).

**11) “Minhas tabelas sumiram do `spark-sql`.”**

* O catálogo do Spark mora no disco do container `spark`. Ele sobrevive ao `make parar` / `docker compose stop`, mas é apagado quando o container é recriado (`docker compose down`).
* Os dados continuam no MinIO: rode de novo os `CREATE SCHEMA` e `CREATE TABLE` do roteiro. O `dbt` também precisa ser reinstalado no container, e os conectores do Debezium, recadastrados.
* Para encerrar a sessão sem perder o catálogo, use `make parar`. A tabela completa do que sobrevive está no [README](../README.md).

**12) “O `make subir` diz `port is already allocated`.”**

* Outro programa (ou outro projeto Docker) está usando uma das portas da trilha. A mensagem diz qual.
* As portas estão na lista de pré-requisitos do [README](../README.md). A 8080 (Airflow) e a 5432 (PostgreSQL) são as que mais colidem.
* Pare o programa que ocupa a porta e rode `make subir` de novo. O `make verificar` confere todas as portas de uma vez.

**13) “O `make conferir` avisa que há um `spark-sql` aberto.”**

* O catálogo do Spark aceita uma sessão por vez. Saia do `spark-sql` com `exit;` no outro terminal e rode o `make conferir` de novo.

**14) “O `make conferir` termina com `make: *** [...] Error 1`.”**

* Não é um erro novo. Essa linha aparece sempre que a conferência acha um ❌: é o `make` avisando que o comando não passou.
* O que importa são as linhas com ❌ acima dela: cada uma diz, entre parênteses, qual trecho do roteiro resolve.

**15) “Voltei depois de uns dias e não lembro onde parei.”**

* Rode `make subir` e, um minuto depois, `make status`. Ele mostra o que já está feito em cada etapa (✅) e o que falta (⬜), e a linha com ➡️ diz qual roteiro abrir.
* O passo a passo está no [README](../README.md), em *Onde eu parei? Fiz certo?*.

**16) “Qual a ordem recomendada para não quebrar?”**

1. Subir a stack.
2. MinIO e buckets.
3. Conferir a base histórica.
4. Spark: raw, trusted, refined e Delta.
5. CDC e Kafka.
6. Streaming.
7. dbt.
8. Airflow.

**17) “Quero recomeçar do zero.”**

* `make limpar` apaga os containers e os volumes **deste** repositório: mostra a lista antes e pede que você digite `APAGAR`. Depois, `make subir` recria a base histórica.
* Só quer encerrar a sessão? Use `make parar`: ele mantém tudo.
