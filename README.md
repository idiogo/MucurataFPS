<p align="center"><img src="icon.png"/></p>

# Starter Kit FPS

This package includes a basic template for a first person shooter in Godot 4.3 (stable). Includes features like;

- Character controller
- Weapons, switching weapons
- Enemies
- Sprites and 3D Models _(CC0 licensed)_

### Screenshot

<p align="center"><img src="screenshots/screenshot.png"/></p>

### Controls

| Key | Command |
| --- | --- |
| <kbd>W</kbd> <kbd>A</kbd> <kbd>S</kbd> <kbd>D</kbd> | Movement |
| <kbd>Spacebar</kbd> | Jump |
| <kbd>Left mouse button</kbd> | Shoot |
| <kbd>E</kbd> | Switch weapon |

**Gamepad Support:**
- Left Stick: Movement
- Right Stick: Camera look
- A Button: Jump
- Right Trigger: Shoot
- Menu/Select: Switch weapon

---

## Technical Documentation

### Project Structure

```
MucurataFPS/
├── scripts/          # Core game systems (autoloads)
│   ├── audio.gd      # Global audio manager with sound pooling
│   ├── weapon.gd     # Weapon resource class definition
│   └── hud.gd        # HUD controller
├── objects/          # Game entities (scenes + scripts)
│   ├── player.gd/tscn    # First-person player controller
│   ├── enemy.gd/tscn     # Flying enemy AI
│   ├── impact.gd/tscn    # Shot impact effect
│   └── cloud.gd/tscn     # Decorative clouds
├── scenes/           # Main game scenes
│   ├── main.tscn     # Primary game level
│   └── main-environment.tres
├── weapons/          # Weapon configuration resources
│   ├── blaster.tres
│   └── blaster-repeater.tres
├── models/           # 3D assets (GLB format)
├── sprites/          # 2D graphics (PNG)
├── sounds/           # Audio (OGG Vorbis)
└── fonts/            # Typography (TTF)
```

### Core Systems

#### Player Controller (`objects/player.gd`)
- **CharacterBody3D** for physics-based movement
- Double-jump capability (configurable via `number_of_jumps`)
- Mouse + gamepad camera controls with sensitivity settings
- Health system (100 HP) with damage feedback
- Weapon rendering via SubViewport (separate render layer)
- Audio feedback: footsteps, jumping, landing

**Configurable Properties:**
- `speed`: Movement speed (default: 5)
- `jump_strength`: Jump force (default: 8)
- `number_of_jumps`: Double jump count (default: 2)
- `mouse_sensitivity`: Mouse look speed (default: 700)
- `gamepad_sensitivity`: Controller look speed (default: 0.075)

#### Weapon System (`scripts/weapon.gd`)
Resource-based weapons with raycast hit detection.

**Weapon Properties:**
| Property | Description |
| --- | --- |
| `model` | 3D weapon model |
| `cooldown` | Fire rate delay |
| `damage` | Per-hit damage (0-100) |
| `spread` | Bullet spread angle |
| `shot_count` | Bullets per shot |
| `knockback` | Camera recoil amount |
| `max_distance` | Raycast range |
| `crosshair` | Custom crosshair texture |

#### Enemy AI (`objects/enemy.gd`)
- **Area3D** with raycast targeting
- Hovering motion with sine-wave animation
- Auto-targeting: always faces player
- Shoots every 0.25 seconds when player in range
- 100 HP with hurt/destroy audio feedback

#### Audio Manager (`scripts/audio.gd`)
Global autoload singleton with:
- 12 pooled AudioStreamPlayer nodes
- Random sound selection (comma-separated paths)
- Automatic pitch variation (0.9-1.1x)

```gdscript
Audio.play("sounds/jump_a.ogg, sounds/jump_b.ogg, sounds/jump_c.ogg")
```

### Rendering Features
- Forward Plus rendering pipeline
- 80° FOV main camera, 40° FOV weapon camera
- SSAO, Glow, ACES tonemapping
- Panoramic skybox
- Decal-based player shadow

### Game Loop
1. Player spawns at origin with 100 HP
2. 4 enemies positioned around the arena
3. Survive and defeat enemies
4. Death triggers scene reload (HP <= 0 or fall below Y = -10)

---

### Instructions

1. How to add more weapons?

Duplicate one of the existing resources in the 'weapons' folder, adjust the properties in the inspector. Select the 'Player' node in the scene and add your new resources to the 'Weapons' array.

2. How to adjust properties like cooldown, damage and spread?

Select the resource of the weapon you'd like to change in the 'weapons' folder, adjust the properties in the inspector.

3. How to add more enemies?

Duplicate an enemy node in main.tscn or instantiate `objects/enemy.tscn`, position it in the scene, and ensure the `player` reference is set.

4. How to extend the level?

Add platform and wall scenes from `objects/` to `main.tscn` and position them freely.

### License

MIT License

Copyright (c) 2025 Kenney

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

Assets included in this package (2D sprites, 3D models and sound effects) are [CC0 licensed](https://creativecommons.org/publicdomain/zero/1.0/)
