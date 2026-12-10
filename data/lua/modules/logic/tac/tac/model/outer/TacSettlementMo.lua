-- chunkname: @modules/logic/tac/tac/model/outer/TacSettlementMo.lua

module("modules.logic.tac.tac.model.outer.TacSettlementMo", package.seeall)

local TacSettlementMo = pureTable("TacSettlementMo")

function TacSettlementMo:init(sceneId)
	self.sceneId = sceneId
	self.sceneMo = nil
end

function TacSettlementMo:updateInfo(info)
	self.sceneId = info.sceneId
	self.difficultyId = info.difficultyId
	self.finishReason = info.finishReason
	self.settledAt = info.settledAt or 0
	self.pendingOutTokenDelta = info.pendingOutTokenDelta or 0
	self.pendingExpDelta = info.pendingExpDelta or 0
	self.expAfter = info.expAfter or 0
	self.saveSnapshotResult = info.saveSnapshotResult or TacEnum.SaveResult.NoSave

	if self.saveSnapshotResult == TacEnum.SaveResult.NotPass then
		logError("后端存档校验不通过")
	end

	if info.scene and info.scene.sceneId and tonumber(info.scene.sceneId) > 0 then
		if not self.sceneMo then
			self.sceneMo = TacSceneMo.New()

			self.sceneMo:init(info.scene.sceneId)
		end

		self.sceneMo:updateInfo(info.scene)
	end
end

function TacSettlementMo:getSceneMo()
	return self.sceneMo
end

return TacSettlementMo
