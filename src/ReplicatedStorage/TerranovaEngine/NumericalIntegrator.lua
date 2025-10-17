--[[
	(c) Terranova Incorporated. All rights reserved.
	High-precision numerical integrators for trajectory simulation.
]]

local Constants = require(script.Parent.Constants)
local Guards = require(script.Parent.Guards)

local NumericalIntegrator = {}

local ZERO_VECTOR = Vector3.new()

local function clamp(value, lower, upper)
	if value < lower then
		return lower
	elseif value > upper then
		return upper
	else
		return value
	end
end

local function clampTimeStep(dt)
	return clamp(dt, Constants.MinTimeStep, Constants.MaxTimeStep)
end

local function sampleAcceleration(accelerationFunc, position, velocity, t)
	local success, acceleration = Guards.safeCall("Acceleration function", accelerationFunc, position, velocity, t)
	if not success then
		return ZERO_VECTOR
	end
	return Guards.ensureVector3(acceleration, ZERO_VECTOR, "Acceleration")
end

-- Expect accelerationFunc(position, velocity, dt) -> acceleration Vector3
function NumericalIntegrator.RK4(state, velocity, accelerationFunc, dt)
	dt = clampTimeStep(dt)
	state = Guards.ensureTable(state, {}, "Integrator.State")
	local originPosition = Guards.ensureVector3(state.Position, ZERO_VECTOR, "Integrator.State.Position")
	local originVelocity = Guards.ensureVector3(velocity, ZERO_VECTOR, "Integrator.InputVelocity")
	local originTime = Guards.ensureNumber(state.Time or 0, 0, "Integrator.State.Time")

	local half = dt * 0.5
	local k1Vel = sampleAcceleration(accelerationFunc, originPosition, originVelocity, 0) * dt
	local k1Pos = originVelocity * dt

	local k2Vel = sampleAcceleration(accelerationFunc, originPosition + k1Pos * 0.5, originVelocity + k1Vel * 0.5, half) * dt
	local k2Pos = (originVelocity + k1Vel * 0.5) * dt

	local k3Vel = sampleAcceleration(accelerationFunc, originPosition + k2Pos * 0.5, originVelocity + k2Vel * 0.5, half) * dt
	local k3Pos = (originVelocity + k2Vel * 0.5) * dt

	local k4Vel = sampleAcceleration(accelerationFunc, originPosition + k3Pos, originVelocity + k3Vel, dt) * dt
	local k4Pos = (originVelocity + k3Vel) * dt

	local newVelocity = originVelocity + (k1Vel + 2 * k2Vel + 2 * k3Vel + k4Vel) / 6
	local newPosition = originPosition + (k1Pos + 2 * k2Pos + 2 * k3Pos + k4Pos) / 6

	return {
		Position = Guards.ensureVector3(newPosition, originPosition, "Integrator.Result.Position"),
		Velocity = Guards.ensureVector3(newVelocity, originVelocity, "Integrator.Result.Velocity"),
		Time = Guards.ensureNumber(originTime + dt, originTime, "Integrator.Result.Time"),
	}
end

return NumericalIntegrator
