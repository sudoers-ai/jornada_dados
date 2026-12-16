**Dica 2: o que está errado.** O pedido guarda o geohash com 4 letras (`6gyc`), e a tabela
de mapas usa só as 3 primeiras (`6gy`), que cobrem uma região maior. A view junta pelo geohash
inteiro: nada casa, e todo pedido cai no `??`.
