**Dica 1: onde olhar.** Baixe o começo do arquivo e olhe a primeira linha:
`docker exec minio sh -c 'mc alias set c http://localhost:9000 sudoers123 sudoers1234 >/dev/null; mc cat c/parceiro/pedidos/pedidos_2025-01.csv | head -3'`.
Que caractere separa as colunas? E os acentos, aparecem certos no seu terminal?
