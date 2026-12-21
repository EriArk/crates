# Micro Rally: two new quick-play tracks

This working-branch change adds **Copper Coast** and **Cinder Circuit** to the
existing Quick Play track cycle. Open **Quick Play → Racing → Change track** to
reach them. Each track has its own route, surface, scenery, starting arch, time
limit, and record file ID. Existing Valley and cup records keep their current
paths.

| Track | Route and surface | Landmark | Race limit |
| --- | --- | --- | ---: |
| Copper Coast | Low island loop on concrete, with broad coastal bends | Copper Beacon and an ocean plane | 13 minutes |
| Cinder Circuit | Gravel loop around a raised volcanic rim, with tighter switchbacks | Cinder Vent | 15 minutes |

These are local Quick Play courses. The existing cup stages and Lobby event
catalogue remain as they are; this change does not add either track to a cup or
claim network validation. `tests/new_tracks_test.gd` checks registry access,
independent geometry, start-arch names, surfaces, landmarks, supplies and race
limits. Run it with `godot --headless --path games/competitive-minigames/micro-rally
--script res://tests/new_tracks_test.gd`. The Godot executable is unavailable
in the development environment, so that engine test has **not** been run. A 320-point Catmull–Rom geometry mirror
was checked locally: Copper Coast is about 519 m with a 0.032 maximum sampled
grade; Cinder Circuit is about 583 m with a 0.333 maximum sampled grade. This
mirror does not replace Godot collision, rendering, vehicle, or handheld checks.

The change is source-only. It does not update the published 0.1.3 package or
claim device acceptance.
