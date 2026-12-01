<p align="center">
  <img src="docs/Gravity-King_Portada.png" alt="Gravity King cover art: a cloaked king with a golden crown and a trident under a starry night sky" width="420">
</p>

# 👑 Gravity King

**Gravity King** is a 2D action platformer made with [Godot Engine](https://godotengine.org/) by two friends: Aran and Eric. Run, jump, dash and fight your way through 14 levels, and when the floor isn't enough, **flip gravity** and walk on the ceiling.

<p align="center">
  <img src="docs/Screenshot_01.png" alt="The king in a castle room full of spikes, fighting flying armoured enemies" width="49%">
  <img src="docs/Screenshot_02.png" alt="The king in a cave surrounded by purple jumping enemies" width="49%">
</p>

## 🎮 Gameplay

- **Flip gravity.** Turn the world upside down in the middle of a jump. The camera rotates with you, and you can flip once each time you're in the air. Landing recharges it.
- **Fight.** Hit enemies to the side or straight up, and dash to dodge attacks or cross gaps.
- **Heal.** Every hit you land charges your healing. After 5 hits your hearts start to glow, and you can use the charge to get 1 heart back.
- **Watch out for spikes.** Touching spikes costs 1 heart and sends you back to the last safe ground you stood on.
- **Clear the area.** Some doors stay locked until you defeat every enemy guarding them.
- **14 levels** and an ending screen waiting for you at the end.

You have **5 hearts**. If you lose them all, the level restarts.

## 🕹️ Controls

| Action | Key |
| --- | --- |
| Move left / right | `A` / `D` |
| Jump | `Space` |
| Flip gravity | `Shift` |
| Attack | Left mouse button |
| Attack upwards | `W` + left mouse button |
| Dash | Right mouse button |
| Heal (when charged) | `S` |
| Pause menu | `Esc` |

## 👾 Enemies

| Enemy | Behaviour |
| --- | --- |
| **Walker** | Patrols back and forth along platforms. |
| **Jumper** | Leaps towards you when you get close, even bouncing off walls. One version wears a helmet! |
| **Flyer** | Floats towards you when you get within range. |
| **Flying shooter** | Circles around you and fires projectiles. |
| **Turret** | Stays in place and shoots at you. |
| **Triple turret** | Like the turret, but fires three shots in a spread. |

## 💾 Menus and saving

- The game **saves automatically** each time you start a new level. Choose **Continue** in the main menu to pick up where you left off, or **New Game** to start from level 1.
- In the **Settings** menu (also available from the pause menu) you can change the volume and turn fullscreen on or off.

## 🚀 How to play it

1. Install [Godot Engine 4.7](https://godotengine.org/download) or newer (the standard version, no .NET needed).
2. Clone this repository:
   ```bash
   git clone https://github.com/aran-carbo/gravity-king.git
   ```
3. Open Godot, click **Import**, and select the `project.godot` file in the cloned folder.
4. Press **F5** (or the ▶️ button) to play.

## 📁 Project structure

```
gravity-king/
├── Escenas/          # Levels (nivel_1 … nivel_14), menus, HUD, enemies, spikes, doors and portals
├── Assets/           # Sprites, animations, font and music
├── docs/             # Cover art and screenshots for this README
├── Player.gd         # Player movement, gravity flip, dash, attack and healing
├── enemigo_*.gd      # Enemy behaviours (turrets, flying shooter…)
├── proyectil.gd      # Projectiles fired by enemies
├── portal_nivel.gd   # Portal that takes you to the next level
├── Guardado.gd       # Save / load system (autoload)
├── menu_principal.gd # Main menu
└── project.godot     # Godot project file
```

The code and node names are in Spanish (`nivel` = level, `enemigo` = enemy, `vida` = health…).

## 🙌 Credits

- **Game design, levels and code:** Aran and Eric
- **Graphics:** all drawn by us
- **Music:**
  - *Epic Inspiration* by epic_musictracks, from [Pixabay](https://pixabay.com/music/main-title-epic-inspiration-111415/)
  - *Beneath the Stone Veins*, created with AI (Google Gemini)
- **Font:** [Notable](https://fonts.google.com/specimen/Notable) (SIL Open Font License)
- Made with [Godot Engine](https://godotengine.org/)

## 📄 License

The **source code** of this game is released under the [MIT License](LICENSE).

The music and font from other creators listed in the credits keep their original licenses.
