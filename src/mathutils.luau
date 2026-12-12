type components = { number }

local function getComponentsFrom(value: any): components?
	const kind = typeof(value)

	if kind == 'number' then
		return { value }

	elseif kind == 'UDim2' then
		return { value.X.Scale, value.X.Offset, value.Y.Scale, value.Y.Offset }

	elseif kind == 'Vector2' then
		return { value.X, value.Y }

	elseif kind == 'Color3' then
		return { value.R, value.G, value.B}

	elseif kind == 'UDim' then
		return { value.Scale, value.Offset }

	elseif kind == 'Vector3' then
		return { value.X, value.Y, value.Z }
	end
end


local function buildComponentsFrom(kind: string, value: components): any
	if kind == 'number' then
		return value[1]

	elseif kind == 'Vector2' then
		return Vector2.new(value[1], value[2])

	elseif kind == 'Color3' then
		return Color3.new(value[1], value[2], value[3])

	elseif kind == 'UDim' then
		return UDim.new(value[1], value[2])

	elseif kind == 'UDim2' then
		return UDim2.new(value[1], value[2], value[3], value[4])

	elseif kind == 'Vector3' then
		return Vector3.new(value[1], value[2], value[3])
	end
end


local function advance(position, velocity, goal, omega, ratio, dt)
	velocity += (omega * omega * (goal - position) - 2 * ratio * omega * velocity) * dt
	return position + velocity * dt, velocity
end

return {
	getComponentsFrom = getComponentsFrom,
	buildComponentsFrom = buildComponentsFrom,
	advance = advance,
}