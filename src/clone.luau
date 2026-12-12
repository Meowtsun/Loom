
const Library = script.Parent
const world = require(Library.world)
const use = require(Library.use)


local function clone<A>(instance: A): A
	const built = instance:Clone()
	return use(built)
end


return clone