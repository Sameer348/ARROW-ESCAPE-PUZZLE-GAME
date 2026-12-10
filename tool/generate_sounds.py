#!/usr/bin/env python3
"""Synthesises the game's original sound effects and music loop.

Everything is generated from sine/triangle maths, so there are no
third-party or downloaded audio assets. Output: 16-bit mono WAV files in
android/app/src/main/res/raw/ (played by MainActivity via SoundPool and
MediaPlayer).

Usage: python3 tool/generate_sounds.py
"""
import math
import os
import random
import struct
import wave

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'android', 'app', 'src', 'main', 'res', 'raw')


def write(name, samples, volume=0.8):
    peak = max(1e-9, max(abs(s) for s in samples))
    scale = volume / peak
    os.makedirs(OUT, exist_ok=True)
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, s * scale)) * 32767)) for s in samples))


def n(seconds):
    return int(seconds * RATE)


def bell(freq, dur, decay=6.0, partials=((1, 1.0), (2.01, 0.35), (3.02, 0.12))):
    out = []
    for i in range(n(dur)):
        t = i / RATE
        env = math.exp(-decay * t) * min(1.0, t / 0.004)
        out.append(env * sum(a * math.sin(2 * math.pi * freq * m * t) for m, a in partials))
    return out


def mix(*tracks):
    length = max(len(t) for t, _ in tracks)
    out = [0.0] * length
    for track, offset in tracks:
        for i, s in enumerate(track):
            if offset + i < length:
                out[offset + i] += s
    return out


def pad(track, total):
    return track + [0.0] * max(0, total - len(track))


def click():
    return bell(1250, 0.06, decay=70, partials=((1, 1.0), (2.5, 0.2)))


def exit_whoosh():
    out, phase = [], 0.0
    rnd = random.Random(3)
    d = 0.2
    for i in range(n(d)):
        t = i / RATE
        f = 380 + 1100 * (t / d) ** 1.6
        phase += 2 * math.pi * f / RATE
        env = math.sin(math.pi * t / d) ** 1.2
        out.append(env * (0.75 * math.sin(phase) + 0.12 * (rnd.random() * 2 - 1)))
    return out


def blocked():
    out = []
    d = 0.22
    for i in range(n(d)):
        t = i / RATE
        env = math.exp(-14 * t) * min(1.0, t / 0.003)
        f = 150 - 50 * t / d
        tone = math.sin(2 * math.pi * f * t) + 0.35 * math.copysign(1, math.sin(2 * math.pi * f * 2 * t))
        out.append(env * tone)
    return out


def hint():
    total = n(0.55)
    return pad(mix((bell(880, 0.5, 5), 0), (bell(1318.5, 0.45, 5), n(0.1))), total)


def complete():
    notes = [523.25, 659.25, 783.99, 1046.5]
    tracks = [(bell(f, 0.9, 4), n(0.11 * i)) for i, f in enumerate(notes)]
    tracks.append((bell(1046.5 * 1.5, 0.8, 4, ((1, 0.4),)), n(0.44)))
    return pad(mix(*tracks), n(1.4))


def game_over():
    notes = [392.0, 329.63, 261.63, 196.0]
    out = []
    for i, f in enumerate(notes):
        seg = []
        d = 0.26 if i < 3 else 0.6
        for k in range(n(d)):
            t = k / RATE
            env = math.exp(-3 * t) * min(1.0, t / 0.01)
            tri = 2 / math.pi * math.asin(math.sin(2 * math.pi * f * t))
            seg.append(env * tri)
        out += seg
    return out


def star():
    return pad(mix((bell(1567.98, 0.35, 9), 0), (bell(2093.0, 0.3, 10), n(0.05))), n(0.4))


def undo():
    out, phase = [], 0.0
    d = 0.13
    for i in range(n(d)):
        t = i / RATE
        f = 900 - 420 * t / d
        phase += 2 * math.pi * f / RATE
        env = math.sin(math.pi * t / d)
        out.append(env * math.sin(phase))
    return out


def music():
    """16-second seamless loop: soft pad chords plus a gentle pluck arpeggio."""
    bpm = 90
    beat = 60 / bpm
    bars = [
        (261.63, 329.63, 392.00),  # C
        (220.00, 261.63, 329.63),  # Am
        (174.61, 220.00, 261.63),  # F
        (196.00, 246.94, 293.66),  # G
    ]
    bar_len = 4 * beat  # ~2.67 s
    loops = 2
    total = n(bar_len * 4 * loops)
    out = [0.0] * total
    for rep in range(loops):
        for b, chord in enumerate(bars):
            start = n((rep * 4 + b) * bar_len)
            length = n(bar_len)
            for k in range(length):
                t = k / RATE
                # Smooth cross-fade at bar edges keeps the pad seamless.
                env = min(1.0, t / 0.25, (bar_len - t) / 0.25)
                s = sum(math.sin(2 * math.pi * f * t) + 0.3 * math.sin(2 * math.pi * f * 2 * t) for f in chord)
                out[start + k] += 0.10 * env * s
            # Arpeggio: eighth notes, one octave up.
            pattern = [0, 1, 2, 1, 0, 2, 1, 2]
            for step, idx in enumerate(pattern):
                f = chord[idx] * 2
                note = bell(f, beat * 0.9, decay=5, partials=((1, 1.0), (2, 0.15)))
                off = start + n(step * beat / 2)
                for k, s in enumerate(note):
                    if off + k < total:
                        out[off + k] += 0.22 * s
    return out


if __name__ == '__main__':
    write('sfx_click', click(), 0.5)
    write('sfx_exit', exit_whoosh(), 0.6)
    write('sfx_blocked', blocked(), 0.8)
    write('sfx_hint', hint(), 0.6)
    write('sfx_complete', complete(), 0.7)
    write('sfx_game_over', game_over(), 0.6)
    write('sfx_star', star(), 0.55)
    write('sfx_undo', undo(), 0.5)
    write('music_loop', music(), 0.45)
    print('Sounds written to', os.path.abspath(OUT))
