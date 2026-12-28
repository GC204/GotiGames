# Asset Replacement Guide — Ramayan: Beat The Boss

Replace the placeholder PNGs below with your own art. Keep filenames identical so code references work without changes.

## Player — Lord Ram
| File | Current | Replace With | Notes |
|------|---------|--------------|-------|
| `assets/sprites/player/idle.png` | `player.png` (green circle) | Lord Ram idle frame | Saffron robe, bow, crown |
| `assets/sprites/player/run_0.png` | — | Lord Ram run frame 1 | |
| `assets/sprites/player/run_1.png` | — | Lord Ram run frame 2 | |
| `assets/sprites/player/run_2.png` | — | Lord Ram run frame 3 | |
| `assets/sprites/player/bow_0.png` | — | Lord Ram aiming frame 1 | Bow drawn |
| `assets/sprites/player/bow_1.png` | — | Lord Ram aiming frame 2 | Bow released |

## Enemy — Ravana's Army
| File | Current | Replace With | Notes |
|------|---------|--------------|-------|
| `assets/sprites/enemy/soldier.png` | `enemy.png` (red circle) | Soldier enemy | Dark red, simple |
| `assets/sprites/enemy/archer.png` | — | Archer enemy | Ranged, dark |
| `assets/sprites/enemy/brute.png` | — | Brute enemy | Large, tanky |
| `assets/sprites/enemy/boss.png` | — | Ravana boss | Large, detailed |

## Abilities
| File | Current | Replace With | Notes |
|------|---------|--------------|-------|
| `assets/sprites/abilities/fire_arrow.png` | — | Fire arrow projectile | Orange trail |
| `assets/sprites/abilities/arrow_rain.png` | — | Arrow rain indicator | Targeting circle |

## Background
| File | Current | Replace With | Notes |
|------|---------|--------------|-------|
| `assets/sprites/background/war_bg.png` | `background.png` | Lanka war scene | Forts, smoke, torches |
| `assets/sprites/background/smoke.png` | — | Smoke overlay | Parallax layer |

## How to Import

1. Copy your PNG files into the folders above, keeping the exact filenames.
2. In Godot, select each file in the FileSystem dock and set:
   - **Texture → Flags → Filter** = Off (pixel art look) or On (smooth)
   - **Texture → Flags → Repeat** = Off
3. For animated sprites, see `scripts/player.gd` — update `animation_frames` to match your file names.

> **Tip:** Start with 64×64 for player and enemies, 16×16 for projectiles. Scale up later.
