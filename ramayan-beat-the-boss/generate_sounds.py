#!/usr/bin/env python3
"""Generate simple placeholder sound effects using Python's wave module."""
import wave
import math
import os

ASSETS_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "assets", "audio")
os.makedirs(ASSETS_DIR, exist_ok=True)

SAMPLE_RATE = 44100


def generate_tone(freq: float, duration: float, volume: float = 0.5, wave_type: str = "sine") -> bytes:
    """Generate a simple tone as WAV bytes."""
    num_samples = int(SAMPLE_RATE * duration)
    frames = []

    for i in range(num_samples):
        t = i / SAMPLE_RATE
        if wave_type == "sine":
            value = math.sin(2 * math.pi * freq * t)
        elif wave_type == "square":
            value = 1.0 if math.sin(2 * math.pi * freq * t) > 0 else -1.0
        elif wave_type == "sawtooth":
            value = 2 * (t * freq - math.floor(t * freq + 0.5))
        else:
            value = 0.0

        # Apply simple fade-out to avoid clicking
        fade = min(1.0, i / (SAMPLE_RATE * 0.05))  # 50ms fade-in
        fade = min(fade, 1.0 - i / num_samples)     # fade-out at end
        value *= volume * fade

        # Convert to 16-bit PCM
        sample = int(value * 32767)
        frames.append(sample.to_bytes(2, "little", signed=True))

    return b"".join(frames)


def save_wav(path: str, freq: float, duration: float, volume: float = 0.5, wave_type: str = "sine"):
    """Save a tone as a WAV file."""
    data = generate_tone(freq, duration, volume, wave_type)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)  # mono
        wf.setsampwidth(2)  # 16-bit
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(data)
    print(f"Created: {path}")


# Player jump / move sound — short beep
save_wav(
    os.path.join(ASSETS_DIR, "move.wav"),
    freq=440,
    duration=0.1,
    volume=0.3,
    wave_type="sine",
)

# Enemy spawn sound — ascending beep
save_wav(
    os.path.join(ASSETS_DIR, "spawn.wav"),
    freq=600,
    duration=0.15,
    volume=0.3,
    wave_type="square",
)

# Hit / game over sound — descending beep
save_wav(
    os.path.join(ASSETS_DIR, "hit.wav"),
    freq=200,
    duration=0.4,
    volume=0.5,
    wave_type="sine",
)

# Score point — high short beep
save_wav(
    os.path.join(ASSETS_DIR, "score.wav"),
    freq=1000,
    duration=0.05,
    volume=0.2,
    wave_type="sine",
)

print("\nAll sound effects generated!")
