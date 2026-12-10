-- chunkname: @modules/logic/vertinuiswitch/model/VertinStyleMo.lua

module("modules.logic.vertinuiswitch.model.VertinStyleMo", package.seeall)

local VertinStyleMo = class("VertinStyleMo")

function VertinStyleMo:initMo(co)
	self.id = co.id
	self.co = co
	self.itemCo = ItemModel.instance:getItemConfig(MaterialEnum.MaterialType.Item, co.itemId)
end

function VertinStyleMo:isUse()
	return self.id == VertinUISwitchModel.instance:getUseStyleId()
end

function VertinStyleMo:isUnlock()
	if self:isDefault() then
		return true
	end

	local hasCount = ItemModel.instance:getItemCount(self.co.itemId)

	return hasCount > 0
end

function VertinStyleMo:getRare()
	return self.itemCo and self.itemCo.rare or 3
end

function VertinStyleMo:isDefault()
	return self.co.defaultUnlock == true
end

function VertinStyleMo:getConfig()
	return self.co
end

function VertinStyleMo:getItemConfig()
	return self.itemCo
end

function VertinStyleMo:getObtainTime()
	if not self:isUnlock() then
		return
	end

	local timestamp

	if self:isDefault() then
		local info = PlayerModel.instance:getPlayinfo()

		timestamp = info and info.registerTime
	else
		local itemMo = ItemModel.instance:getById(self.co.itemId)

		timestamp = itemMo and itemMo.lastUpdateTime
	end

	if string.nilorempty(timestamp) then
		return
	end

	local timeStr = timestamp and TimeUtil.timestampToString3(ServerTime.timeInLocal(timestamp / 1000))

	return string.format(luaLang("receive_time"), timeStr)
end

function VertinStyleMo:canJump()
	local sourceTables = MainSceneSwitchConfig.instance:getItemSource(self.itemCo.id)

	for i, sourceTable in ipairs(sourceTables) do
		local cantJumpTips, toastParamList = MainSceneSwitchModel._getCantJump(sourceTable)

		if not cantJumpTips then
			return true
		end
	end

	return false
end

return VertinStyleMo
