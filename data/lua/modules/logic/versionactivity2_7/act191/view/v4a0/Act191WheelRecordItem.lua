-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelRecordItem.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelRecordItem", package.seeall)

local Act191WheelRecordItem = class("Act191WheelRecordItem", ListScrollCell)

function Act191WheelRecordItem:init(go)
	self.txtDesc = gohelper.findChildText(go, "")
end

function Act191WheelRecordItem:onUpdateMO(logMo)
	local reward = logMo.reward
	local type = reward.type
	local txt = luaLang("act191rewardlog_" .. tostring(type))

	if type == Activity191Enum.WheelRewardType.Hero then
		local heroCo = Activity191Config.instance:getRoleCoByNativeId(reward.heroId, 1)

		self.txtDesc.text = GameUtil.getSubPlaceholderLuaLangOneParam(txt, heroCo.name)
	elseif type == Activity191Enum.WheelRewardType.Enhance then
		local enhanceCo = Activity191Config.instance:getEnhanceCo(Activity191Model.instance:getActId(), reward.enhanceId)

		self.txtDesc.text = GameUtil.getSubPlaceholderLuaLangOneParam(txt, enhanceCo.name)
	else
		self.txtDesc.text = GameUtil.getSubPlaceholderLuaLangOneParam(txt, reward.coin)
	end
end

return Act191WheelRecordItem
