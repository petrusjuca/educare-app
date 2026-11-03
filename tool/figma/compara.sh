#!/bin/bash
# uso: compara.sh figma.png app.(png|jpg) saida_prefixo
# Redimensiona as duas para 402x874, mede SSIM (1.0 = idêntico) e gera imagem de diferença + lado a lado
F="$1"; A="$2"; O="$3"
ffmpeg -v error -y -i "$A" -i "$F" -lavfi "[0]scale=402:874,format=rgb24[a];[1]scale=402:874,format=rgb24[b];[a][b]ssim" -f null - 2>&1 | grep -o "All:[0-9.]*" || \
ffmpeg -v info -y -i "$A" -i "$F" -lavfi "[0]scale=402:874,format=rgb24[a];[1]scale=402:874,format=rgb24[b];[a][b]ssim" -f null - 2>&1 | grep -o "All:[0-9.]*"
ffmpeg -v error -y -i "$A" -i "$F" -lavfi "[0]scale=402:874,format=gbrp[a];[1]scale=402:874,format=gbrp[b];[a][b]blend=all_mode=difference,eq=contrast=4" "${O}_diff.png"
ffmpeg -v error -y -i "$F" -i "$A" -i "${O}_diff.png" -lavfi "[0]scale=402:874[f];[1]scale=402:874[a];[2]scale=402:874[d];[f][a][d]hstack=3" "${O}_lado.png"
echo "ok: ${O}_lado.png"
