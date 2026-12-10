-- chunkname: @modules/logic/tac/pve/system/TacPveActorSystem.lua

module("modules.logic.tac.pve.system.TacPveActorSystem", package.seeall)

local TacPveActorSystem = class("TacPveActorSystem", QComponent)
local MergeScaleDuration = 0.5
local MergeScaleSegmentDuration = MergeScaleDuration / 3

function TacPveActorSystem:onInitData()
	self._chessActors = {}
	self.bridgeDataList = {}
	self.formationVisible = false
	self._benchPrewarmCounts = {}
	self._mergeScaleTweenIds = {}
end

function TacPveActorSystem:onEnable()
	local battleWorld = self.world.battleWorld

	self:addEventCb(battleWorld, TacBattleEvent.OnBattlePrepare_TacBattle, self._onBattleStart, self)
end

function TacPveActorSystem:onRelease()
	self:_stopAllMergeScales()

	self._chessActors = nil
	self.bridgeDataList = nil
	self._benchPrewarmCounts = nil
	self._mergeScaleTweenIds = nil
end

function TacPveActorSystem:addBridgeData(bridgeData)
	table.insert(self.bridgeDataList, bridgeData)
	self:_updateBridgeData(bridgeData, TacBattleBridgeComponent.addBridgeData)
end

function TacPveActorSystem:removeBridgeData(bridgeData)
	tabletool.removeValue(self.bridgeDataList, bridgeData)
	self:_updateBridgeData(bridgeData, TacBattleBridgeComponent.removeBridgeData)
end

function TacPveActorSystem:_updateBridgeData(bridgeData, update)
	for _, actors in pairs(self._chessActors) do
		for _, actor in ipairs(actors) do
			if update(actor.bridge, bridgeData) then
				actor.attr:initHp()
			end
		end
	end
end

function TacPveActorSystem:_onBattleStart()
	self:setFormationActorsVisible(false)
end

function TacPveActorSystem:getBenchPrewarmCounts()
	local counts = self._benchPrewarmCounts

	tabletool.clear(counts)

	for _, slot in ipairs(self.world.formation.slots) do
		local chess = slot.chess

		if chess and not self._chessActors[chess.uid] then
			local config = TacOuterConfig.instance:getActorOffsetConfig(chess.chessId, chess.level)
			local uiOffset = config and config.uiOffset

			if uiOffset and uiOffset ~= "" then
				local _, sepCount = string.gsub(uiOffset, "|", "")

				counts[chess.chessId] = (counts[chess.chessId] or 0) + sepCount + 1
			end
		end
	end

	return counts
end

function TacPveActorSystem:getChessActors(chess)
	local actors = self._chessActors[chess.uid]

	if actors then
		return actors
	end

	local x, y, z = 0, 0, 0

	if #chess.gridIds > 0 then
		x, y, z = self.world.battleWorld.formationBoard:getFormationPosition(chess.gridIds)
	end

	local data = {
		chessType = chess.chessId,
		level = chess.level,
		gridIds = chess.gridIds,
		bridgeDataList = self.bridgeDataList
	}

	actors = self.world.battleWorld.actorMgr:createChessGroup(x, y, z, TacBattleAssetEnum.CampId.Player, data)
	self._chessActors[chess.uid] = actors

	for _, actor in ipairs(actors) do
		actor.data:setVisible(#chess.gridIds > 0 and self.formationVisible)
		actor.gameObject:tickPresentation()
	end

	return actors
end

function TacPveActorSystem:getFormationActors()
	local actors = {}

	for _, chess in ipairs(self.world.formation.deployedChess) do
		for _, actor in ipairs(self:getChessActors(chess)) do
			table.insert(actors, actor)
		end
	end

	return actors
end

function TacPveActorSystem:destroyChessActors(chessUid)
	self:_stopMergeScale(chessUid)

	local actors = self._chessActors[chessUid]

	if not actors then
		return
	end

	self._chessActors[chessUid] = nil

	for _, actor in ipairs(actors) do
		self.world.battleWorld.actorMgr:recycleChessActor(actor)
	end
end

function TacPveActorSystem:rebuildChessActors(chess)
	if self._chessActors[chess.uid] then
		self:destroyChessActors(chess.uid)
		self:getChessActors(chess)
	end
end

function TacPveActorSystem:updateChessActors(chess)
	local deployed = #chess.gridIds > 0

	if not deployed and not self._chessActors[chess.uid] then
		return
	end

	local actors = self:getChessActors(chess)

	if deployed then
		local x, y, z = self.world.battleWorld.formationBoard:getFormationPosition(chess.gridIds)

		self:setChessGroupPosition(chess.uid, x, y, z)
	end

	for _, actor in ipairs(actors) do
		actor.data.chessData.gridIds = chess.gridIds

		actor.bridge:refreshBridgeData()
		actor.attr:initHp()
		actor.data:setVisible(deployed and self.formationVisible)
		actor.gameObject:tickPresentation()
	end
end

function TacPveActorSystem:setChessGroupPosition(chessUid, x, y, z)
	for _, actor in ipairs(self._chessActors[chessUid]) do
		local offset = actor.data.chessData.groupOffset

		actor.data:setPosition(x + offset.x, y + offset.y, z + offset.z)
	end
end

function TacPveActorSystem:getChessGroupPosition(chessUid)
	local data = self._chessActors[chessUid][1].data
	local offset = data.chessData.groupOffset

	return data.x - offset.x, data.y - offset.y, data.z - offset.z
end

function TacPveActorSystem:setFormationActorsVisible(visible)
	self.formationVisible = visible

	for _, actor in ipairs(self:getFormationActors()) do
		actor.data:setVisible(visible)
		actor.gameObject:tickPresentation()
	end
end

function TacPveActorSystem:playFormationAnimation(animState)
	for _, actor in ipairs(self:getFormationActors()) do
		actor.animComponent:playAnimation(animState)
	end
end

function TacPveActorSystem:playTechUpgrade(armTypes)
	local played = false

	for _, chess in ipairs(self.world.formation.deployedChess) do
		if armTypes[0] or armTypes[chess.chessId] then
			self:_playChessTechUpgrade(chess)

			played = true
		end
	end

	if played then
		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_youqu_front_buff)
	end
end

function TacPveActorSystem:_playChessTechUpgrade(chess)
	if chess.chessId == TacBattleAssetEnum.ChessType.HeroCommander then
		for _, actor in ipairs(self:getChessActors(chess)) do
			actor.cue:playCue(TacBattleAssetEnum.CueType.ChessUpgrade)
		end

		return
	end

	local battleWorld = self.world.battleWorld
	local center = battleWorld.formationBoard:getGridCenter(chess.gridIds)

	battleWorld.cueSystem:playCue(TacBattleAssetEnum.CueType.TechUpgrade, center.x, center.y, center.z)
end

function TacPveActorSystem:playMergeAnimation(formationUid)
	local actors = self._chessActors[formationUid]

	if not actors then
		return
	end

	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_tangren_chess_buff)
	self:_stopMergeScale(formationUid)

	for _, actor in ipairs(actors) do
		actor.cue:playCue(TacBattleAssetEnum.CueType.ChessMerge)
		actor.gameObject:setSpriteScale(0.8)
	end

	self._mergeScaleTweenIds[formationUid] = ZProj.TweenHelper.DOTweenFloat(0, MergeScaleDuration, MergeScaleDuration, self._onMergeScaleUpdate, self._onMergeScaleFinish, self, formationUid, EaseType.Linear)
end

function TacPveActorSystem:_onMergeScaleUpdate(elapsed, formationUid)
	local actors = self._chessActors and self._chessActors[formationUid]

	if not actors then
		return
	end

	local fromScale, toScale, u

	if elapsed < MergeScaleSegmentDuration then
		fromScale, toScale = 0.8, 1.1679
		u = elapsed / MergeScaleSegmentDuration
	elseif elapsed < MergeScaleSegmentDuration * 2 then
		fromScale, toScale = 1.1679, 0.9
		u = (elapsed - MergeScaleSegmentDuration) / MergeScaleSegmentDuration
	else
		fromScale, toScale = 0.9, 1
		u = (elapsed - MergeScaleSegmentDuration * 2) / MergeScaleSegmentDuration

		if u > 1 then
			u = 1
		end
	end

	local scale = fromScale + (toScale - fromScale) * u * u * (3 - 2 * u)

	for _, actor in ipairs(actors) do
		actor.gameObject:setSpriteScale(scale)
	end
end

function TacPveActorSystem:_onMergeScaleFinish(formationUid)
	self._mergeScaleTweenIds[formationUid] = nil

	local actors = self._chessActors and self._chessActors[formationUid]

	if not actors then
		return
	end

	for _, actor in ipairs(actors) do
		actor.gameObject:setSpriteScale(1)
	end
end

function TacPveActorSystem:_stopMergeScale(formationUid)
	local tweenId = self._mergeScaleTweenIds[formationUid]

	if not tweenId then
		return
	end

	ZProj.TweenHelper.KillById(tweenId, false)

	self._mergeScaleTweenIds[formationUid] = nil

	local actors = self._chessActors[formationUid]

	if actors then
		for _, actor in ipairs(actors) do
			actor.gameObject:setSpriteScale(1)
		end
	end
end

function TacPveActorSystem:_stopAllMergeScales()
	for _, tweenId in pairs(self._mergeScaleTweenIds) do
		ZProj.TweenHelper.KillById(tweenId, false)
	end

	tabletool.clear(self._mergeScaleTweenIds)
end

function TacPveActorSystem:setPreview(isPreview)
	local formationBoard = self.world.battleWorld.formationBoard

	for _, chess in ipairs(self.world.formation.deployedChess) do
		local x, y, z

		if isPreview then
			x, y, z = formationBoard:getPreviewPosition(chess.gridIds, TacBattleAssetEnum.CampId.Player)
		else
			x, y, z = formationBoard:getFormationPosition(chess.gridIds)
		end

		self:setChessGroupPosition(chess.uid, x, y, z)
	end

	self.world.battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy):setPreviewVisible(isPreview)
end

return TacPveActorSystem
