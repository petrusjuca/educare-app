#!/bin/bash
# Compara cada tela pronta do app com o PNG do Figma, os DOIS vistos pelo mesmo Chrome (cores comparáveis).
# Pré-requisito: flutter build web --release; build/web servido em http://localhost:8086 (python3 -m http.server 8086 --directory build/web)
# Uso: tool/figma/comparar_todas.sh pasta_saida [NN NN ...]
set -u
OUT="$1"; shift; mkdir -p "$OUT"
APP=$(cd "$(dirname "$0")/../.." && pwd)
FIG=/Users/petrusjuca/Downloads/EDUCARE/pedagogia/design/telas_figma
CH="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
mkdir -p "$APP/build/web/figma" && cp "$FIG"/*.png "$APP/build/web/figma/"
[ -f "$APP/build/web/figma/ver.html" ] || printf '%s' '<!doctype html><html><head><meta charset="utf-8"><style>html,body{margin:0;padding:0}img{display:block;width:100vw;height:auto}</style></head><body><script>document.write("<img src=\""+new URLSearchParams(location.search).get("img")+"\">")</script></body></html>' > "$APP/build/web/figma/ver.html"
# NN arquivo altura_em_402
TELAS="01:01_abertura_olhos:874 02:02_ola_professor:874 03:03_login:874 04:04_area_professor_turmas:1620 05:05_turma1_engajamento_trilhas:1284 06:06_turma1_alunos:1284 07:07_aluno_pedro_graficos:1651 08:08_relatorio_individual:1446 09:09_trilha_vogais_mapa:1498 10:10_vogal1_conhecendo:874 11:11_vogal2_reconheca_controle:874 12:12_parabens:874 13:13_vogal3_descobrir:874 14:14_atencao_incorreta:874 15:15_vogal4_exercitar:874 17:17_vogal5_conferir:874 19:19_humor:874 20:20_palavras_reconheca_controle:874 21:21_palavras_S_P_:874 22:22_palavras_SAP_:874 23:23_palavras_SAPO:874 24:24_parabens_palavras:874"
for t in $TELAS; do
  IFS=: read NN ARQ H <<< "$t"
  if [ $# -gt 0 ] && [[ ! " $* " =~ " $NN " ]]; then continue; fi
  WH=$(( 500 * H / 402 ))
  "$CH" --headless=new --hide-scrollbars --window-size=500,$WH --force-device-scale-factor=2 --virtual-time-budget=30000 --screenshot="$OUT/app$NN.png" "http://localhost:8086/?tela=$NN&dev=0" 2>/dev/null
  "$CH" --headless=new --hide-scrollbars --window-size=500,$WH --force-device-scale-factor=2 --virtual-time-budget=5000 --screenshot="$OUT/fig$NN.png" "http://localhost:8086/figma/ver.html?img=$ARQ.png" 2>/dev/null
  NOTA=$(bash "$APP/tool/figma/compara.sh" "$OUT/fig$NN.png" "$OUT/app$NN.png" "$OUT/t$NN" "$H" | grep -o "All:[0-9.]*" | cut -d: -f2)
  echo "$NN $NOTA"
done | tee "$OUT/notas.txt"
