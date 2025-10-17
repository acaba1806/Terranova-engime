--[[
	(c) Terranova Incorporated. All rights reserved.
	Planetary environment modelling helpers for the Terranova engine.
]]

local Constants = require(script.Parent.Constants)
local QuantumCorrections = require(script.Parent.QuantumCorrections)
local Guards = require(script.Parent.Guards)

local EnvironmentModel = {}

local function computeBaseGravityMagnitude(altitudeMeters)
	local radius = math.max(Constants.EarthRadius + altitudeMeters, 1)
	local gravity = (Constants.GravitationalConstant * Constants.EarthMass) / (radius ^ 2)
	return gravity
end

-- Returns a gravity vector that includes quantum correction adjustments
function EnvironmentModel.ComputeGravity(position)
	position = Guards.ensureVector3(position, Vector3.new(), "Environment.ComputeGravity.Position")
	local altitude = position.Y * Constants.DefaultScale
	local baseGravity = computeBaseGravityMagnitude(altitude)
	local correctedGravity, epsilon = QuantumCorrections.ApplyGravitationalCorrection(baseGravity, altitude)

	local gravityVector = Vector3.new(0, -correctedGravity, 0)
	return gravityVector, epsilon
end

-- Atmospheric density decays exponentially with altitude with quantum variance injected.
function EnvironmentModel.ComputeAirDensity(position)
	position = Guards.ensureVector3(position, Vector3.new(), "Environment.ComputeAirDensity.Position")
	local altitude = position.Y * Constants.DefaultScale
	local density = Constants.SeaLevelAirDensity * math.exp(-altitude / 8500)
	local corrected, variance = QuantumCorrections.ComputeDensityVariance(density, altitude)
	return math.max(corrected, 0), variance
end

return EnvironmentModel
