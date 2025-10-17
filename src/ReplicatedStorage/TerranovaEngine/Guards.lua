--[[
	(c) Terranova Incorporated. All rights reserved.
	Safety helpers that provide defensive validation and safe execution wrappers.
]]

local Guards = {}

local function isFiniteNumber(value)
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
end

local function formatLabel(label)
	return label or "value"
end

function Guards.ensureNumber(value, defaultValue, label)
	if isFiniteNumber(value) then
		return value
	end
	warn(string.format("[Terranova] Invalid number for %s. Falling back to %s.", formatLabel(label), tostring(defaultValue)))
	return defaultValue
end

function Guards.ensurePositiveNumber(value, defaultValue, label)
	local numeric = Guards.ensureNumber(value, defaultValue, label)
	if numeric > 0 then
		return numeric
	end
	warn(string.format("[Terranova] Expected positive number for %s. Falling back to %s.", formatLabel(label), tostring(defaultValue)))
	return defaultValue
end

function Guards.ensureInteger(value, defaultValue, label)
	local positive = Guards.ensurePositiveNumber(value, defaultValue, label)
	positive = math.floor(positive + 0.5)
	if positive < 1 then
		positive = 1
	end
	return positive
end

function Guards.ensureVector3(value, defaultValue, label)
	if typeof(value) == "Vector3" then
		local x, y, z = value.X, value.Y, value.Z
		if isFiniteNumber(x) and isFiniteNumber(y) and isFiniteNumber(z) then
			return value
		end
	end
	local fallback = defaultValue or Vector3.new()
	warn(string.format("[Terranova] Invalid Vector3 for %s. Using fallback (%s, %s, %s).", formatLabel(label), tostring(fallback.X), tostring(fallback.Y), tostring(fallback.Z)))
	return fallback
end

function Guards.ensureTable(value, defaultValue, label)
	if typeof(value) == "table" then
		return value
	end
	warn(string.format("[Terranova] Invalid table for %s. Reusing default table reference.", formatLabel(label)))
	return defaultValue or {}
end

function Guards.safeCall(label, callback, ...)
	local ok, result = pcall(callback, ...)
	if not ok then
		warn(string.format("[Terranova] %s failed: %s", label or "SafeCall", tostring(result)))
		return false, nil
	end
	return true, result
end

return Guards
