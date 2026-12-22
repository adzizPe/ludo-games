"""Synthesize only the additional cues. No samples or external audio packages."""
from math import exp, pi, sin
from pathlib import Path
import struct
import wave

RATE = 44100


def render(name, notes, decay, level):
    def sample(t):
        return sum(gain * (sin(2*pi*f*(t-start)) + .24*sin(4.02*pi*f*(t-start)))
                   * min(1, (t-start)/.002) * exp(-(t-start)/decay)
                   for start, f, gain in notes if t >= start)

    samples = [sample(i/RATE) for i in range(int((notes[-1][0]+9*decay)*RATE))]
    scale = level * 32767 / max(map(abs, samples))
    path = Path('assets/audio/sfx') / f'{name}.wav'
    with wave.open(str(path), 'wb') as audio:
        audio.setparams((1, 2, RATE, 0, 'NONE', ''))
        audio.writeframes(struct.pack(f'<{len(samples)}h', *(round(x*scale) for x in samples)))


if __name__ == '__main__':
    render('open', [(0, 580, .7), (.045, 870, 1)], .017, .36)
    render('close', [(0, 652, .8), (.04, 435, 1)], .016, .36)
    render('defeat', [(0, 392, .9), (.15, 330, .8), (.31, 262, 1),
                      (.31, 196, .35)], .09, .73)
