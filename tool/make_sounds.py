"""효과음을 직접 합성한다. 실행: python tool/make_sounds.py"""
import math, random, struct, wave, os

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sounds')
random.seed(7)


def silence(sec):
    return [0.0] * int(SR * sec)


def add(buf, at, src, gain=1.0):
    i = int(at * SR)
    for k, v in enumerate(src):
        if i + k < len(buf):
            buf[i + k] += v * gain


def tone(freq, sec, decay, to=None, harmonics=(1,)):
    out, phase = [], 0.0
    n = int(SR * sec)
    for k in range(n):
        t = k / SR
        f = freq if to is None else freq * (to / freq) ** (k / n)
        phase += 2 * math.pi * f / SR
        v = sum(a * math.sin(phase * (h + 1)) for h, a in enumerate(harmonics))
        out.append(v * math.exp(-t * decay) * min(1, k / 60))
    return out


def noise(sec, decay, low, high, attack=.004):
    """low~high 사이만 남긴 잡음."""
    a, b = [1 - math.exp(-2 * math.pi * f / SR) for f in (high, low)]
    x = y = 0.0
    out = []
    for k in range(int(SR * sec)):
        t = k / SR
        x += a * (random.uniform(-1, 1) - x)
        y += b * (x - y)
        out.append((x - y) * math.exp(-t * decay) * min(1, t / attack))
    return out


def save(name, buf, peak=.8):
    top = max(abs(v) for v in buf) or 1
    tail = min(200, len(buf))
    if name not in ('pour', 'rain', 'music'):
        for k in range(tail):
            buf[-1 - k] *= k / tail
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b''.join(
            struct.pack('<h', int(v / top * peak * 32767)) for v in buf))


# 파: 잘게 사각사각 떨어지는 소리
b = silence(.55)
for i in range(26):
    at = .03 + i * .016 + random.uniform(0, .012)
    add(b, at, noise(.05, 90, 2500, 8000), random.uniform(.5, 1))
    add(b, at, tone(random.uniform(1500, 2600), .03, 130), .12)
save('leek', b, .7)

b = silence(.5)                                    # 면이 물에 퐁당
add(b, 0, noise(.25, 16, 300, 2500), .8)
add(b, .02, tone(260, .18, 14, 620), .8)
add(b, .13, tone(420, .12, 22, 900), .4)
save('plop', b)

b = silence(.9)                                    # 차슈 치이익
add(b, 0, noise(.9, 4, 2500, 9000, .01), 1)
for i in range(40):
    add(b, random.uniform(0, .7), noise(.02, 200, 1500, 7000), random.uniform(.3, .9))
save('sizzle', b, .6)

b = silence(.22)                                   # 물 털기
add(b, 0, noise(.2, 18, 900, 5000, .03), 1)
save('swish', b, .6)

b = silence(.2)                                    # 그릇에 탁
add(b, 0, tone(190, .15, 30, 110, (1, .4)), 1)
add(b, 0, noise(.06, 70, 500, 4000), .5)
save('tap', b)

b = silence(.5)                                    # 동전
for at, f in ((0, 1568), (.07, 2093), (.14, 2637)):
    add(b, at, tone(f, .35, 12, harmonics=(1, .3, .15)), .7)
save('coin', b, .6)

b = silence(.9)                                    # 완벽!
for i, f in enumerate((784, 988, 1175, 1568)):
    add(b, i * .075, tone(f, .6, 6, harmonics=(1, .35, .12)), .6)
save('perfect', b, .7)

b = silence(.5)                                    # 아쉬움
add(b, 0, tone(330, .2, 7, 300, (1, .5, .3)), .7)
add(b, .18, tone(247, .3, 7, 205, (1, .5, .3)), .7)
save('bad', b, .5)

b = silence(.7)                                    # 손님 딸랑
for at, f in ((0, 1760), (.11, 1397)):
    add(b, at, tone(f, .5, 7, harmonics=(1, 0, .4, 0, .2)), .6)
save('bell', b, .35)

b = silence(.16)                                   # 지금이야!
add(b, 0, tone(1319, .15, 24, harmonics=(1, .2)), 1)
save('ready', b, .5)

b = silence(.14)                                   # 버튼
add(b, 0, tone(520, .12, 32, 700), 1)
save('click', b, .5)

b = silence(1.5)                                   # 하루 끝, 승리
for i, f in enumerate((523, 659, 784, 1047, 1319)):
    add(b, i * .11, tone(f, 1.0, 3.5, harmonics=(1, .4, .2)), .5)
save('finish', b, .7)

b = silence(.45)                                   # 상 내리치기
for at in (0, .16):
    add(b, at, tone(120, .2, 22, 60, (1, .5)), 1)
    add(b, at, noise(.08, 50, 300, 3000), .7)
save('bang', b)

b = silence(.75)                                   # 먹튀다! 호루라기
for i in range(3):
    add(b, i * .22, tone(2100, .18, 3, 2500, (1, .2)), .8)
    add(b, i * .22, noise(.18, 6, 2000, 5000), .4)
save('alarm', b, .45)

b = silence(.35)                                   # 덥석
add(b, 0, noise(.12, 30, 400, 4000), .9)
add(b, 0, tone(300, .2, 16, 130, (1, .5)), .9)
save('catch', b)

b = silence(.9)                                    # 단체 등장
for at, f in ((0, 523), (.13, 523), (.26, 784)):
    add(b, at, tone(f, .5, 5, harmonics=(1, .6, .4, .2)), .6)
save('group', b, .6)

b = silence(.4)                                    # 취객 딸꾹
add(b, 0, tone(330, .1, 18, 760, (1, .5)), .9)
add(b, .16, tone(240, .2, 12, 200, (1, .5)), .5)
save('hic', b, .6)


b = silence(.8)                                    # 와장창
add(b, 0, noise(.25, 18, 500, 6000), 1)
for i in range(16):
    add(b, random.uniform(0, .4), tone(random.uniform(1800, 4200), .15, 26), random.uniform(.15, .4))
save('crash', b, .7)

b = silence(1.0)                                   # 피버!
add(b, 0, tone(300, .45, 2, 1500, (1, .5, .3)), .6)
for i, f in enumerate((1047, 1319, 1568, 2093)):
    add(b, .38 + i * .06, tone(f, .5, 6, harmonics=(1, .4, .2)), .5)
save('fever', b, .65)

b = silence(.5)                                    # 야옹
add(b, 0, tone(620, .16, 2, 980, (1, .6, .4, .2)), .6)
add(b, .15, tone(980, .32, 6, 560, (1, .6, .4, .2)), .6)
save('meow', b, .5)


def seamless(raw, n, f):
    """끝과 처음을 겹쳐 이어 붙인 자리가 들리지 않게 한다."""
    out = raw[:n]
    for k in range(f):
        u = k / f
        out[k] = raw[k] * u + raw[n + k] * (1 - u)
    return out


raw = noise(5.0, 0, 700, 6000)                     # 빗소리
for i in range(420):
    add(raw, random.uniform(0, 4.9), noise(.03, 120, 1500, 7000), random.uniform(.3, 1.2))
save('rain', seamless(raw, int(SR * 4.2), int(SR * .5)), .4)

# 배경음악: 밤 골목에 어울리는 느린 다섯 음계 뜯는 소리
BEAT = 60 / 84
CHORDS = [(57, 64, 67, 72), (53, 60, 64, 69), (48, 55, 64, 67), (55, 62, 65, 71)]
MELODY = [
    [(0, 76), (1.5, 74), (2, 72), (3, 69)],
    [(0, 72), (1, 69), (2.5, 67)],
    [(0, 67), (1, 69), (1.5, 72), (3, 76)],
    [(0, 74), (2, 71), (3, 67)],
    [(0, 76), (.5, 79), (1.5, 76), (3, 74)],
    [(0, 72), (1.5, 74), (2, 76)],
    [(0, 79), (1, 76), (2, 74), (3, 72)],
    [(0, 74), (1.5, 71), (2.5, 69)],
]


def hz(note):
    return 440 * 2 ** ((note - 69) / 12)


n = int(SR * BEAT * 32)
raw = [0.0] * (n + SR * 2)
for bar in range(8):
    start = bar * 4 * BEAT
    chord = CHORDS[bar % 4]
    for hit in (0, 2.5):
        add(raw, start + hit * BEAT, tone(hz(chord[0] - 12), 1.1, 2.6, harmonics=(1, .35)), .55)
    for i, step in enumerate((.5, 1, 1.5, 2, 3, 3.5)):
        add(raw, start + step * BEAT, tone(hz(chord[1 + i % 3]), .7, 5, harmonics=(1, .25)), .2)
    for at, note in MELODY[bar]:
        add(raw, start + at * BEAT, tone(hz(note), 1.2, 3.4, harmonics=(1, .45, .2, .1)), .42)
    for beat in range(4):
        add(raw, start + (beat + .5) * BEAT, noise(.06, 60, 4000, 9000), .1)
# 끝에서 남은 울림은 처음으로 넘긴다
for k in range(n, len(raw)):
    raw[k - n] += raw[k]
save('music', raw[:n], .7)

# 육수 붓기: 이어 붙여도 티 나지 않게 앞뒤를 섞는다
n = int(SR * 1.2)
raw = noise(1.5, 0, 350, 2200)
for i in range(70):
    add(raw, random.uniform(0, 1.4), tone(random.uniform(300, 800), .06, 45, random.uniform(700, 1400)), .25)
f = int(SR * .2)
loop = raw[f:f + n]
for k in range(f):
    u = k / f
    loop[k] = loop[k] * u + raw[f + n + k - 0] * (1 - u) if f + n + k < len(raw) else loop[k]
save('pour', loop, .45)
