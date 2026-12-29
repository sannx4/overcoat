# OVERCOAT — original noir lighting direction

The visual language is an original fictional industrial quarter: old stone, iron,
weathered brass, restrained warm light, deep green-grey shadows. No character,
environment, poster or asset from another game or television series is imported.

| Original study | Palette | Composition / purpose |
| --- | --- | --- |
| Neutral plate (implemented as `VisualBaseline.tscn`) | Neutral grey, white key | Floor, horizon, scale cube and its cast shadow: compare future material and light changes to this controlled frame. |
| Foundry dusk | Ink `#161a18`, iron `#343b37`, muted parchment `#e5e1cf` | Flat brick, low-contrast fog, one warm source; silhouettes remain clear. |
| Rail-yard lantern | Coal `#171c19`, brass `#d4ad72`, ember `#ad633c` | Narrow warm pools on cool concrete; a dark foreground against a readable background. |

These are authored direction studies, not downloaded reference images. The
neutral plate is a fixed reproducible camera/light/material scene. Run from the
repository root on a machine with a graphical display:

```cmd
godot --path game --resolution 540x960 --script res://tools/capture_visual.gd -- "%CD%\docs\visual\day-001-neutral.png"
```

The capture tool writes a real framebuffer PNG, or fails explicitly. Open that
PNG, check the floor/shadow/horizon and record GPU, renderer and OS. Do not use
a headless/dummy renderer to claim visual sign-off. The reference scene is not
the arena or a replacement for the main game.
