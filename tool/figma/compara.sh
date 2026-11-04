#!/bin/bash
# uso: compara.sh figma.png app.png saida [altura_em_402]
# Compara os dois na largura 402 (altura padrão 874). Para comparar a cor, os DOIS devem ser prints do mesmo navegador.
F="$1"; A="$2"; O="$3"; H="${4:-874}"
L="[0]scale=402:$H,format=gbrp[a];[1]scale=402:$H,format=gbrp[b]"
ffmpeg -v info -y -i "$A" -i "$F" -lavfi "$L;[a][b]ssim" -f null - 2>&1 | grep -o "All:[0-9.]*"
ffmpeg -v error -y -i "$A" -i "$F" -lavfi "$L;[a][b]blend=all_mode=difference,eq=contrast=4" "${O}_diff.png"
ffmpeg -v error -y -i "$F" -i "$A" -i "${O}_diff.png" -lavfi "[0]scale=402:$H[f];[1]scale=402:$H[a];[2]scale=402:$H[d];[f][a][d]hstack=3" "${O}_lado.png"
echo "ok: ${O}_lado.png"
