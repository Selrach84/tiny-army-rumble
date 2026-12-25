# Tiny Army Rumble

A 3-against-3 Roblox battle game for kids. Lead a hero, grow a little army, merge three soldiers into a bigger one, and break the other team's crystal before three minutes run out.

![Two heroes linked by the teamwork line](docs/teamwork.jpeg)

## How to play

| Control | What it does |
|---|---|
| WASD or thumbstick | Move. Your army follows |
| Space / MERGE | Turn three matching soldiers into one stronger soldier |
| Q / SLAM | Smash the ground in front of you |
| E / BLOCK | Raise a wall that enemy soldiers and arrows can't cross (Titans can) |
| R / CHARGE | Run enemies over |
| F | Switch your army between Follow and Attack |

- Merge up from Recruit to Veteran, Champion and **Titan**.
- Fight beside a teammate and a glowing line gives your army +10% damage.
- Knocked out? Fly around the map as a silly ghost until you're back, one second per level.
- With 90 seconds left, the **frenzy** starts and soldiers arrive faster.
- Empty places are filled by computer players.

![A knocked-out hero roaming as a ghost](docs/ghost.jpeg)

![A battle at the yellow base](docs/battle.jpeg)

## Try it

Open `game/Tiny Army Rumble.rbxl` in Roblox Studio and press **Play**.

## How it's built

- `src/server/Sim.luau`: the whole match as plain data, separate from the 3D world, so test matches can run at high speed
- `src/server/Main.luau`: match loop, players, and checks on what players' devices ask for
- `src/server/Bots.luau`: computer players
- `src/server/Arena.luau`: builds the map
- `src/client/`: camera, controls, characters, effects, sound and buttons
- `src/shared/Config.luau`: every balance number in one place
- `tests/`, `tools/`: Python scripts that drive a running Roblox Studio on a Mac

## Testing

In 450 simulated matches between computer players, Yellow won 233, Blue won 211 and 6 were draws. Phone and tablet layouts were checked in Studio's device simulator.

Still to do: testing on a real phone and with several real players.

## Credits

Game direction, design choices and play-testing by Charles Denzel Segovia. Code written with Claude Code. Inspired by hero-and-army custom maps; the characters and names here are original.
