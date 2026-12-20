# G2X-WiiU

A **citro-style 2D game framework for Haxe on the Nintendo Wii U**.

G2X is the Wii U counterpart of the 3DS [`citro`](https://github.com/Ethantobot11/FNF-V0.1)
framework: states, sprites, text, signals, tweens, timers and a game loop -
but backed by Wii U native services (`ProcUI`, `VPAD`/`KPAD`, `coreinit`
time/FS) and an SDL2 renderer that uses the console's GX2 GPU backend.

It builds straight into a Wii U **.rpx** executable and a **.wuhb**
(installable homebrew bundle).

---

## Features

- `G2` graphics core - window, renderer, camera, rect/text/texture drawing
- Built-in 8x8 bitmap font (no font file needed)
- `G2State` / `G2SubState` / `G2Game` - citro-compatible state machine + loop
- `G2Object`, `G2Sprite`, `G2Text`, `G2Group`, `G2Camera`
- `G2Input` - GamePad buttons/sticks/touch, plus raw Wiimote/Classic/Pro access
- `G2Color`, `G2Math`, `G2Signal`, `G2Timer`, `G2Tween`, `G2Random`, `G2Cache`, `G2Save`
- **citro compatibility layer** (`src/citro`) - the citro API (states, sprites,
  text, buttons, bars, tilemaps, animations, tweens, timers, sound) running on
  the Wii U backend, so existing 3DS citro games can be recompiled for Wii U
- **haxe3ds compatibility layer** (`src/haxe3ds`) - HID/HIDKey, GFX, RomFS and
  Result shims used by citro code
- Native bindings in the `wiiu` package:
  - `wiiu.ProcUI` - foreground/background/exit handling
  - `wiiu.Input` - `VPAD` (GamePad) and `KPAD` (Wiimote/Classic/Pro)
  - `wiiu.Time` - `OSGetTime`, `OSSleepTicks`
  - `wiiu.Storage` - SD / content / save paths, romfs
- hxcpp toolchain support for **PowerPC 750 (Espresso)**, big endian, wut
- `.rpx` (executable) and `.wuhb` (bundle) output

---

## Requirements

- Haxe 4.2+ and this hxcpp fork: [`hxcpp-wiiu`](https://github.com/Ethantobot11/hxcpp-wiiu)
- devkitPro with `devkitPPC`, `wut` and the Wii U portlibs
- SDL2 / SDL2_image for Wii U (already in the devkitPro portlibs)

---

## Install

```sh
git clone https://github.com/Ethantobot11/G2X-WiiU
haxelib dev g2x G2X-WiiU

git clone https://github.com/Ethantobot11/hxcpp-wiiu
haxelib dev hxcpp hxcpp-wiiu
```

---

## Quick start

```haxe
import g2x.G2;
import g2x.G2Game;
import g2x.G2Input;
import g2x.G2Button;
import g2x.object.G2Sprite;
import g2x.state.G2State;

class Main {
    static function main() {
        G2Game.start(new MyState());
    }
}

class MyState extends G2State {
    var box:G2Sprite;

    override function create() {
        box = new G2Sprite(480, 300);
        box.makeGraphic(160, 120, 0xFFDC325A);
        add(box);
    }

    override function update(delta:Int) {
        box.x += G2Input.leftStickX * 10;
        box.y -= G2Input.leftStickY * 10;
        if (G2Input.isPressed(G2Button.MINUS)) G2.exitGame();
    }
}
```

Build with:

```sh
haxe build.hxml     # produces build/Main.rpx (+ .wuhb with -D wuhb)
```

or with the Makefile:

```sh
make        # .rpx + .wuhb
make rpx    # .rpx only
```

See [`example/`](example) for a complete project.

---

## Building on Wii U: RPX and WUHB

| Format | What it is | How it is made |
|--------|------------|----------------|
| `.rpx` | executable loaded by the Wii U menu / Aroma | `elf2rpl` on the linked ELF |
| `.wuhb` | `.rpx` + romfs content + metadata (name, icon, splash) | `wuhbtool` on the `.rpx` |

With the `hxcpp-wiiu` toolchain the whole chain happens inside hxcpp:

```hxml
-D wiiu
-D cafe
-D HAXEWIIU
-D wuhb
-D WUHB_NAME="My game"
-D WUHB_SHORT_NAME="MyGame"
-D WUHB_AUTHOR="Me"
-cpp build
```

Output: `build/Main.elf`, `build/Main.rpx` and `build/Main.wuhb`.

If you also need romfs content in the WUHB, use `Makefile` / `Makefile.wut`
in this repo - they pack the bundle with `wuhbtool --content=romfs`.

---

## API overview

| Class | citro equivalent | Purpose |
|-------|------------------|---------|
| `g2x.G2` | `citro.CitroG` | globals, drawing, camera, state switching |
| `g2x.G2Game` | `citro.CitroGame` | main loop, ProcUI, startup/shutdown |
| `g2x.state.G2State` | `citro.state.CitroState` | state with members |
| `g2x.state.G2SubState` | `citro.state.CitroSubState` | overlay state |
| `g2x.object.G2Object` | `citro.object.CitroObject` | base drawable |
| `g2x.object.G2Sprite` | `citro.object.CitroSprite` | texture or colored rect |
| `g2x.object.G2Text` | `citro.object.CitroText` | bitmap text |
| `g2x.G2Color` | `citro.backend.CitroColor` | ARGB color |
| `g2x.G2Signal` | `citro.util.CitroSignal` | events |
| `g2x.G2Timer` / `G2Tween` | `citro.backend.CitroTimer` / `CitroTween` | timing |
| `g2x.G2Random` | `citro.math.CitroRandom` | deterministic RNG |
| `g2x.G2Cache` | `citro.backend.CitroCache` | texture/metadata cache |
| `g2x.G2Save` | `citro.CitroSave` | JSON save file on SD |

Controllers:

```haxe
G2Input.isHeld(G2Button.A);       // GamePad, held this frame
G2Input.isPressed(G2Button.PLUS); // GamePad, pressed this frame
G2Input.touchX; G2Input.touchY; G2Input.touched;

wiiu.Input.remoteHold(0);         // raw Wiimote/Classic/Pro bits
wiiu.Input.remoteStickX(0);
```

---

## Project layout

```
src/g2x/      high level framework (citro equivalent)
src/citro/    citro compatibility layer (drop-in for 3DS citro code)
src/haxe3ds/  haxe3ds compatibility shims used by citro
src/wiiu/     native Wii U bindings (wut)
src/sdl/      SDL2 externs used by the renderer
example/      a complete "hello world" project
Makefile      hxcpp driver (rpx + wuhb)
Makefile.wut  classic wut makefile (static link workflow)
```

## Porting a citro game

A 3DS citro project only needs:

1. Remove the bundled `source/citro` and `source/haxe3ds` folders.
2. `haxelib dev g2x G2X-WiiU` and `haxelib dev hxcpp hxcpp-wiiu`.
3. Build with `-D wiiu -D cafe -D HAXEWIIU -D sdl -D sdl_image -D sdl_mixer -D romfs`.

See the DELTASHIT `wiiu` branch for a complete example.

---

## Notes

- The Wii U is **big endian** - hxcpp is compiled with `-DHXCPP_BIG_ENDIAN`.
- `RPX` files cannot contain TLS segments, so G2X/hxcpp avoid `thread_local`.
- The renderer uses SDL2's Wii U GX2 video backend; input, lifecycle, timing
  and storage use the native wut APIs directly.

## Credits

- First the OG Haxe 3DS port by NAEL2XD : https://github.com/Haxe3DS/Haxe3DS
- OG Citro3DS by NAEL2XD : https://github.com/Haxe3DS/CitroEngine
- Modified citro / Haxe3DS by Ethantobot - the API G2X mirrors
- SDL2 Wii U port and wut by the devkitPro team
- 8x8 font from SDL2_gfx by A. Schiffler (zlib license, see `Font8x8.hx`)

## License

MIT - see [LICENSE](LICENSE).
