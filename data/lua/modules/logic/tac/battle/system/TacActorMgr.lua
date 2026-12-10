-- chunkname: @modules/logic/tac/battle/system/TacActorMgr.lua

module("modules.logic.tac.battle.system.TacActorMgr", package.seeall)

local TacActorMgr = class("TacActorMgr", QComponent)

function TacActorMgr:onInitData()
	self._actorUid = 0
	self._chessGroupId = 0
	self._actorPoolMap = {}
	self._actorList = {}
	self._actorIndexMap = {}
	self._actorDic = {}
	self._areaActorList = {}
	self._nextAreaIndex = nil
	self._characterList = {}
	self._characterIndexMap = {}
	self._aliveCharacterList = {}
	self._aliveCharacterIndexMap = {}
	self.allChessActors = {}
	self._allChessIndexMap = {}
	self.chessCampIds = {}
end

function TacActorMgr:onDisable()
	self:clear()
end

function TacActorMgr:onRelease()
	for index = #self._characterList, 1, -1 do
		self.world.spatialGrid:removeActor(self._characterList[index])
	end

	for index = #self._actorList, 1, -1 do
		self._actorList[index]:release()
	end

	for index = #self.allChessActors, 1, -1 do
		self.allChessActors[index]:release()
	end

	self._actorPoolMap = nil

	tabletool.clear(self._actorList)
	tabletool.clear(self._actorIndexMap)
	tabletool.clear(self._actorDic)
	tabletool.clear(self._areaActorList)
	tabletool.clear(self._characterList)
	tabletool.clear(self._characterIndexMap)
	tabletool.clear(self._aliveCharacterList)
	tabletool.clear(self._aliveCharacterIndexMap)
	tabletool.clear(self.allChessActors)
	tabletool.clear(self._allChessIndexMap)
	tabletool.clear(self.chessCampIds)
end

function TacActorMgr:clear()
	for index = #self._actorList, 1, -1 do
		self:destroyActor(self._actorList[index])
	end

	tabletool.clear(self.chessCampIds)
end

function TacActorMgr:tickPostPhysics_AreaActor(dt)
	local areas = self._areaActorList

	self._nextAreaIndex = 1

	while self._nextAreaIndex <= #areas do
		local actor = areas[self._nextAreaIndex]

		self._nextAreaIndex = self._nextAreaIndex + 1

		actor:tickPostPhysics(dt)
	end

	self._nextAreaIndex = nil
end

function TacActorMgr:_spawnActor(pool, ctorParams, ...)
	self._actorUid = self._actorUid + 1

	local actor = pool:getWithoutEnable(ctorParams, self._actorUid, ...)

	if not actor._attachedToActorGo then
		actor.gameObject.transform:SetParent(self.world.mapMgr.actorGo.transform, true)

		actor._attachedToActorGo = true
	end

	self._actorPoolMap[actor] = pool

	self:_registerBattleActor(actor)

	if actor.tickPostPhysics then
		table.insert(self._areaActorList, actor)
	end

	actor:enable()

	return actor
end

function TacActorMgr:spawnCueActor(x, y, z)
	return self:_spawnActor(self.world.tacPoolMgr.cueActorPool, nil, x, y, z)
end

function TacActorMgr:spawnProjectileActor(spawnParams)
	local projectileType = spawnParams.projectileType
	local pool = self.world.tacPoolMgr:getProjectileActorPool(projectileType)

	return self:_spawnActor(pool, {
		projectileType
	}, spawnParams)
end

function TacActorMgr:spawnBarrierAreaActor(spawnParams)
	local pool = self.world.tacPoolMgr:getAreaActorPool(TacBattleEnum.AreaActorType.Barrier)

	return self:_spawnActor(pool, nil, spawnParams)
end

function TacActorMgr:spawnIntimidationAreaActor(spawnParams)
	local pool = self.world.tacPoolMgr:getAreaActorPool(TacBattleEnum.AreaActorType.Intimidation)

	return self:_spawnActor(pool, nil, spawnParams)
end

function TacActorMgr:spawnMultiHitAreaActor(spawnParams)
	local pool = self.world.tacPoolMgr:getAreaActorPool(TacBattleEnum.AreaActorType.MultiHit)

	return self:_spawnActor(pool, nil, spawnParams)
end

function TacActorMgr:destroyActor(actor)
	local uid = actor.data.uid

	if self._actorDic[uid] ~= actor then
		return
	end

	self:_unregisterBattleActor(actor, uid)

	if actor.tickPostPhysics then
		self:_unregisterAreaActor(actor)
	end

	local isChess = self._characterIndexMap[actor] ~= nil

	if isChess then
		self:_unregisterChessActor(actor)
	end

	self:_recycleActor(actor)

	if isChess then
		self.world:dispatchEvent(TacBattleEvent.OnActorDestroy_TacBattle, actor)
	end
end

function TacActorMgr:_recycleActor(actor)
	local pool = self._actorPoolMap[actor]

	self._actorPoolMap[actor] = nil

	pool:recycle(actor)

	if not actor._attachedToActorGo then
		actor.gameObject.transform:SetParent(self.world.tacPoolMgr.actorPoolGo.transform, true)
	end
end

function TacActorMgr:createChessGroup(x, y, z, campId, chessData)
	self._chessGroupId = self._chessGroupId + 1

	local groupId = self._chessGroupId
	local actors = {}

	for _, position in ipairs(self.world.formationBoard:getActorGroupPositions(x, y, z, chessData)) do
		local data = tabletool.copy(chessData)

		data.groupId = groupId
		data.x, data.y, data.z = position.x, position.y, position.z
		data.groupOffset = Vector3.New(position.x - x, position.y - y, position.z - z)

		table.insert(actors, self:_createChessActor(data.x, data.y, data.z, campId, data))
	end

	if #actors > 0 then
		actors[#actors].runSmokeGroup = actors
	end

	return actors
end

function TacActorMgr:summonChessActor(x, y, z, campId, chessData)
	local actor = self:_createChessActor(x, y, z, campId, chessData)

	self:registerChessActor(actor)
	actor.abilitySystem:activateAbilities()
	actor.ai:enableSelf()

	return actor
end

function TacActorMgr:_createChessActor(x, y, z, campId, chessData)
	self._actorUid = self._actorUid + 1

	local pool = self.world.tacPoolMgr:getChessActorPool(chessData.chessType)
	local actor = pool:getWithoutEnable({
		chessData.chessType
	}, self._actorUid, campId, chessData, x, y, z)

	actor.gameObject.transform:SetParent(self.world.mapMgr.actorGo.transform, true)
	actor:enable()

	self._actorPoolMap[actor] = pool

	return actor
end

function TacActorMgr:addChessActor(chessActor)
	self:_addToIndexedList(self.allChessActors, self._allChessIndexMap, chessActor)
end

function TacActorMgr:removeChessActor(chessActor)
	self:_removeFromIndexedList(self.allChessActors, self._allChessIndexMap, chessActor)
end

function TacActorMgr:registerChessActor(chessActor)
	chessActor.attr:initHp()
	chessActor.gameObject:tickPresentation()

	local campId = chessActor.data.campId

	self:_registerBattleActor(chessActor)
	self:_addToIndexedList(self._characterList, self._characterIndexMap, chessActor)
	self:_addToIndexedList(self._aliveCharacterList, self._aliveCharacterIndexMap, chessActor)
	chessActor.collision:addBody()
	self.world.spatialGrid:addActor(chessActor, chessActor.shape.radius)

	if not tabletool.indexOf(self.chessCampIds, campId) then
		table.insert(self.chessCampIds, campId)
	end

	if campId == TacBattleAssetEnum.CampId.Player then
		self.world.statistics:recordChess(chessActor)
	end

	self.world:dispatchEvent(TacBattleEvent.OnChessCreate_TacBattle, chessActor)
end

function TacActorMgr:removeAliveChess(actor, beforeCleanup, callbackObj)
	if not self._aliveCharacterIndexMap[actor] then
		return false
	end

	self:_removeFromIndexedList(self._aliveCharacterList, self._aliveCharacterIndexMap, actor)
	self.world.spatialGrid:removeActor(actor)

	if beforeCleanup then
		beforeCleanup(callbackObj)
	end

	actor.collision:removeBody()
	self:dispatchEvent(TacBattleEvent.OnAliveChessRemove_TacBattle, actor)

	return true
end

function TacActorMgr:recycleChessActor(actor)
	if self._actorDic[actor.data.uid] == actor then
		self:destroyActor(actor)

		return
	end

	self:_recycleActor(actor)
end

function TacActorMgr:_registerBattleActor(actor)
	self:_addToIndexedList(self._actorList, self._actorIndexMap, actor)

	self._actorDic[actor.data.uid] = actor
end

function TacActorMgr:_unregisterBattleActor(actor, uid)
	self._actorDic[uid] = nil

	self:_removeFromIndexedList(self._actorList, self._actorIndexMap, actor)
end

function TacActorMgr:_unregisterAreaActor(actor)
	local areas = self._areaActorList

	for areaIndex = #areas, 1, -1 do
		if areas[areaIndex] == actor then
			table.remove(areas, areaIndex)

			if self._nextAreaIndex and areaIndex < self._nextAreaIndex then
				self._nextAreaIndex = self._nextAreaIndex - 1
			end

			return
		end
	end
end

function TacActorMgr:_unregisterChessActor(actor)
	self:_removeFromIndexedList(self._characterList, self._characterIndexMap, actor)
	self:removeAliveChess(actor)
end

function TacActorMgr:_addToIndexedList(list, indexMap, item)
	if indexMap[item] then
		return
	end

	local index = #list + 1

	list[index] = item
	indexMap[item] = index
end

function TacActorMgr:_removeFromIndexedList(list, indexMap, item)
	local index = indexMap[item]

	if not index then
		return
	end

	local lastIndex = #list

	if index < lastIndex then
		local lastItem = list[lastIndex]

		list[index] = lastItem
		indexMap[lastItem] = index
	end

	list[lastIndex] = nil
	indexMap[item] = nil
end

function TacActorMgr:getActor(uid)
	return self._actorDic[uid]
end

function TacActorMgr:getAllActorList()
	return self._actorList
end

function TacActorMgr:getCharacterList()
	return self._characterList
end

function TacActorMgr:getAliveCharacterList()
	return self._aliveCharacterList
end

function TacActorMgr:isAliveChess(actor)
	return self._aliveCharacterIndexMap[actor] ~= nil
end

function TacActorMgr:hasAliveChess(campId)
	for _, actor in ipairs(self._aliveCharacterList) do
		if actor.data.campId == campId then
			return true
		end
	end

	return false
end

return TacActorMgr
