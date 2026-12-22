
const Library = script.Parent
const world = require(Library.world)


local function peek<A>(node: world.node<A>): A
	return node.cached
end


return peek