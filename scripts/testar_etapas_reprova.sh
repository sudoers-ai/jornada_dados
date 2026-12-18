#!/usr/bin/env bash
# ==========================================================================
# testar_etapas_reprova.sh - (prova publica) num checkout limpo, sem nada
# feito, cada etapa da trilha TEM de reprovar. Roda scripts/conferir.sh para
# as etapas 1..7 e falha se alguma passar (nada foi feito -> nada pode passar).
# A etapa 0 (ambiente) nao entra: ela passa so por o ambiente estar no ar.
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.."
falhou=0
for e in 1 2 3 4 5 6 7; do
  if bash scripts/conferir.sh "$e" >/dev/null 2>&1; then
    echo "  X etapa $e PASSOU num checkout limpo (devia reprovar)"
    falhou=1
  else
    echo "  ok etapa $e reprova sem nada feito"
  fi
done
[ "$falhou" = 0 ] || { echo "  prova publica: uma etapa passou sem trabalho."; exit 1; }
echo "  prova publica: todas as etapas reprovam sem trabalho (esperado)."
