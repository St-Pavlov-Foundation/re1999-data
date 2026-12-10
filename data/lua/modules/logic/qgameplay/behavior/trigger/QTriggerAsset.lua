-- chunkname: @modules/logic/qgameplay/behavior/trigger/QTriggerAsset.lua

module("modules.logic.qgameplay.behavior.trigger.QTriggerAsset", package.seeall)

local QTriggerAsset = class("QTriggerAsset")

function QTriggerAsset:ctor()
	self.triggers = nil
end

return QTriggerAsset
