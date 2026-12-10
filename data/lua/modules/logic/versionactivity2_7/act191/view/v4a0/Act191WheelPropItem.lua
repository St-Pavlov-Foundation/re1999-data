-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelPropItem.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelPropItem", package.seeall)

local Act191WheelPropItem = class("Act191WheelPropItem", LuaCompBase)

function Act191WheelPropItem:init(go)
	self.go = go
	self.goType1 = gohelper.findChild(go, "Content/type1")
	self.imageOut1 = gohelper.findChildImage(self.goType1, "image_Out1")
	self.imageOut2 = gohelper.findChildImage(self.goType1, "image_Out2")
	self.imageOut3 = gohelper.findChildImage(self.goType1, "image_Out3")
	self.imageIcon = gohelper.findChildImage(self.goType1, "image_Icon")
	self.goType2 = gohelper.findChild(go, "Content/type2")
	self.imageIn1 = gohelper.findChildImage(self.goType2, "image_In1")
	self.imageIn2 = gohelper.findChildImage(self.goType2, "image_In2")
	self.imageIn3 = gohelper.findChildImage(self.goType2, "image_In3")
	self.goType3 = gohelper.findChild(go, "Content/type3")
	self.imageBall = gohelper.findChildImage(self.goType3, "image_Ball")
	self.txtCost = gohelper.findChildText(go, "Cost/txt_Cost")
end

function Act191WheelPropItem:setData(data, isBuy)
	self.data = data
	self.config = data.config

	if not self.config then
		return
	end

	local type = self.config.type
	local refreshFunc = self["refreshType" .. tostring(type)]

	if refreshFunc then
		refreshFunc(self)
	end

	gohelper.setActive(self.goType1, type == 1)
	gohelper.setActive(self.goType2, type == 2)
	gohelper.setActive(self.goType3, type == 3)

	if isBuy then
		local count = Activity191Helper.getFreeBuyCount()

		self.buyCost = count == 0 and self.config.price or 0
		self.txtCost.text = self.buyCost
	else
		local discount = tonumber(Activity191Config.instance:getRouletteConstValue(Activity191Enum.RouletteConst.SellDsicount)) / 1000

		self.txtCost.text = math.floor(self.config.price * discount)
	end
end

function Act191WheelPropItem:refreshType1()
	local count = self.config.cost

	for i = 1, 3 do
		local image = self["imageOut" .. tostring(i)]
		local resName = string.format("act174_wheel_outer%d_%d", self.config.cost, self.config.color)

		UISpriteSetMgr.instance:setAct1742Sprite(image, resName)
		gohelper.setActive(image, count == i)
	end

	if string.nilorempty(self.config.res) then
		gohelper.setActive(self.imageIcon, false)
	else
		Activity191Helper.setWheelPartRes(self.imageIcon, self.config)
		gohelper.setActive(self.imageIcon, true)
	end
end

function Act191WheelPropItem:refreshType2()
	local count = self.config.cost

	for i = 1, 3 do
		local image = self["imageIn" .. tostring(i)]

		Activity191Helper.setWheelPartRes(image, self.config)
		gohelper.setActive(image, count == i)
	end
end

function Act191WheelPropItem:refreshType3()
	local resName = self.config.res .. "_1"

	UISpriteSetMgr.instance:setAct1742Sprite(self.imageBall, resName)
end

function Act191WheelPropItem:setCostFontSize(size)
	self.txtCost.fontSize = size
end

return Act191WheelPropItem
