import wave
import sys
from pathlib import Path
import numpy as np

RATE = 22050
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("assets/audio")


def envelope(length: int, attack: float, release: float) -> np.ndarray:
    env = np.ones(length)
    a = max(1, int(attack * RATE))
    r = max(1, int(release * RATE))
    env[:a] = np.linspace(0.0, 1.0, a)
    env[-r:] *= np.linspace(1.0, 0.0, r)
    return env


def bell(freq: float, duration: float, volume: float = 0.5, decay: float = 7.0) -> np.ndarray:
    t = np.arange(int(duration * RATE)) / RATE
    wave_ = np.sin(2 * np.pi * freq * t) + 0.35 * np.sin(2 * np.pi * freq * 2.0 * t) + 0.12 * np.sin(2 * np.pi * freq * 3.01 * t)
    return volume * wave_ * np.exp(-decay * t) * envelope(len(t), 0.004, 0.02)


def glide(f0: float, f1: float, duration: float, volume: float = 0.5) -> np.ndarray:
    t = np.arange(int(duration * RATE)) / RATE
    freq = np.linspace(f0, f1, len(t))
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    wave_ = np.sin(phase) + 0.25 * np.sin(2 * phase)
    return volume * wave_ * np.exp(-4.0 * t / duration) * envelope(len(t), 0.004, 0.03)


def whoosh(duration: float, volume: float = 0.25) -> np.ndarray:
    rng = np.random.default_rng(7)
    noise = rng.standard_normal(int(duration * RATE))
    kernel = np.ones(24) / 24
    smooth = np.convolve(noise, kernel, mode="same")
    swell = np.sin(np.linspace(0, np.pi, len(smooth))) ** 2
    return volume * smooth * swell * 3.0


def mix(parts: list[tuple[float, np.ndarray]]) -> np.ndarray:
    total = max(int((start * RATE)) + len(sig) for start, sig in parts)
    out = np.zeros(total)
    for start, sig in parts:
        i = int(start * RATE)
        out[i:i + len(sig)] += sig
    peak = np.max(np.abs(out))
    return out / peak * 0.85 if peak > 0.85 else out


def save(name: str, data: np.ndarray) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    pcm = (np.clip(data, -1.0, 1.0) * 32767).astype(np.int16)
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(pcm.tobytes())


C5, D5, E5, G5, A5, C6, E6 = 523.25, 587.33, 659.25, 783.99, 880.0, 1046.5, 1318.5

save("ui_move", bell(940.0, 0.07, 0.4, 28.0))
save("ui_confirm", mix([(0.0, bell(E5, 0.18, 0.5, 14.0)), (0.07, bell(A5, 0.22, 0.5, 12.0))]))
save("ui_back", glide(520.0, 330.0, 0.16, 0.5))
save("ui_toggle", mix([(0.0, bell(660.0, 0.09, 0.5, 30.0)), (0.045, bell(990.0, 0.12, 0.45, 24.0))]))
save("ui_open", mix([(0.0, whoosh(0.18, 0.18)), (0.05, bell(C6, 0.2, 0.35, 16.0))]))
save("ui_start", mix([
    (0.0, whoosh(0.5, 0.22)),
    (0.05, bell(C5, 0.45, 0.45, 8.0)),
    (0.14, bell(E5, 0.45, 0.45, 8.0)),
    (0.23, bell(G5, 0.45, 0.45, 8.0)),
    (0.32, bell(C6, 0.7, 0.5, 6.0)),
    (0.4, bell(E6, 0.7, 0.3, 7.0)),
]))
save("ui_quit", mix([(0.0, bell(G5, 0.25, 0.45, 9.0)), (0.12, bell(E5, 0.25, 0.45, 9.0)), (0.24, bell(C5, 0.5, 0.5, 6.0))]))
save("menu_intro", mix([
    (0.0, bell(C5, 0.6, 0.4, 5.0)),
    (0.18, bell(G5, 0.6, 0.4, 5.0)),
    (0.36, bell(E5, 0.6, 0.4, 5.0)),
    (0.54, bell(C6, 1.0, 0.45, 4.0)),
    (0.54, bell(E5 / 2, 1.0, 0.3, 4.0)),
]))
