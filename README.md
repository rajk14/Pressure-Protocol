# 🚨 Pressure Protocol

> A retro sci-fi inspection thriller built for game jams — inspired by Papers Please, Buckshot Roulette, and FTL.

---
https://raj-sinha1.itch.io/pressure-protocol
## 🎮 About

You are a **Space Station Inspection Officer** working under extreme pressure.  
Every round, suspects enter the station. **One or more are imposters.**  
Inspect their IDs, clues, and behavior — then decide fast:

| Decision | Effect |
|---|---|
| ✔ **ACCEPT** | Let them through — risky if they're an imposter |
| ⚠ **QUARANTINE** | Hold for review — safe but slower |
| ✖ **EJECT** | Remove them — catastrophic if they're innocent |

Wrong decisions raise **Station Pressure**. At 100% — **meltdown**.

---

## ⚡ Features

- 🛸 Procedurally generated suspects with randomized names, origins & clues
- 📺 CRT terminal aesthetic with scanlines, chromatic aberration & screen curvature
- 🔴 Pressure system with 4 escalating stages (calm → panic → meltdown)
- 📳 Screen shake, red alarm flash, and glitch effects
- ⏱ Countdown timer that speeds up with difficulty
- 🎯 Score combo system with per-round difficulty scaling

---

## 🛠️ Tech Stack

- **Engine:** Godot 4
- **Language:** GDScript
- **Export:** HTML5 (Browser)
- **Style:** Pixel Art / Retro Sci-Fi CRT

---

## 📁 Project Structure

```
📁 autoloads/
   ├── GameManager.gd       ← Game state, score, rounds
   ├── PressureManager.gd   ← Pressure tracking & panic mode
   ├── SuspectGenerator.gd  ← Procedural suspect generation
   └── VisualEffects.gd     ← CRT, shake, alarm FX
📁 scenes/
   ├── Main.tscn            ← Root scene
   └── Main.gd              ← Full game loop & UI
📁 shaders/
   └── crt_terminal.gdshader ← CRT visual effect
📁 assets/
   └── sprites/             ← Game art
```

---

## 🚀 How to Run

1. Open the project in **Godot 4.x**
2. Let the editor reimport assets on first launch
3. Press **F5** to play
4. For browser: **Project → Export → HTML5**

---

## 💬 Community & Dev Chat

Join our Discord for updates, feedback, and jam discussion:  
👉 **[Join the Discord](https://discord.com/channels/1450389725688107070/1457185481350713436)**

---

## 🎯 Game Jam

Built for a game jam under the themes:  
**"Under Pressure"** × **"Imposter"**

---

*Made with ❤️ and paranoia in Godot 4.*
