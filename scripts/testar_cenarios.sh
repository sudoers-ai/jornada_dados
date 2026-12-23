#!/usr/bin/env bash
# ==========================================================================
# (manutencao) testa os chamados do dia a dia, do jeito que o aluno faria:
#
#   make testar-cenarios            abre, reprova, pede as 3 dicas e desfaz cada chamado
#   make testar-cenarios s=PASTA    e tambem roda PASTA/<c>.sh (a solucao) e confere que passa
#
# As solucoes NAO ficam neste repositorio, que e publico. O estado do aluno
# (.cenarios/, chamados/ e dbt_project/models/*/chamados/) e guardado antes e
# devolvido no fim. Como mexe no que e do aluno, so roda com CI=true ou SIM=1
# (scripts/guarda_prova.sh). O j1 pede a
# etapa 3 feita (o conector postgres-connector-pessoas rodando); p1 a p3 pedem
# a etapa 4 (o dbt instalado e as camadas bronze, silver e gold no catalogo).
# Os chamados do Pleno rodam a carga do dbt na conferencia: o teste leva uns 9
# minutos (uns 16 com as solucoes).
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.."
S="${1:-}"
if [ -n "$S" ]; then   # pasta de solucoes que nao existe: para aqui, nao diz "testados"
  S=$(cd "$S" 2>/dev/null && pwd) || { echo "  ❌ A pasta de soluções não existe: $1"; exit 1; }
fi
bash scripts/guarda_prova.sh || exit 1   # abaixo ele esvazia .cenarios/ e chamados/: so com CI=true ou SIM=1
guarda=$(mktemp -d)
for x in .cenarios chamados; do [ -e "$x" ] && cp -a "$x" "$guarda/"; done
for d in dbt_project/models/*/chamados; do   # os modelos dos chamados do Pleno
  [ -d "$d" ] && mkdir -p "$guarda/$(dirname "$d")" && cp -a "$d" "$guarda/$(dirname "$d")/"
done
falhas=0
fal() { echo "  ❌ $*"; falhas=$((falhas + 1)); }
ultima() { sed 's/\x1b\[[0-9;]*m//g' | grep -v '^make' | grep -v '^\s*$' | tail -1; }

bash scripts/cenario.sh abrir 0 >/dev/null
for c in ${CHAMADOS:-j1 j2 j3 p1 p2 p3 s1 s2 s3}; do   # CHAMADOS="j2 j3" testa so esses
  [ -d "cenarios/$c" ] || continue
  for f in chamado.md dica1.md dica2.md dica3.md abrir.sh desfazer.sh conferir.sh; do
    [ -f "cenarios/$c/$f" ] || fal "$c: falta cenarios/$c/$f"
  done
  grep -q '^\*\*De:\*\*' "cenarios/$c/chamado.md" || fal "$c: o chamado.md não tem **De:**"
  bash scripts/cenario.sh conferir "$c" >/dev/null 2>&1 && fal "$c: a conferência passou com o chamado fechado"
  if ! saida=$(bash scripts/cenario.sh abrir "$c" 2>&1); then fal "$c: não abriu: $(echo "$saida" | ultima)"; continue; fi
  if saida=$(bash scripts/cenario.sh conferir "$c" 2>&1); then fal "$c: a conferência passou sem resolver"
  else echo "  ✅ $c reprova o problema: $(echo "$saida" | ultima)"; fi
  for n in 1 2 3; do bash scripts/cenario.sh dica "$c" >/dev/null || fal "$c: make dica falhou na dica $n"; done
  if [ -n "$S" ]; then
    if [ ! -f "$S/$c.sh" ]; then fal "$c: sem solução em $S/$c.sh"; continue; fi
    ( . "$S/$c.sh" )
    if saida=$(bash scripts/cenario.sh conferir "$c" 2>&1); then echo "  ✅ $c aprova a solução"
    else fal "$c: a solução não passou: $(echo "$saida" | ultima)"; fi
    [ -f "$S/$c.limpar.sh" ] && ( . "$S/$c.limpar.sh" )   # o que a solucao deixou e impediria reabrir
  fi
done
bash scripts/cenario.sh abrir 0 >/dev/null
ls .cenarios/*.aberto >/dev/null 2>&1 && fal "o make cenario c=0 do fim não desfez tudo"

rm -rf .cenarios chamados
cp -a "$guarda/." . 2>/dev/null
rm -rf "$guarda"
echo
if [ "$falhas" -gt 0 ]; then echo "❌ $falhas problema(s) nos chamados."; exit 1; fi
echo "✅ chamados testados${S:+ com as soluções}."
