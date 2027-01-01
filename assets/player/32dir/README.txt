Top-Down Cartoon Character Pack (32 Directions (11.25° step))
Character: والکری کیهانی (celestial)
Camera: 90° Top-Down Overhead
Cell Size: 128x128 px
Shadow Included: Yes
Row Order (0..31): S, SbE, SSE, SEbS, SE, SEbE, ESE, EbS, E, EbN, ENE, NEbE, NE, NEbN, NNE, NbE, N, NbW, NNW, NWbN, NW, NWbW, WNW, WbN, W, WbS, WSW, SWbW, SW, SWbS, SSW, SbW

Godot 4 Gapless Direction Snapping: See godot_player_32dir.gd — uses posmod(roundi((PI * 0.5 - dir.angle()) / (TAU / 32)), 32).

Included Animations:
- idle (ایستادن): 36 frames @ 36 FPS (loop: true)
- walk (حرکت): 40 frames @ 44 FPS (loop: true)
- shoot (شلیک): 32 frames @ 48 FPS (loop: true)
- reload (ریلود): 48 frames @ 44 FPS (loop: true)
- hit (ضربه): 28 frames @ 44 FPS (loop: true)
- death (مرگ): 40 frames @ 40 FPS (loop: false)

Note: Master sheet skipped because 6144x24576px exceeds 16384px GPU texture limit. Use individual sheets inside /sheets/ with godot_player_32dir.gd.
Individual Sheets: Inside /sheets/ folder with matching JSON atlas files.