--[[
	(c) Terranova Incorporated. All rights reserved.
	Entry point for the Terranova Quantum Physics engine.
]]

local FallPredictor = require(script.FallPredictor)
local EnvironmentModel = require(script.EnvironmentModel)
local Constants = require(script.Constants)
local MaterialProperties = require(script.MaterialProperties)
local Guards = require(script.Guards)

local TerranovaEngine = {}

TerranovaEngine.Constants = Constants
TerranovaEngine.Materials = MaterialProperties
TerranovaEngine.Environment = EnvironmentModel
TerranovaEngine.Fall = FallPredictor
TerranovaEngine.Guards = Guards

function TerranovaEngine.PredictFall(request)
	return FallPredictor.PredictFall(request)
end

return TerranovaEngine
