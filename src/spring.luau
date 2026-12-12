

const RunService = game:GetService('RunService')
const Library = script.Parent

const close = require(Library.close)
const scope = require(Library.scope)
const use = require(Library.use)
const world = require(Library.world)
const mathutils = require(Library.mathutils)


type components = { number }
type entry = {
	velocity: components,
	kind: string,
	value: components,
}


local function assertPropertySet(property, value, scope)
	if typeof(property) ~= typeof(value) then
		close(scope)
		error(`[Loom]: "Loom.spring()" expected {typeof(property)}, got {typeof(value)}`, 0)
	end
end


local function spring(instance: Instance, speed: number, damp: number, properties: () -> {[string]: any})
	world.assertContainerScope()

	local entries = { } :: { [string]: entry }
	local goals = { } :: { [string]: any }
	local nextAnimationID = 0

	const ratio = math.clamp(damp, 4e-2, 1)
	const omega = speed

	local this
	this = scope(function()
		nextAnimationID += 1

		const animationID = nextAnimationID
		goals = properties()
		if goals == nil then
			error('[Loom]: goals can not be nil')
		end

		use(RunService.Heartbeat:Connect(function(deltaTime: number)
			if nextAnimationID ~= animationID then
				return
			end

			const elapsed = math.min(deltaTime, 1/ 60)
			const stepCount = math.max(1, math.ceil(elapsed * 60))
			const stepTime = elapsed / stepCount

			for property: string, target in goals do
				const components = mathutils.getComponentsFrom(target)

				-- Handle unsupported type, no spring for it
				if components == nil then
					assertPropertySet(instance[property], target, this)
					entries[property] = nil
					instance[property] = target
					continue
				end

				local entry = entries[property]

				if entry == nil or entry.kind ~= typeof(target) then
					entry = {
						kind = typeof(target),
						value = mathutils.getComponentsFrom(instance[property])
							or table.clone(components),
						velocity = { },
					}

					entries[property] = entry
				end

				for index, goal: number in components do
					local position = entry.value[index] or goal
					local velocity = entry.velocity[index] or 0

					for step = 1, stepCount do
						local nextPosition
						nextPosition, velocity = mathutils.advance(position, velocity, goal, omega, ratio, stepTime)

						-- A color stays between its value and its goal.
						if entry.kind == 'Color3' then
							nextPosition = math.clamp(nextPosition, math.min(position, goal), math.max(position, goal))
							if nextPosition == position or nextPosition == goal then
								velocity = 0
							end
						end
						position = nextPosition
					end

					-- Ignore the final pixel of spring travel.
					const onPixelOffset = (entry.kind == 'UDim' or entry.kind == 'UDim2') and index % 2 == 0
					if onPixelOffset and math.abs(goal - position) <= 1 and math.abs(velocity) <= omega then
						position = goal
						velocity = 0
					end

					entry.value[index] = position
					entry.velocity[index] = velocity
				end

				instance[property] = mathutils.buildComponentsFrom(entry.kind, entry.value)
			end
		end))

	end)
end


return spring