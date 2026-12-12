
const Library = script.Parent
const world = require(Library.world)

export type warp = any


local function warp<A> (effect: A): warp
	local parent = world.getScope()
	local node = world.scope()

	if parent and parent.children then
		parent.children[node] = true
	end

	node.untracked = true
	node.effect = effect
	world.evaluate(node)

	return node
end


return warp