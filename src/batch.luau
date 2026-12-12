
const Library = script.Parent
const world = require(Library.world)


local function batch<A>(effect: A)
	const row = world.startBatch()
	const ok, reason = pcall(effect)

	const flushed, flushError = pcall(world.flushQueued, row)

	if not ok and not flushed then
		error(`[Loom]: batch failed: {reason}; flush failed: {flushError}`, 2)
	end
	if not flushed then
		error(flushError, 0)
	end
	if not ok then
		error(`[Loom]: batch failed: {reason}`, 2)
	end
end


return batch