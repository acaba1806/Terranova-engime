--[[
	(c) Terranova Incorporated. All rights reserved.
	Physical constants and global parameters for the Terranova engine.
]]

local Constants = {}

-- Gravitational body constants
Constants.GravitationalConstant = 6.67430e-11 -- N*m^2/kg^2
Constants.EarthMass = 5.972e24 -- kg
Constants.EarthRadius = 6.371e6 -- m

-- Approximate sea-level atmosphere parameters
Constants.SeaLevelAirDensity = 1.225 -- kg/m^3
Constants.StandardGravity = 9.80665 -- m/s^2

-- (meters ~= studs)
Constants.DefaultScale = 1 -- 1 meter ~= 1 stud

-- Simulation parameters
Constants.MaxTimeStep = 0.033 -- ~30 Hz
Constants.MinTimeStep = 1e-4
Constants.MaxIntegrationTime = 120 -- seconds

return Constants
