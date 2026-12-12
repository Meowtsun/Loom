
const Library = script.Parent
const world = require(Library.world)


local function effect<A>(effect: A)
	world.assertScope()
	local node = world.effect()

	node.effect = effect
	world.evaluate(node)
end


return effect