
type connection = RBXScriptConnection
export type node<A> = {
	cached: A,

	connections: { connection },
	instances: { Instance },

	outgoing: { [node<A>]: true },
	incoming: { [node<A>]: true },
	children: { [node<A>]: true },
	effect: (A) -> (A),

	queued: boolean,
	untracked: boolean,
}


local scopes  = { } :: { node<any> }
local depth = 0
local batching = 0

local World = { }


function ycall<A, B>(fn: (A) -> (B), arg: A): B
	const thread = coroutine.create(fn)

	const ok, result = coroutine.resume(thread, arg)
	if not ok then
		return false, result
	end

	if coroutine.status(thread) ~= 'dead' then
		coroutine.close(thread)
		return false, debug.traceback(thread, '[Loom]: attempted to yield in reactive scope')
	end

	return true, result
end


function World.source<A>(value: A): node<A>
	return {
		cached = value,
		queued = false,
		outgoing = {
			--[[
				[node]: true,
				...
			]]
		}
	}
end


function World.scope<A>(): node<A>
	return {
		queued = false,
		incoming = {
			--[[
				[node]: true,
				...
			]]
		},

		connections = { },
		instances = { },
		children = { },
	}
end


function World.node<A>(): node<A>
	return {
		queued = false,
		outgoing = {
			--[[
				[node]: true,
				...
			]]
		},

		incoming = {
			--[[
				[node]: true,
				...
			]]
		},
	}
end


function World.effect<A>(): node<A>
	return {
		queued = false,
		incoming = {
			--[[
				[node]: true,
				...
			]]
		},
	}
end


function World.getScope(level: number?): node<any>
	const offset = level or 0
	return scopes[depth - offset]
end


function World.pushScope(scope: node<any>)
	const level = depth + 1
	depth = level
	scopes[depth] = scope
end


function World.popScope()
	const level = depth
	depth -= 1
	scopes[level] = nil
end


function World.assertScope(level: number?)
	const scope = World.getScope(level)
	if scope == nil then
		error('[Loom]: attempted to use function outside reactive scope')
	end
end


function World.assertContainerScope(level: number?)
	World.assertScope(level)

	const node = World.getScope()
	if node.children == nil then
		error('[Loom]: function only allowed inside "Loom.warp()" or "Loom.scope()"')
	end
end


function World.linkNodes(root: node<any>, branch: node<any>)
	root.outgoing[branch] = true
	branch.incoming[root] = true

	if root.children and branch.connections ~= nil then
		root.children[branch] = true
	end
end


function World.pushScopeInto(node: node<any>, level: number?)
	const scope = World.getScope(level)
	if scope and scope.effect and not scope.untracked then
		World.linkNodes(node, scope)
	end
end


function World.forceScopeInto(node: node<any>, level: number?)
	const scope = World.getScope(level)
	if scope and scope.effect then
		World.linkNodes(node, scope)
	end
end


function World.unlinkIncoming(node: node<any>)
	if node.incoming == nil then
		return
	end


	for parent: node<any> in node.incoming do
		parent.outgoing[node] = nil
	end

	table.clear(node.incoming)
end


function World.unlinkOutgoing(node: node<any>)
	if node.outgoing == nil then
		return
	end

	for child: node<any> in node.outgoing do
		child.incoming[node] = nil
	end

	table.clear(node.outgoing)
end


function World.clearConnections(node: node<any>)
	if node.connections == nil then
		return -- is not correct node
	end

	for _, connection in node.connections do
		connection:Disconnect()
	end

	table.clear(node.connections)
end


function World.clearInstances(node: node<any>)
	if node.instances == nil then
		return -- is not correct node
	end

	for _, instance in node.instances do
		instance:Destroy()
	end

	table.clear(node.instances)
end


function World.cleanupChildren(node: node<any>)
	if node.children == nil then
		return
	end

	for child in node.children do
		World.destroy(child)
	end

	table.clear(node.children)
end


local updates = { } :: { node<any> }
local row = 0


local function runNode(node)
	if node.effect and World.evaluate(node) then
		World.queueOutgoingOf(node)
	end
end


local function processQueue(from: number)
	local firstError: string
	local failed = false
	local index = from + 1

	while index <= row do
		local node = updates[index]
		updates[index] = nil

		local ok, reason = pcall(runNode, node)
		if not ok then
			node.queued = false
			if not failed then
				failed = true
				firstError = reason
			end
		end

		index += 1
	end

	row = from

	if failed then
		error(firstError, 0)
	end
end


function World.queueOutgoingOf(node: node<any>)
	if node.outgoing == nil then
		return -- nothing to queue
	end

	local head = row

	for child: node<any> in node.outgoing do
		if child.queued == false then
			child.queued = true

			head += 1
			updates[head] = child
		end
	end

	row = head
end



function World.updateOutgoingOf(root: node<any>)
	const from = row
	World.queueOutgoingOf(root)
	if batching == 0 then
		processQueue(from)
	end
end

function World.startBatch()
	batching += 1
	return row
end


function World.flushQueued(from: number)
	batching -= 1

	if batching > 0 then
		return -- only flush if everything flush
	end

	processQueue(from)
end


function World.evaluate(node: node<any>)
	const cached = node.cached

	World.unlinkIncoming(node)
	World.clearConnections(node)
	World.clearInstances(node)
	World.cleanupChildren(node)

	World.pushScope(node)
	;	const ok, incoming = ycall(node.effect, cached)
	World.popScope()

	if not ok then
		error(incoming, 3)
	end

	node.cached = incoming
	node.queued = false
	return cached ~= incoming
end


function World.destroy(node: node<any>)
	World.unlinkOutgoing(node)
	World.unlinkIncoming(node)
	World.clearConnections(node)
	World.clearInstances(node)
	World.cleanupChildren(node)
end


return World