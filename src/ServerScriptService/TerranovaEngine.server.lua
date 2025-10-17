--[[
	(c) Terranova Incorporated. All rights reserved.
	Example script that consumes the Terranova engine from ServerScriptService.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TerranovaEngine = require(ReplicatedStorage:WaitForChild("TerranovaEngine"))

local function demo()
	local initialHeight = 150 -- studs
	local object = Instance.new("Part")
	object.Name = "TerranovaProbe"
	object.Size = Vector3.new(2, 2, 2)
	object.Position = Vector3.new(0, initialHeight, 0)
	object.Anchored = true
	object.Parent = workspace

	local success, result = pcall(TerranovaEngine.PredictFall, {
		InitialPosition = object.Position,
		InitialVelocity = Vector3.new(0, 0, 0),
		ObjectSpec = {
			Material = "CarbonFiber",
			Mass = 45, -- kg
		},
		SimulationConfig = {
			TimeStep = 0.01,
			GroundHeight = 1,
			MaxTime = 30,
			RecordEvery = 3,
		},
	})

	if not success then
		warn("[Terranova] PredictFall failed:", result)
		return
	end

	print("[Terranova] Estimated fall time:", result.TimeToImpact, "s")
	print("[Terranova] Impact velocity:", result.ImpactVelocity, "m/s")
	print("[Terranova] Samples recorded:", #result.Trajectory)
end

demo()
