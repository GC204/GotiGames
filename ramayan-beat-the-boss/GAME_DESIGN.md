# Ramayan: Beat The Boss — Game Design Document

**Theme:** Ramayana-inspired war battlefield  
**Player:** Lord Ram (saffron/orange palette, bow & arrow)  
**Enemies:** Ravana's army (dark red/black, varied types)  
**Setting:** Lanka war zone — burning forts, smoke, war banners, torches

---

## Core Loop

1. Survive waves of enemies spawning from screen edges
2. Gain XP from surviving time + defeating enemies
3. Level up → choose ability upgrades
4. Unlock new weapons/powers as you progress
5. Face boss enemies at milestone scores

---

## Character Progression

| Level | XP Required | Stat Bonus | Unlock |
|-------|-------------|------------|--------|
| 1 | 0 | Base | Bow (default attack) |
| 2 | 50 | +10% speed | Fire Arrow ability |
| 3 | 150 | +10% damage | Dash ability |
| 4 | 300 | +10% speed | Arrow Rain (ultimate) |
| 5 | 500 | +20% health | Bow upgrade |
| ... | ... | ... | ... |

**Stats:** Speed, Damage, Health, XP Rate, Cooldown Reduction

---

## Ability Progression

| Ability | Type | Description | Unlock |
|---------|------|-------------|--------|
| Bow Shot | Attack | Fire arrows in aim direction | Level 1 |
| Fire Arrow | Ability | Burning arrow deals damage over time | Level 2 |
| Dash | Movement | Quick dodge forward | Level 3 |
| Arrow Rain | Ultimate | Arrows fall from sky in area | Level 4 |

Each ability can be upgraded (level 1→3) for more damage/lower cooldown.

---

## Enemy Types

| Type | Color | Behavior | HP |
|------|-------|----------|----|
| Soldier | Dark red | Slow chase | 1 |
| Archer | Black | Ranged projectiles | 1 |
| Brute | Dark grey | Fast, high damage | 3 |
| Boss | Gold/dark | Large, pattern attacks | 20+ |

---

## Visual Style

- **Player (Lord Ram):** Saffron/orange glow, bow, crown
- **Enemies:** Dark red/black silhouettes, glowing eyes
- **Background:** War scene — burning forts, smoke layers, torches, banners
- **UI:** Saffron/gold accents, Sanskrit-style typography feel
- **Effects:** Fire arrows (orange trails), explosions (orange/yellow), dash (white trail)

---

## Asset Folder Structure

```
assets/
├── sprites/
│   ├── player/
│   │   ├── idle.png (or idle_0.png, idle_1.png for animation)
│   │   ├── run_0.png, run_1.png, run_2.png
│   │   └── bow_0.png, bow_1.png (attack frames)
│   ├── enemy/
│   │   ├── soldier_0.png, soldier_1.png
│   │   ├── archer_0.png, archer_1.png
│   │   ├── brute.png
│   │   └── boss_0.png, boss_1.png, boss_2.png
│   ├── abilities/
│   │   ├── fire_arrow.png
│   │   └── arrow_rain.png
│   ├── ui/
│   │   ├── xp_bar.png
│   │   ├── level_icon.png
│   │   └── ability_icon.png
│   └── background/
│       ├── war_bg.png (base layer)
│       ├── smoke_0.png, smoke_1.png (parallax)
│       └── torch.png
├── audio/
│   ├── music/
│   │   └── war_theme.ogg
│   └── sfx/
│       ├── bow_shoot.wav
│   │   ├── enemy_hit.wav
│   │   ├── level_up.wav
│   │   └── ability_cast.wav
└── fonts/
    └── title_font.ttf
```

> **Note:** Replace `generate_*.py` placeholder outputs with your own art. Keep filenames consistent so code references work.

---

## Technical Notes

- Player uses `AnimatedSprite2D` for animation frames (idle/run/attack)
- Progression data stored in `resources/progression.tres` (Godot resource)
- Ability data stored in `resources/abilities.tres`
- XP gained per second + per enemy kill
- Level up pauses game, shows ability choice UI
