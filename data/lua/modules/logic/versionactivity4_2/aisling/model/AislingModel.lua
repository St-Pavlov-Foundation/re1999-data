-- chunkname: @modules/logic/versionactivity4_2/aisling/model/AislingModel.lua

module("modules.logic.versionactivity4_2.aisling.model.AislingModel", package.seeall)

local AislingModel = class("AislingModel", BaseModel)

function AislingModel:onInit()
	self._gameMo = nil
end

function AislingModel:reInit()
	self._gameMo = nil
end

function AislingModel:initGame(episodeId)
	if not self._gameMo then
		self._gameMo = AislingGameMo.New()
	end

	return self._gameMo:init(episodeId)
end

function AislingModel:getGameMo()
	return self._gameMo
end

function AislingModel:clearGame()
	self._gameMo = nil
end

function AislingModel:update(dt)
	if not self._gameMo then
		return false, nil, nil, nil, false
	end

	return self._gameMo:update(dt)
end

function AislingModel:setPlayerDirection(direction)
	if not self._gameMo then
		return
	end

	self._gameMo:setPlayerDirection(direction)
end

function AislingModel:getPlayerState()
	if not self._gameMo then
		return AislingEnum.PlayerState.Normal
	end

	return self._gameMo:getPlayerState()
end

function AislingModel:getScore()
	if not self._gameMo then
		return 0
	end

	return self._gameMo:getScore()
end

function AislingModel:getBeanCount()
	if not self._gameMo then
		return 0
	end

	return self._gameMo:getBeanCount()
end

function AislingModel:getLives()
	if not self._gameMo then
		return 0
	end

	return self._gameMo:getLives()
end

function AislingModel:getMaxLives()
	if not self._gameMo then
		return 0
	end

	return self._gameMo:getMaxLives()
end

function AislingModel:isExitOpened()
	if not self._gameMo then
		return false
	end

	return self._gameMo:isExitOpened()
end

function AislingModel:getExitCell()
	if not self._gameMo then
		return nil, nil
	end

	return self._gameMo:getExitCell()
end

function AislingModel:startPlay()
	if not self._gameMo then
		return
	end

	self._gameMo:startPlay()
end

function AislingModel:resetGame()
	if not self._gameMo then
		return false
	end

	return self._gameMo:reset()
end

function AislingModel:getActId()
	return VersionActivity4_2Enum.ActivityId.Aisling
end

function AislingModel:isActOpen(isToast)
	local actId = self:getActId()
	local status, toastId, toastParam
	local actInfoMo = ActivityModel.instance:getActMO(actId)

	if actInfoMo then
		status, toastId, toastParam = ActivityHelper.getActivityStatusAndToast(actId)
	else
		toastId = ToastEnum.ActivityEnd
	end

	if isToast and toastId then
		GameFacade.showToast(toastId, toastParam)
	end

	local result = status == ActivityEnum.ActivityStatus.Normal

	return result
end

AislingModel.instance = AislingModel.New()

return AislingModel
