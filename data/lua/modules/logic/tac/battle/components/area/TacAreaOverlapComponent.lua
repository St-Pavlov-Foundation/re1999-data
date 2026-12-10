-- chunkname: @modules/logic/tac/battle/components/area/TacAreaOverlapComponent.lua

module("modules.logic.tac.battle.components.area.TacAreaOverlapComponent", package.seeall)

local TacAreaOverlapComponent = class("TacAreaOverlapComponent", QComponent)

function TacAreaOverlapComponent:onInitData()
	self._overlappingActors = {}
	self._overlappingActorSet = {}
	self._nextActors = {}
	self._nextActorSet = {}
	self._campId = nil
	self._filter = {
		overlap = true,
		unsorted = true
	}
end

function TacAreaOverlapComponent:onSetData(campId, relation)
	self._campId = campId
	self._filter.relation = relation
end

function TacAreaOverlapComponent:onRegister()
	self:addEventCb(self.world.actorMgr, TacBattleEvent.OnAliveChessRemove_TacBattle, self._onActorRemoved, self)
end

function TacAreaOverlapComponent:onDisable()
	self:_clearOverlappingActors()

	self._campId = nil
	self._filter.relation = nil

	tabletool.clear(self._overlappingActorSet)
	tabletool.clear(self._nextActors)
	tabletool.clear(self._nextActorSet)
end

function TacAreaOverlapComponent:onRelease()
	self._overlappingActors = nil
	self._overlappingActorSet = nil
	self._nextActors = nil
	self._nextActorSet = nil
	self._campId = nil
	self._filter = nil

	TacAreaOverlapComponent.super.onRelease(self)
end

function TacAreaOverlapComponent:tickPostPhysics()
	local parent = self.parent
	local actors, actorSet = self._overlappingActors, self._overlappingActorSet
	local nextActors, nextSet = self._nextActors, self._nextActorSet

	self.world.targetQuery:collectCircle(self._campId, parent.data.x, parent.data.z, parent.shape.radius, self._filter, nil, nextActors)

	for index = 1, #nextActors do
		nextSet[nextActors[index]] = true
	end

	for index = 1, #nextActors do
		local actor = nextActors[index]

		if not actorSet[actor] then
			actorSet[actor] = true

			table.insert(actors, actor)
			parent:onComponentBeginOverlap(actor)
		end
	end

	for index = 1, #actors do
		local actor = actors[index]

		if actorSet[actor] and not nextSet[actor] then
			actorSet[actor] = nil

			parent:onComponentEndOverlap(actor)
		end
	end

	tabletool.clear(actors)
	tabletool.clear(actorSet)

	self._overlappingActors, self._nextActors = nextActors, actors
	self._overlappingActorSet, self._nextActorSet = nextSet, actorSet
end

function TacAreaOverlapComponent:_onActorRemoved(actor)
	if self._nextActorSet[actor] then
		self._nextActorSet[actor] = nil

		tabletool.removeValue(self._nextActors, actor)
	end

	if self._overlappingActorSet[actor] then
		self._overlappingActorSet[actor] = nil

		tabletool.removeValue(self._overlappingActors, actor)
		self.parent:onComponentEndOverlap(actor)
	end
end

function TacAreaOverlapComponent:_clearOverlappingActors()
	local actors, actorSet, parent = self._overlappingActors, self._overlappingActorSet, self.parent

	for index = 1, #actors do
		local actor = actors[index]

		if actorSet[actor] then
			actorSet[actor] = nil

			parent:onComponentEndOverlap(actor)
		end
	end

	tabletool.clear(actors)
end

return TacAreaOverlapComponent
