# GotiGames — Android Godot Action Plan

**Repo:** `D:\GC204_Projects\GotiGames` | **Branch:** `master` → `main` | **Status:** Empty repo, no commits yet, no remote.

This is your phased roadmap for building Android games with Godot in this GitHub repository. Work through the phases in order; don't start phase N+1 until phase N is done.

---

## Phase 0 — Foundations (do this first)

### 0.1 Rename the default branch to `main` and add a remote
```powershell
# In PowerShell, from D:\GC204_Projects\GotiGames
git branch -m master main
git remote add origin https://github.com/<your-username>/gotigames.git
```

### 0.2 Create a Godot-appropriate `.gitignore`
Godot projects generate a lot of machine-specific noise. Commit this early so you never accidentally publish build artifacts or editor caches:

```
# Godot
.import/
*.translation
*.csproj
*.sln
*.userprefs
*.xcodeproj/
*.Godot/
*.mono/
*.db/
__pycache__/
*.pyc

# Exports
export_presets.cfg
export_presets_*.cfg

# Android builds
build/
build-android/
*.apk
*.aab

# OS noise
.DS_Store
Thumbs.db
```

### 0.3 First commit
```powershell
git add .gitignore README.md
git commit -m "chore: init repo with gitignore and readme"
git push -u origin main
```

---

## Phase 1 — Godot project setup

### 1.1 Install Godot
Download the **Godot 4.x Standard build** from godotengine.org (the .NET/Mono build only if you specifically want C#; GDScript is fine to start). Extract it somewhere like `C:\Tools\Godot` and add `godot.exe` to your PATH, or keep the path handy.

### 1.2 Initialize the project
Open Godot → New Project → choose `D:\GC204_Projects\GotiGames` as the project folder → pick **OpenGL ES 3.0** (better for modern Android) → Create & Edit.

Godot will write `project.godot` and an empty `res://` tree. Commit those.

### 1.3 Set your project name & icon
In Godot: Project → Project Settings → Application → Config → Name = "GotiGames" (or your game title), and set a small icon (PNG, 512×512 works as source; Godot will generate Android icons from it).

---

## Phase 2 — Android export template setup

### 2.1 Install Android export templates
In Godot: Editor → Manage Export Templates → Download and install the templates matching your Godot version (e.g., 4.3.stable). Without these, Android exports will fail.

### 2.2 Configure Android SDK
- Install **Android Studio** and open it once to finish SDK setup (it installs the Android SDK, platform tools, and command-line tools).
- In Godot: Editor → Editor Settings → Android → set:
  - **Sdk Path**: `C:\Users\<you>\AppData\Local\Android\Sdk` (or wherever Android Studio put it)
  - **Jdk Path**: Godot usually finds JDK automatically; if not, point to the JDK bundled with Android Studio.

### 2.3 Create an export preset
Project → Export → Add → Android. Set:
- Application / Package ID: `com.yourname.gotigames` (reverse-domain style, required for Play Store)
- Application / Version Code / Version Name
- Icon / permissions (INTERNET only if your game needs it; keep minimal)

---

## Phase 3 — Your first Android game (scope it tiny)

Pick **one** small, finishable mechanic for game #1. Suggested starter ideas:
- 2D endless runner / jumper
- Tap-to-avoid collector
- Simple pong/breakout clone

**Do not** start with an RPG, MMO, or anything with online multiplayer. Your goal is to ship *one* APK to a device, not to build a big game yet.

### 3.1 Build the core loop
1. Create a `Main.tscn` (Node2D root) as your game scene.
2. Add player, obstacles/items, HUD (Label for score), and an `AudioStreamPlayer` for SFX/music.
3. Write the game logic in GDScript (attach scripts to nodes).
4. Add a main menu scene and a game-over scene; switch scenes with `get_tree().change_scene_to_file()`.

### 3.2 Design for touch
Android = touchscreen. Use:
- `InputEventScreenTouch` / `InputEventScreenDrag` for tap/drag input.
- Large, finger-friendly UI buttons (minimum ~44×44 dp, ideally bigger).
- `Control`-anchored UI that anchors to screen edges so it works on different phone aspect ratios.

### 3.3 Test on PC first
Press F5 in Godot to run on Windows. Iterate until the game feels fun and bug-free *before* exporting to Android.

---

## Phase 4 — Export to Android & device testing

### 4.1 Export the APK
Project → Export → Android → Export Project → choose `build-android/` → save `game.apk`.

### 4.2 Install on your phone
- Enable **Developer options** and **USB debugging** on your Android device.
- Plug it in via USB and run:
```powershell
adb install build-android\game.apk
```
(`adb` comes with Android SDK platform-tools; add it to PATH or use the full path.)

### 4.3 Iterate on device
Touch behavior, screen safe areas (notches), and performance differ from PC. Test on a real device early and often.

---

## Phase 5 — GitHub workflow & repository hygiene

### 5.1 Recommended branch structure
- `main` — always deployable / last shipped state
- Feature branches like `feature/player-movement`, `feature/main-menu` — branch off `main`, merge back via PR

### 5.2 Commit conventions
Use conventional commits so history is readable:
```
feat: add player movement with touch controls
fix: prevent player from leaving screen bounds
chore: add Android export preset
```

### 5.3 Repository structure suggestion
```
GotiGames/
├── .gitignore
├── README.md
├── LICENSE
├── project.godot          # Godot project file (committed)
├── icon.svg / icon.png    # Project icon
├── addons/                # Godot plugins/addons (committed)
├── scenes/                # .tscn files
├── scripts/               # .gd files
├── assets/                # sprites, sounds, fonts
│   ├── sprites/
│   ├── audio/
│   └── fonts/
├── build-android/         # gitignored APK exports
└── docs/                  # design notes, GDD
```

---

## Phase 6 — Publishing (when game #1 is ready)

1. **Google Play Console** — one-time $25 fee.
2. Build an **Android App Bundle (.aab)** instead of APK for Play Store (Godot 4 supports `.aab` export).
3. Prepare store assets: screenshots, feature graphic, app icon, privacy policy.
4. Create an internal track release first, test with a few devices, then roll to production.

---

## Suggested first session (this week)

| Step | Action |
|------|--------|
| 1 | Rename branch to `main`, add GitHub remote, push initial commit |
| 2 | Install Godot 4.x, create the project in this folder, commit `project.godot` |
| 3 | Install Android export templates + Android Studio SDK |
| 4 | Make a single tappable-moving cube on PC; export APK and install on your phone |

---

### Questions to decide before you go deep

1. **GDScript vs C#?** GDScript is faster to iterate with and the default for Godot; C# is fine if you already know it and want it.
2. **Solo or team?** If you'll have collaborators, set up GitHub branch protection on `main` early.
3. **Free or paid release?** This affects whether you need Play Console, in-app purchases, ads, etc.

---

Save this file in the repo (`ACTION_PLAN.md`) and check it off as you go. Want me to help with any specific phase — for example, writing your first GDScript player controller or setting up the GitHub remote?