# Terranova Engine Architecture

(c) Terranova Incorporated. All rights reserved.

## Overview

The Terranova engine is modularised under `ReplicatedStorage/TerranovaEngine`, and each module isolates a specific responsibility of the fall simulation stack:

- `Constants.lua`: maintains shared physics constants and numerical thresholds.
- `QuantumCorrections.lua`: provides quantum and relativistic adjustment helpers.
- `EnvironmentModel.lua`: exposes gravity and atmospheric density lookups.
- `MaterialProperties.lua`: stores reusable aerodynamic presets.
- `NumericalIntegrator.lua`: implements the fourth-order Runge-Kutta integrator.
- `FallPredictor.lua`: coordinates the simulation loop and public API surface.
- `Guards.lua`: centralises validation helpers and safe execution wrappers.
- `Init.lua`: aggregates the public surface used by external scripts.

`ServerScriptService/TerranovaEngine.server.lua` includes a minimal usage example.

## Simulation Flow

1. `PredictFall` receives the initial conditions and object specifications.
2. Material presets resolve into mass, drag coefficient, and cross-sectional area.
3. The RK4 integrator advances the state, sampling gravity and density every step with guardrails for invalid outputs.
4. The loop exits once the object crosses `GroundHeight` or reaches the maximum time.
5. The function returns the time to impact, impact velocity, and sampled trajectory points.

## Extending the Engine

- **Materials**: add new entries to `MaterialProperties.lua` or override per request.
- **Celestial bodies**: substitute alternative constants or author new environment modules.
- **Telemetry**: capture and record additional metrics inside the simulation loop.
- **Guards**: reuse or extend `Guards.lua` when introducing new user-facing entry points.

## Recommended Practices

- Validate behaviour in Roblox Studio using `Play` or `Run` to ensure timings match expectations.
- Tune `RecordEvery` to balance precision versus memory when tracking long trajectories.
- Reduce `TimeStep` for lightweight objects or scenarios dominated by drag.
