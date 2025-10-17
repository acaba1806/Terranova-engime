--[[
	(c) Terranova Incorporated. All rights reserved.
	Primary free-fall prediction module with advanced corrections.
]]

local Constants = require(script.Parent.Constants)
local EnvironmentModel = require(script.Parent.EnvironmentModel)
local MaterialProperties = require(script.Parent.MaterialProperties)
local NumericalIntegrator = require(script.Parent.NumericalIntegrator)
local Guards = require(script.Parent.Guards)

local FallPredictor = {}



local DEFAULT_GRAVITY_VECTOR = Vector3.new(0, -Constants.StandardGravity, 0)

local function resolveObjectSpec(spec)
	spec = Guards.ensureTable(spec, {}, "ObjectSpec")

	local materialName = spec.Material or "Generic"
	local materialData = MaterialProperties.Get(materialName) or MaterialProperties.Get("Generic")
	materialData = Guards.ensureTable(materialData, MaterialProperties.Get("Generic"), "MaterialProperties")

	local massDefault = materialData.Density * materialData.CrossSection
	local dragDefault = materialData.DragCoefficient
	local crossSectionDefault = materialData.CrossSection

	return {
		Mass = Guards.ensurePositiveNumber(spec.Mass or massDefault, massDefault, "ObjectSpec.Mass"),
		DragCoefficient = Guards.ensurePositiveNumber(spec.DragCoefficient or dragDefault, dragDefault, "ObjectSpec.DragCoefficient"),
		CrossSection = Guards.ensurePositiveNumber(spec.CrossSection or crossSectionDefault, crossSectionDefault, "ObjectSpec.CrossSection"),
		Material = materialName,
	}
end

local function buildConfig(config)
	config = Guards.ensureTable(config, {}, "SimulationConfig")

	local timeStep = Guards.ensurePositiveNumber(config.TimeStep or 0.01, 0.01, "SimulationConfig.TimeStep")
	timeStep = math.clamp(timeStep, Constants.MinTimeStep, Constants.MaxTimeStep)

	local maxTime = Guards.ensurePositiveNumber(config.MaxTime or Constants.MaxIntegrationTime, Constants.MaxIntegrationTime, "SimulationConfig.MaxTime")
	maxTime = math.min(maxTime, Constants.MaxIntegrationTime)

	local groundHeight = Guards.ensureNumber(config.GroundHeight or 0, 0, "SimulationConfig.GroundHeight")
	local recordEvery = Guards.ensureInteger(config.RecordEvery or 5, 5, "SimulationConfig.RecordEvery")

	return {
		TimeStep = timeStep,
		MaxTime = maxTime,
		GroundHeight = groundHeight,
		RecordEvery = recordEvery,
	}
end

local function computeAcceleration(objectSpec, position, velocity)
	position = Guards.ensureVector3(position, Vector3.new(), "State.Position")
	velocity = Guards.ensureVector3(velocity, Vector3.new(), "State.Velocity")

	local gravityOk, gravityVector = Guards.safeCall("EnvironmentModel.ComputeGravity", EnvironmentModel.ComputeGravity, position)
	if not gravityOk then
		gravityVector = DEFAULT_GRAVITY_VECTOR
	end
	gravityVector = Guards.ensureVector3(gravityVector, DEFAULT_GRAVITY_VECTOR, "GravityVector")

	local densityOk, density = Guards.safeCall("EnvironmentModel.ComputeAirDensity", EnvironmentModel.ComputeAirDensity, position)
	if not densityOk then
		density = Constants.SeaLevelAirDensity
	end
	density = Guards.ensurePositiveNumber(density or Constants.SeaLevelAirDensity, Constants.SeaLevelAirDensity, "AirDensity")

	local speed = velocity.Magnitude
	local dragDir = speed > 0 and -velocity.Unit or Vector3.zero
	local dragMagnitude = 0.5 * density * speed * speed * objectSpec.DragCoefficient * objectSpec.CrossSection
	local dragForce = dragDir * dragMagnitude

	local totalForce = dragForce + (gravityVector * objectSpec.Mass)
	local acceleration = totalForce / objectSpec.Mass

	return acceleration
end

function FallPredictor.PredictFall(params)
	assert(typeof(params) == "table", "Simulation parameters must be provided as a table.")
	assert(params.InitialPosition, "InitialPosition is required.")

	local objectSpec = resolveObjectSpec(params.ObjectSpec)
	local config = buildConfig(params.SimulationConfig)

	local initialPosition = Guards.ensureVector3(params.InitialPosition, Vector3.new(), "InitialPosition")
	local initialVelocity = Guards.ensureVector3(params.InitialVelocity or Vector3.new(), Vector3.new(), "InitialVelocity")

	local state = {
		Position = initialPosition,
		Velocity = initialVelocity,
		Time = 0,
	}

	local trajectory = {}
	local sampleCounter = 0

	local function accelerationFunc(position, velocity)
		return computeAcceleration(objectSpec, position, velocity)
	end

	while state.Time < config.MaxTime do
		if state.Position.Y <= config.GroundHeight then
			break
		end

		local stepSuccess, newState = Guards.safeCall("NumericalIntegrator.RK4", NumericalIntegrator.RK4, state, state.Velocity, accelerationFunc, config.TimeStep)
		if not stepSuccess or typeof(newState) ~= "table" then
			warn("[Terranova] Numerical integration step failed. Aborting simulation loop.")
			break
		end

		newState.Position = Guards.ensureVector3(newState.Position, state.Position, "Integrator.Position")
		newState.Velocity = Guards.ensureVector3(newState.Velocity, state.Velocity, "Integrator.Velocity")
		newState.Time = Guards.ensureNumber(newState.Time, state.Time, "Integrator.Time")

		if newState.Time <= state.Time then
			warn("[Terranova] Numerical integration did not progress time. Terminating early to avoid a stall.")
			break
		end

		state = newState

		sampleCounter = sampleCounter + 1
		if sampleCounter >= config.RecordEvery then
			table.insert(trajectory, {
				Time = state.Time,
				Position = state.Position,
				Velocity = state.Velocity,
			})
			sampleCounter = 0
		end
	end

	local impactVelocity = Guards.ensureNumber(state.Velocity.Magnitude, 0, "ImpactVelocity")

	return {
		TimeToImpact = state.Time,
		ImpactVelocity = impactVelocity,
		Trajectory = trajectory,
		ObjectSpec = objectSpec,
		Config = config,
	}
end

return FallPredictor
