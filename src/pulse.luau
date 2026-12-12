const RunService = game:GetService('RunService')
const Library = script.Parent

const scope = require(Library.scope)
const use = require(Library.use)
const world = require(Library.world)
const close = require(Library.close)
const mathutils = require(Library.mathutils)

type components = { number }
type entry = {
	start: components,
	rest: components,
	peak: components,
	kind: string,
}


local function assertPropertySet(property, value, scope)
	if typeof(property) ~= typeof(value) then
		close(scope)
		error(`[Loom]: "Loom.spring()" expected {typeof(property)}, got {typeof(value)}`, 0)
	end
end


local function pulse(instance: Instance, speed: number, damp: number, properties: () -> {[string]: any})
	world.assertContainerScope()

	const speed = math.clamp(speed, 4e-2, math.huge)
	const ratio = math.clamp(damp, 4e-2, 1)
	local nextAnimationID = 0

	local goals = { } :: { [string]: any }
	local rest = { } :: { [string]: any }
	local node: world.node<any>

	node = scope(function()
		nextAnimationID += 1

		local channels = { } :: { [string]: entry }
		const animationID = nextAnimationID
		goals = properties()
		if goals == nil then
			error('[Loom]: goals can not be nil')
		end

		for property, target in goals do
			const peak = mathutils.getComponentsFrom(target)
			const current = instance[property]

			assertPropertySet(current, target, node)
			if rest[property] == nil then
				rest[property] = current
			end

			channels[property] = {
				start = mathutils.getComponentsFrom(current),
				rest = mathutils.getComponentsFrom(rest[property]),
				peak = peak,
				kind = typeof(target),
			}
		end

		for property, original in rest do
			if channels[property] == nil then
				instance[property] = original
				rest[property] = nil
			end
		end

		local t, velocity = 0, 0
		local goal = 1

		local connection
		connection = RunService.Heartbeat:Connect(function(deltaTime: number)
			if nextAnimationID ~= animationID then
				return
			end

			const elapsed = math.min(deltaTime, 0.1)
			const stepCount = math.max(1, math.ceil(elapsed * math.max(60, speed * 3)))
			const stepTime = elapsed / stepCount

			for step = 1, stepCount do
				t, velocity = mathutils.advance(t, velocity, goal, speed, ratio, stepTime)
				if goal == 1 and t >= 0.999 then
					t, velocity, goal = 1, 0, 0
					break

				elseif goal == 0 and t <= 0.001 then
					t, velocity = 0, 0
					connection:Disconnect()
					break
				end
			end

			for property, channel in channels do
				if t == 0 and goal == 0 then
					instance[property] = rest[property]
				else
					local values = { } :: components
					const origin = if goal == 1
						then channel.start
						else channel.rest

					for index, base in origin do
						local value = base + (channel.peak[index] - base) * t
						values[index] = if channel.kind == 'Color3' then math.clamp(value, 0, 1) else value
					end

					instance[property] = mathutils.buildComponentsFrom(channel.kind, values)
				end
			end
		end)

		use(connection)
	end)

end

return pulse