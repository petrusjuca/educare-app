# Sons de interface do Educare, sintetizados (sem direitos autorais).
import math, wave, struct, sys
SR = 44100
def nota(f, ini, queda, vol=1.0):
    # seno com ataque de ~3 ms e queda exponencial; leve 2ª harmônica (som de "sininho")
    return lambda t: 0 if t < ini else vol * min(1, (t-ini)*300) * math.exp(-(t-ini)*queda) * (
        math.sin(2*math.pi*f*(t-ini)) + 0.25*math.sin(4*math.pi*f*(t-ini)))
def grava(nome, dur, partes, ganho):
    amostras = [sum(p(i/SR) for p in partes) for i in range(int(SR*dur))]
    pico = max(abs(a) for a in amostras) or 1
    with wave.open(nome, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b''.join(struct.pack('<h', int(32767*ganho*a/pico)) for a in amostras))
# toque: "pop" curtinho (frequência cai rápido)
pop = lambda t: math.sin(2*math.pi*(600*t + 900*(1-math.exp(-t*40))/40)) * min(1, t*400) * math.exp(-t*45)
grava('toque.wav', 0.12, [pop], 0.5)
grava('acerto.wav', 0.8, [nota(1046.5, 0, 9), nota(1318.5, 0.09, 8), nota(1568, 0.18, 6)], 0.6)
# erro: duas notas descendo, suaves (sem buzina — é criança)
grava('erro.wav', 0.6, [nota(392, 0, 9), nota(311.1, 0.15, 7)], 0.55)
grava('parabens.wav', 1.4, [nota(523.3, 0, 7), nota(659.3, 0.11, 7), nota(784, 0.22, 7),
                            nota(1046.5, 0.33, 4), nota(2093, 0.33, 6, 0.4), nota(2637, 0.45, 7, 0.3)], 0.6)
