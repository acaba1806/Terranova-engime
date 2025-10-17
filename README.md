# Terranova Quantum Physics Engine

(c) 2025 Terranova Incorporated. All rights reserved.

A prototype Roblox Lua physics engine that predicts how objects fall over different distances using realistic physics with light quantum-inspired tweaks. **This is a public demo build and it may still contain bugs or incomplete behaviour, so test carefully before using it in production games.**


## Installation in Roblox Studio

1. Copy the `TerranovaEngine` folder into `ReplicatedStorage` as a ModuleScript bundle (use your preferred sync plugin to import the Lua sources).
2. Insert `TerranovaEngine.server.lua` under `ServerScriptService` and tailor the demo logic to your experience.
3. Keep the folder and module names intact so every `require` call resolves correctly.

## Quick Start

```lua
local TerranovaEngine = require(ReplicatedStorage:WaitForChild("TerranovaEngine"))

local result = TerranovaEngine.PredictFall({
	InitialPosition = Vector3.new(0, 120, 0),
	ObjectSpec = {
		Material = "Aluminum",
		Mass = 30,
	},
})

print("Time:", result.TimeToImpact)
print("Velocity:", result.ImpactVelocity)
```

## Highlights

- Quantum and relativistic micro-adjustments layered over classical gravity.
- Exponential atmospheric density model with variance sampled from vacuum fluctuations.
- Fourth-order Runge-Kutta integrator with timestep clamping for stability.
- Defensive guard layer that validates inputs and wraps core calls in `pcall`.
- Material catalog and aerodynamic parameters that you can extend for your own props.
- Clean API that drops into Roblox server scripts with minimal glue code.

## Known Limitations

- The current build focuses on fall prediction only; sideways motion is not yet modelled.
- Quantum adjustments are approximations meant for gameplay flavour, not scientific proofs.
- Extreme material values or step counts can still produce unstable results—profile your scenes.

## License

Terranova Quantum Physics Engine is released under the [Apache License 2.0](LICENSE).

All intellectual property remains with **Terranova Incorporated**. See `CREDITS.md` for ownership details.
