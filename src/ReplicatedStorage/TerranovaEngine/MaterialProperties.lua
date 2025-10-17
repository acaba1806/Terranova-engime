--[[
	(c) Terranova Incorporated. All rights reserved.
	Common material presets used to estimate aerodynamic coefficients and densities.
]]

local MaterialProperties = {}

local DEFAULTS = {
	Generic = {
		Density = 7800, -- kg/m^3 (steel approximation)
		DragCoefficient = 0.47, -- sphere
		CrossSection = 0.05, -- m^2
	},
	CarbonFiber = {
		Density = 1750,
		DragCoefficient = 0.22,
		CrossSection = 0.035, -- m^2
	},
	Aluminum = {
		Density = 2700,
		DragCoefficient = 0.47,
		CrossSection = 0.04, -- m^2
	},
	Wood = {
		Density = 600,
		DragCoefficient = 0.8,
		CrossSection = 0.06, -- m^2
	},
	Foam = {
		Density = 50,
		DragCoefficient = 1.1,
		CrossSection = 0.1, -- m^2
	},
}

function MaterialProperties.Get(name)
	return DEFAULTS[name] or DEFAULTS.Generic
end

return MaterialProperties
