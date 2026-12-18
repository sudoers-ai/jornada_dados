**Dica 2: o que está errado.** Três coisas enganam. A ordem das pastas e dos arquivos: há
arquivo repetido, e um foi copiado para a pasta de outro dia. A coluna `atualizado_em`: parte
dos servidores do CRM grava no horário de Brasília, e não em UTC. E a exclusão (`op = 'd'`), que
vem com o `after` vazio e o `id` no `before`. Quem diz a ordem verdadeira é o próprio banco:
o `source.lsn`, a posição da alteração no log de transações (WAL).
