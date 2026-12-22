# Migration audit — 2026-12-22
Repository `LM-TheRedTeam/silent-dusk`. Baseline `90c79cf95fab91a43e4f3ca2fdf0e162622d0b7d`. Source branch `main` had eight files: .nojekyll, README.md, index.html, style.css, world.js, art.js, game.js, test.cjs. Archive branch `archive/web-v1` created at exact commit; no source files altered in archive. Old Node test passed before migration.
- Old JS implementation and top-down artwork do not meet the locked side-view direction. Preserve them exclusively in archive, not two gameplay engines.
- Reuse concepts only: Vietnamese setting, survival atmosphere, original naming and story intent. Old assets not imported into Godot due different perspective and density.
- New root Godot project, no external package runtime, typed GDScript, Compatibility renderer, authored 2D raster layers. GitHub Pages no longer primary hosting; old branch accessible in Git, later a Godot Web demo or store page may be published separately.
