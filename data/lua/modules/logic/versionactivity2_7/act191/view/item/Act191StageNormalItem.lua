-- chunkname: @modules/logic/versionactivity2_7/act191/view/item/Act191StageNormalItem.lua

module("modules.logic.versionactivity2_7.act191.view.item.Act191StageNormalItem", package.seeall)

local Act191StageNormalItem = class("Act191StageNormalItem", LuaCompBase)

function Act191StageNormalItem:ctor(view)
	self.handleView = view
end

function Act191StageNormalItem:init(go)
	self.go = go
	self.canvasGroup = go:GetComponent(gohelper.Type_CanvasGroup)
	self.simageStage = gohelper.findChildSingleImage(go, "stage/simage_Stage")
	self.goSelect = gohelper.findChild(go, "go_Select")
	self.imageNodeNum = gohelper.findChildImage(go, "image_NodeNum")
	self.txtName = gohelper.findChildText(go, "info/txt_Name")
	self.txtDesc = gohelper.findChildText(go, "detail/scroll_desc/Viewport/Content/txt_Desc")
	self.goTag = gohelper.findChild(self.go, "tag")
	self.txtTag = gohelper.findChildText(self.go, "tag/txt_Tag")
	self.goAfterGlow = gohelper.findChild(self.go, "go_AfterGlow")
end

function Act191StageNormalItem:addEventListeners()
	local btnClick = gohelper.findChildButton(self.go, "")

	self:addClickCb(btnClick, self.onClick, self)
end

function Act191StageNormalItem:onClick()
	self.handleView:clickStage(self.index)
end

function Act191StageNormalItem:setData(mo, index)
	self.mo = mo
	self.index = index

	UISpriteSetMgr.instance:setAct174Sprite(self.imageNodeNum, "act174_stage_num_0" .. index)

	local isShop = Activity191Helper.isShopNode(mo.type)

	if isShop then
		local actId = Activity191Model.instance:getActId()
		local shopCo = lua_activity191_shop.configDict[actId][mo.shopId]

		self.txtName.text = shopCo.name
		self.txtDesc.text = shopCo.desc
		self.resPath = ResUrl.getAct191SingleBg("stage/act191_stage_mode_3")
	end

	local nodeName = Activity191Enum.NodeType2Name[mo.type]
	local refreshFunc = nodeName and self["refresh" .. nodeName]

	if refreshFunc then
		refreshFunc(self)
	end

	local showTag = isShop and mo.type ~= Activity191Enum.NodeType.MixStore or mo.type == Activity191Enum.NodeType.ReplaceEvent or mo.type == Activity191Enum.NodeType.UpgradeEvent

	gohelper.setActive(self.goTag, showTag)
	gohelper.setActive(self.goAfterGlow, mo.type == Activity191Enum.NodeType.AfterGlowShop)

	if self.resPath then
		self.simageStage:LoadImage(self.resPath)
	end
end

function Act191StageNormalItem:refreshRoleShop()
	self.txtTag.text = lua_activity191_const.configDict[Activity191Enum.ConstKey.RoleTag].value2
end

function Act191StageNormalItem:refreshCollectionShop()
	self.txtTag.text = lua_activity191_const.configDict[Activity191Enum.ConstKey.CollectionTag].value2
end

function Act191StageNormalItem:refreshTagShop()
	self.txtTag.text = lua_activity191_const.configDict[Activity191Enum.ConstKey.FetterTag].value2
end

function Act191StageNormalItem:refreshEnhance()
	self.txtName.text = lua_activity191_const.configDict[Activity191Enum.ConstKey.EnhanceTitle].value2
	self.txtDesc.text = lua_activity191_const.configDict[Activity191Enum.ConstKey.EnhanceDesc].value2
	self.resPath = ResUrl.getAct191SingleBg("stage/act191_stage_mode_2")
end

function Act191StageNormalItem:refreshBattleEvent()
	local eventCo = lua_activity191_event.configDict[self.mo.eventId]

	if eventCo then
		self.txtName.text = eventCo.title
		self.txtDesc.text = eventCo.outDesc
	end

	self.resPath = ResUrl.getAct191SingleBg("stage/act191_stage_mode_1")
end

function Act191StageNormalItem:refreshRewardEvent()
	local eventCo = lua_activity191_event.configDict[self.mo.eventId]

	if eventCo then
		self.txtName.text = eventCo.title
		self.txtDesc.text = eventCo.outDesc
	end

	self.resPath = ResUrl.getAct191SingleBg("stage/act191_stage_mode_1")
end

function Act191StageNormalItem:refreshReplaceEvent()
	self.txtTag.text = lua_activity191_const.configDict[Activity191Enum.ConstKey.ReplaceTag].value2
	self.txtName.text = lua_activity191_const.configDict[Activity191Enum.ConstKey.ReplaceTitle].value2
	self.txtDesc.text = lua_activity191_const.configDict[Activity191Enum.ConstKey.ReplaceDesc].value2
	self.resPath = ResUrl.getAct191SingleBg("stage/act191_stage_mode_4")
end

function Act191StageNormalItem:refreshUpgradeEvent()
	self.txtTag.text = lua_activity191_const.configDict[Activity191Enum.ConstKey.UpgradeTag].value2
	self.txtName.text = lua_activity191_const.configDict[Activity191Enum.ConstKey.UpgradeTitle].value2
	self.txtDesc.text = lua_activity191_const.configDict[Activity191Enum.ConstKey.UpgradeDesc].value2
	self.resPath = ResUrl.getAct191SingleBg("stage/act191_stage_mode_4")
end

function Act191StageNormalItem:refreshRoulette()
	local constDic = lua_activity191_roulette_const.configDict

	self.txtName.text = constDic[Activity191Enum.RouletteConst.StageName].value2
	self.txtDesc.text = constDic[Activity191Enum.RouletteConst.StageDesc].value2
	self.resPath = ResUrl.getAct191SingleBg("stage/act191_stage_mode_5")
end

function Act191StageNormalItem:setSelect(isSelect)
	self.canvasGroup.alpha = isSelect and 1 or 0.5

	gohelper.setActive(self.goSelect, isSelect)
end

return Act191StageNormalItem
