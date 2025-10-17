--[[
	(c) Terranova Incorporated. All rights reserved.
	Approximate quantum and relativistic corrections used by the Terranova engine.
	These helpers are tuned for high-fidelity gameplay simulations, not scientific accuracy.
]]

local Constants = require(script.Parent.Constants)

local QuantumCorrections = {}

-- Lightweight empirical adjustments inspired by quantum field theory.
local LAMBDA_SCALE = 1.6e-35 -- approximate Planck scale
local PLANCK_CONSTANT = 6.62607015e-34 -- J*s
local LIGHT_SPEED = 299792458 -- m/s

-- Quantum gravity correction: g' = g * (1 + epsilon)
-- epsilon depends on the gravitational potential and Planck-scale radius.
function QuantumCorrections.ApplyGravitationalCorrection(gravityMagnitude, altitudeMeters)
	local radius = Constants.EarthRadius + altitudeMeters
	local potential = (Constants.GravitationalConstant * Constants.EarthMass) / math.max(radius, 1)
	local epsilon = (PLANCK_CONSTANT * potential) / (LIGHT_SPEED ^ 2 * radius / LAMBDA_SCALE)
	epsilon = math.clamp(epsilon * 1e-30, -1e-3, 1e-3)
	return gravityMagnitude * (1 + epsilon), epsilon
end

-- Atmospheric density perturbation influenced by vacuum fluctuations.
function QuantumCorrections.ComputeDensityVariance(density, altitudeMeters)
	local factor = math.exp(-altitudeMeters / 8000)
	local variance = density * factor * 4e-5
	return density + variance, variance
end

return QuantumCorrections
