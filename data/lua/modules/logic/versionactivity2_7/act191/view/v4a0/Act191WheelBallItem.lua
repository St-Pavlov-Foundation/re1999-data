-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelBallItem.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelBallItem", package.seeall)

local Act191WheelBallItem = class("Act191WheelBallItem", LuaCompBase)

function Act191WheelBallItem:ctor(view)
	self.view = view
end

function Act191WheelBallItem:init(go)
	self.go = go
	self.transform = go.transform
	self.anim = gohelper.findComponentAnim(go)
	self.act174_wheel_ball3 = gohelper.findChild(go, "image_Ball_yellow")
	self.act174_wheel_ball1 = gohelper.findChild(go, "image_Ball_blue")
	self.act174_wheel_ball2 = gohelper.findChild(go, "image_Ball_red")
	self.act174_wheel_ball4 = gohelper.findChild(go, "image_Ball_white")
	self.anim = gohelper.findComponentAnim(self.go)
end

function Act191WheelBallItem:initByCo(config)
	for i = 1, 4 do
		local key = "act174_wheel_ball" .. i

		if config.res == key then
			self.gohandle = self[key]
		end

		gohelper.setActive(self[key], config.res == key)
	end

	self.goget = gohelper.findChild(self.gohandle, "#Get")
	self.goprize = gohelper.findChild(self.gohandle, "#Prize")

	gohelper.setActive(self.goget, false)
	gohelper.setActive(self.goprize, false)
end

function Act191WheelBallItem:setData(initRotation, config)
	self.initRotation = initRotation

	self:initByCo(config)
	self:setRotation()
end

function Act191WheelBallItem:setRotation(rotation)
	rotation = rotation or self.initRotation

	transformhelper.setLocalRotation(self.transform, 0, 0, rotation)
end

function Act191WheelBallItem:showVX(isShow, isBig)
	if isShow then
		local goVx = isBig and self.goprize or self.goget

		gohelper.setActive(goVx, true)
	else
		gohelper.setActive(self.goget, false)
		gohelper.setActive(self.goprize, false)
	end
end

function Act191WheelBallItem:playAdd()
	self.anim:Play("add", 0, 0)
end

return Act191WheelBallItem
