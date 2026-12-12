
const Library = script.Parent
const world = require(Library.world)


local function use<A>(node: world.node<A>)
	world.destroy(node)
end


return use