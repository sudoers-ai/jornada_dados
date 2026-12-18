#!/usr/bin/env bash
# ==========================================================================
# guarda_prova.sh - (manutencao) as provas deste repositorio mexem no que e
# seu. So rodam com CI=true (a prova do GitHub) ou SIM=1. Sem isso, explica
# o que seria apagado e sai com erro, sem apagar nada.
# ==========================================================================
if [ "${CI:-}" = "true" ] || [ "${SIM:-}" = "1" ]; then exit 0; fi
echo ""
echo "  Esta prova abre e desfaz os chamados no seu ambiente: esvazia chamados/ e .cenarios/ e roda DROP e DELETE nos bancos."
echo "  Nada foi apagado. Para rodar mesmo assim, repita o comando com SIM=1."
echo ""
exit 1
