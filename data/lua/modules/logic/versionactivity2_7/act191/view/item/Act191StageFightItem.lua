-- chunkname: @modules/logic/versionactivity2_7/act191/view/item/Act191StageFightItem.lua

module("modules.logic.versionactivity2_7.act191.view.item.Act191StageFightItem", package.seeall)

local Act191StageFightItem = class("Act191StageFightItem", LuaCompBase)

function Act191StageFightItem:ctor(view)
	self.handleView = view
end

function Act191StageFightItem:init(go)
	self.go = go
	self.canvasGroup = go:GetComponent(gohelper.Type_CanvasGroup)
	self.goMask = gohelper.findChild(go, "stage/go_mask")
	self.goSelect = gohelper.findChild(go, "go_Select")
	self.btnCheck = gohelper.findChildButtonWithAudio(go, "btn_Check")
end

function Act191StageFightItem:addEventListeners()
	local btnClick = gohelper.findChildButton(self.go, "")

	self:addClickCb(btnClick, self.onClick, self)
	self:addClickCb(self.btnCheck, self.onClickCheck, self)
end

function Act191StageFightItem:onClick()
	self.handleView:clickStage(self.index)
end

function Act191StageFightItem:onClickCheck()
	self.handleView:clickCheck(self.index)
end

function Act191StageFightItem:setData(mo, index, isPve, isPvp)
	self.mo = mo
	self.index = index

	gohelper.setActive(self.btnCheck, isPve)

	local goSpine = gohelper.findChild(self.go, "stage/go_Spine")
	local goUnknown = gohelper.findChild(self.go, "stage/go_Unknown")
	local imageNodeNum = gohelper.findChildImage(self.go, "image_NodeNum")
	local imageLevel = gohelper.findChildImage(self.go, "info/image_Level")
	local goAttr = gohelper.findChild(self.go, "info/go_attribute")

	gohelper.setActive(goSpine, isPve)
	gohelper.setActive(goUnknown, isPvp)
	UISpriteSetMgr.instance:setAct174Sprite(imageNodeNum, "act174_stage_num_0" .. index)

	local rewardList

	if isPve then
		local eventCo = lua_activity191_fight_event.configDict[mo.fightEventId]
		local fightLvl = eventCo.fightLevel

		UISpriteSetMgr.instance:setAct174Sprite(imageLevel, "act191_level_" .. string.lower(fightLvl))
		self:createSpine(goSpine, eventCo)

		rewardList = GameUtil.splitString2(eventCo.rewardView, true)

		gohelper.setActive(goAttr, false)
	else
		local fightLvl = lua_activity191_match_rank.configDict[mo.matchInfo.rank].fightLevel

		UISpriteSetMgr.instance:setAct174Sprite(imageLevel, "act191_level_" .. string.lower(fightLvl))

		local typeKey = Activity191Enum.NodeType2Name[mo.type]
		local matchCo = lua_activity191_pvp_match.configDict[typeKey]

		rewardList = GameUtil.splitString2(matchCo.rewardView, true)

		local attrFixList = GameUtil.splitString2(matchCo.attribute, true)

		if attrFixList then
			for j = 1, 2 do
				local fixGo = gohelper.findChild(goAttr, j)

				if attrFixList[j] then
					local attrId = attrFixList[j][1]
					local value = attrFixList[j][2]

					if value > 0 then
						value = string.format("+%s%%", value / 10)
					else
						value = string.format("%s%%", value / 10)
					end

					local icon = gohelper.findChildImage(fixGo, "icon")

					UISpriteSetMgr.instance:setCommonSprite(icon, "icon_att_" .. attrId)

					local txtAttr = gohelper.findChildText(fixGo, "txt_attribute")

					txtAttr.text = value
				end

				gohelper.setActive(fixGo, attrFixList[j])
			end
		end

		gohelper.setActive(goAttr, attrFixList)
	end

	local data = rewardList[1]

	if data then
		local txtCoin = gohelper.findChildText(self.go, "reward/txt_Coin")

		txtCoin.text = data[2] or ""

		local config = lua_activity191_item.configDict[data[1]]

		if config then
			local imageCoin = gohelper.findChildImage(self.go, "reward/image_Coin")

			UISpriteSetMgr.instance:setAct174Sprite(imageCoin, config.icon)
		end
	end
end

function Act191StageFightItem:setSelect(isSelect)
	self.canvasGroup.alpha = isSelect and 1 or 0.5

	gohelper.setActive(self.goSelect, isSelect)
	gohelper.setActive(self.goMask, not isSelect)
end

function Act191StageFightItem:createSpine(parentGo, config)
	local uiSpine = GuiSpine.Create(parentGo, false)
	local skinCo = FightConfig.instance:getSkinCO(config.skinId)

	uiSpine:setResPath(ResUrl.getSpineUIPrefab(skinCo.spine), nil, nil, true)

	if not string.nilorempty(config.offset) then
		local offsetArr = string.splitToNumber(config.offset, "#")

		recthelper.setAnchor(parentGo.transform, offsetArr[1], offsetArr[2])

		if offsetArr[3] then
			transformhelper.setLocalScale(parentGo.transform, offsetArr[3], offsetArr[3], 1)
		end
	end
end

return Act191StageFightItem
