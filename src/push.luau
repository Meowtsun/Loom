
const Library = script.Parent
const world = require(Library.world)


local function push<A, B>(scope: world.node<A>, node: B)
	if typeof(node) == 'Instance' then
		table.insert(scope.instances, node)

	elseif typeof(node) == 'RBXScriptConnection' then
		table.insert(scope.connections, node)

	else -- probably nodes, just attempt it I guess
		world.forceScopeInto(node)
	end

	return node
end


return push