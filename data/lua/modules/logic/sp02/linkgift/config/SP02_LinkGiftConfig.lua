-- chunkname: @modules/logic/sp02/linkgift/config/SP02_LinkGiftConfig.lua

module("modules.logic.sp02.linkgift.config.SP02_LinkGiftConfig", package.seeall)

local SP02_LinkGiftConfig = class("SP02_LinkGiftConfig", BaseConfig)

function SP02_LinkGiftConfig:onInit()
	self._constActivityId = nil
end

function SP02_LinkGiftConfig:reInit()
	self:onInit()
end

function SP02_LinkGiftConfig:reqConfigNames()
	return {}
end

function SP02_LinkGiftConfig:getConstActivityId()
	if not self._constActivityId then
		local actId = ActivityConfig.instance:getConstAsNum(ActivityEnum.ConstId.LinkGift, ActivityEnum.Activity.SP02_LinkGift)

		if actId and actId > 0 then
			self._constActivityId = actId
		end

		return actId
	end

	return self._constActivityId
end

SP02_LinkGiftConfig.instance = SP02_LinkGiftConfig.New()

return SP02_LinkGiftConfig
