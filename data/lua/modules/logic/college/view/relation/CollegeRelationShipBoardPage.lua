-- chunkname: @modules/logic/college/view/relation/CollegeRelationShipBoardPage.lua

module("modules.logic.college.view.relation.CollegeRelationShipBoardPage", package.seeall)

local CollegeRelationShipBoardPage = class("CollegeRelationShipBoardPage", BaseView)

function CollegeRelationShipBoardPage:ctor(pageIndex)
	self._pageIndex = pageIndex
end

function CollegeRelationShipBoardPage:onInitView()
	self._gotabroot = gohelper.findChild(self.viewGO, "tabs")
	self._gopages = gohelper.findChild(self.viewGO, "pages")
	self._gopoint = gohelper.findChild(self.viewGO, "points/#go_item")
	self._animator = self.viewGO:GetComponent("Animator")

	gohelper.setActive(self._gopoint, false)
end

function CollegeRelationShipBoardPage:onTabSwitchClose()
	self:removeEventCb(CollegeController.instance, CollegeEvent.ClickRelationShipBoardCharacter, self._onClickRelationShipBoardCharacter, self)
end

function CollegeRelationShipBoardPage:onTabSwitchOpen()
	self:addEventCb(CollegeController.instance, CollegeEvent.ClickRelationShipBoardCharacter, self._onClickRelationShipBoardCharacter, self)
	self._animator:Play("open", 0, 1)
end

function CollegeRelationShipBoardPage:onOpen()
	self._firstOpenCharacter = self:getUserDataTb_()
	self._firstOpenLine = self:getUserDataTb_()
	self._teamGoMap = self:getUserDataTb_()
	self._characterGoMap = self:getUserDataTb_()
	self._lineGoMap = self:getUserDataTb_()

	self:initPages()
end

function CollegeRelationShipBoardPage:initPages()
	self._pageTypes = CollegeEnum.RelationShipBoardPageType[self._pageIndex]

	local milestoneBoxMo = CollegeModel.instance:getSceneMo().milestoneBox
	local lastChainId = milestoneBoxMo.lastChainId

	self._allShowPages = {}
	self._allPageTypes = {}

	local firstShowPage
	local showPageCount = 0

	for index, type in ipairs(self._pageTypes) do
		local tabGo = gohelper.findChild(self._gotabroot, "tab" .. index)
		local pageGo = gohelper.findChild(self._gopages, "page" .. index)
		local isShow = lastChainId[type]

		if isShow and pageGo and tabGo then
			local pageData = self:getUserDataTb_()

			pageData.tabGo = tabGo
			pageData.pageGo = pageGo
			self._allShowPages[type] = pageData
			firstShowPage = type

			self:initPage(type, pageData)

			showPageCount = showPageCount + 1

			table.insert(self._allPageTypes, type)
		else
			gohelper.setActive(tabGo, false)
			gohelper.setActive(pageGo, false)
		end
	end

	if not firstShowPage then
		logError("No show page found")
	else
		self:setShowPage(firstShowPage)
	end

	if showPageCount == 1 then
		gohelper.setActive(self._allShowPages[firstShowPage].tabGo, false)
	end
end

function CollegeRelationShipBoardPage:setShowPage(type)
	if self._switchPage then
		type = self._switchPage
		self._switchPage = nil
	end

	if self._curShowPageType == type then
		return
	end

	self._curShowPageType = type

	for key, pageData in pairs(self._allShowPages) do
		gohelper.setActive(pageData.tabselect, key == self._curShowPageType)
		gohelper.setActive(pageData.tabunselect, key ~= self._curShowPageType)
		gohelper.setActive(pageData.pageGo, key == self._curShowPageType)
	end

	self._teamGoMap = self._allShowPages[type].teamGoMap
	self._firstOpenCharacter = self._allShowPages[type].firstOpenCharacter
	self._firstOpenLine = self._allShowPages[type].firstOpenLine
	self._teamGoMap = self._allShowPages[type].teamGoMap
	self._characterGoMap = self._allShowPages[type].characterGoMap
	self._lineGoMap = self._allShowPages[type].lineGoMap
	self._stateList = nil
	self._stateConnectMap = {}

	self:_initCharacterChain()
	self:_initStates(self._stateList)
	self:_playFirstOpenAnim()

	if #self._allPageTypes > 1 then
		gohelper.CreateObjList(self, self._createPoint, self._allPageTypes, nil, self._gopoint)
	end
end

function CollegeRelationShipBoardPage:_createPoint(obj, data, index)
	local on = gohelper.findChild(obj, "#go_on")
	local off = gohelper.findChild(obj, "#go_off")

	gohelper.setActive(on, data == self._curShowPageType)
	gohelper.setActive(off, data ~= self._curShowPageType)
end

function CollegeRelationShipBoardPage:switchPage(type)
	self._switchPage = type

	TaskDispatcher.runDelay(self.setShowPage, self, 0.16)
	CollegeController.instance:dispatchEvent(CollegeEvent.PlayPageSwitchAnim)
	UIBlockHelper.instance:startBlock("CollegeRelationShipBoardPage_switchPage", 0.16)
end

function CollegeRelationShipBoardPage:initPage(type, data)
	local tabclick = gohelper.findChildButtonWithAudio(data.tabGo, "#btn_click")

	data.tabselect = gohelper.findChild(data.tabGo, "#go_select")
	data.tabunselect = gohelper.findChild(data.tabGo, "#go_unselect")

	local gridlayout = gohelper.findChild(data.pageGo, "gridlayout")

	data.teamGoMap = self:getUserDataTb_()

	self:_initFirstOpenTeam(data.pageGo, data.teamGoMap)

	data.teamGoMap = self:getUserDataTb_()
	data.firstOpenCharacter = self:getUserDataTb_()
	data.firstOpenLine = self:getUserDataTb_()
	data.teamGoMap = self:getUserDataTb_()
	data.characterGoMap = self:getUserDataTb_()
	data.lineGoMap = self:getUserDataTb_()
	self._teamGoMap = data.teamGoMap
	self._firstOpenCharacter = data.firstOpenCharacter
	self._firstOpenLine = data.firstOpenLine
	self._teamGoMap = data.teamGoMap
	self._characterGoMap = data.characterGoMap
	self._lineGoMap = data.lineGoMap

	self:_initGos(gridlayout)
	self:addClickCb(tabclick, self.switchPage, self, type)
end

function CollegeRelationShipBoardPage:onOpenFinish()
	self:_playFirstOpenAnim()
end

function CollegeRelationShipBoardPage:_playFirstOpenAnim()
	self:_playFirstOpenTeamAnim()
	self:_playFirstOpenChaAnim()
	self:_playFirstOpenLineAnim()
end

function CollegeRelationShipBoardPage:_initFirstOpenTeam(root, map)
	root = root.transform

	for i = 0, root.childCount - 1 do
		local child = root:GetChild(i)
		local index = child.name:match("^Team(%d+)$")

		index = tonumber(index)

		if index then
			map[index] = child
		end
	end

	if not CollegeController.hasOnceActionKey(CollegeEnum.PrefsKey.RelationShipBoardFirstOpenTeam) or self._showAllFirstOpenAnim then
		for _, go in pairs(map) do
			gohelper.setActive(go, false)
		end
	end
end

function CollegeRelationShipBoardPage:_playFirstOpenTeamAnim()
	if not CollegeController.hasOnceActionKey(CollegeEnum.PrefsKey.RelationShipBoardFirstOpenTeam) or self._showAllFirstOpenAnim then
		CollegeController.setOnceActionKey(CollegeEnum.PrefsKey.RelationShipBoardFirstOpenTeam)

		for _, go in pairs(self._teamGoMap) do
			gohelper.setActive(go, true)

			local animator = gohelper.findComponentAnim(go)

			if animator then
				animator:Play("firstopen", 0, 0)
			end
		end
	end
end

function CollegeRelationShipBoardPage:_playFirstOpenChaAnim()
	for posId, animator in pairs(self._firstOpenCharacter) do
		gohelper.setActive(animator, true)
		animator:Play("firstopen", self._onChaOpenFinish, self, posId)
		CollegeController.setOnceActionKey(CollegeEnum.PrefsKey.RelationShipBoardFirstOpenCha, posId)
	end
end

function CollegeRelationShipBoardPage:_onChaOpenFinish(posId)
	local characterGos = self._characterGoMap[posId]

	for i, v in ipairs(characterGos) do
		gohelper.setActive(v, true)
	end
end

function CollegeRelationShipBoardPage:_playFirstOpenLineAnim()
	for line, animatorList in pairs(self._firstOpenLine) do
		CollegeController.setOnceActionKey(CollegeEnum.PrefsKey.RelationShipBoardFirstOpenLine, line)

		for _, animator in pairs(animatorList) do
			gohelper.setActive(animator, true)
			animator:Play("firstopen", 0, 0)
		end
	end
end

function CollegeRelationShipBoardPage:_initGos(gridLayout)
	local transform = gridLayout.transform
	local itemCount = transform.childCount
	local linePattern = "^line_(%d+)_(%d+)$"

	for i = 1, itemCount do
		local child = transform:GetChild(i - 1)
		local name = child.name

		if string.find(name, "character_") ~= nil then
			self:_initCharacterGo(child, name)
		elseif string.find(name, "point_") ~= nil then
			local match = child.name:gmatch("%d+")
			local id1, id2 = match(), match()

			id1 = tonumber(id1)
			id2 = tonumber(id2)

			if id1 then
				if id2 then
					self:_addLineGo(child, id1, id2)
				else
					self:_addCharacterGo(child, id1)
				end
			else
				logError("point is not match pattern:", name)
			end
		elseif string.find(name, "line_") ~= nil then
			local id1, id2 = string.match(child.name, linePattern)

			id1 = tonumber(id1)
			id2 = tonumber(id2)

			if id1 and id2 then
				self:_addLineGo(child, id1, id2)
			else
				logError("line is not match pattern:", name)
			end
		elseif name ~= "#go_btngroup" then
			logError("child name is not match pattern:", name)
		end
	end
end

function CollegeRelationShipBoardPage:_getLineKey(id1, id2)
	local minId = math.min(id1, id2)
	local maxId = math.max(id1, id2)

	return string.format("%d_%d", minId, maxId)
end

function CollegeRelationShipBoardPage:_addLineGo(child, id1, id2)
	local key = self:_getLineKey(id1, id2)
	local list = self._lineGoMap[key] or {}

	table.insert(list, child)

	self._lineGoMap[key] = list

	gohelper.setActive(child, false)
end

function CollegeRelationShipBoardPage:_initCharacterGo(child, name)
	local characterId = tonumber(string.sub(name, 11))

	if not characterId then
		logError("characterId is nil name:", name)
	else
		self:_addCharacterGo(child, characterId, true)
	end
end

function CollegeRelationShipBoardPage:_addCharacterGo(child, characterId, mainCharacter)
	local list = self._characterGoMap[characterId] or {}

	table.insert(list, child)

	self._characterGoMap[characterId] = list

	if mainCharacter then
		list.mainCharacter = child
	end

	gohelper.setActive(child, false)
end

function CollegeRelationShipBoardPage:_initCharacterChain()
	local config = CollegeController.getCollegeRelationChain(self._curShowPageType)

	self._stateList = config and config.stateId or {}
end

function CollegeRelationShipBoardPage:_initStates(stateId)
	if not stateId then
		logError("CollegeRelationShipBoardPage stateId is nil")

		return
	end

	for i, id in ipairs(stateId) do
		local config = lua_college_character_state.configDict[id]

		if not config then
			logError(string.format("college_character_state stateId:%d not find config", id))
		else
			self:_initState(config)
		end
	end
end

function CollegeRelationShipBoardPage:_initState(config)
	self:_initCharacterState(config.stateId, tonumber(config.chaId), config.positionId, config.state, config.chaTxt)

	for i, characterId in ipairs(config.relationshipCha) do
		self:_initChaConnect(config.chaId, characterId, config.relationshipTxt[i], config)
	end
end

function CollegeRelationShipBoardPage:_initCharacterState(stateId, characterId, posId, state, chaTxt)
	local characterGos = self._characterGoMap[posId]

	if not characterGos then
		logError(string.format("CollegeRelationShipBoardPage itemGo is nil characterId:%s,posId:%s", tostring(characterId), tostring(posId)))

		return
	end

	local mainCharacter = characterGos.mainCharacter

	if not mainCharacter then
		logError(string.format("CollegeRelationShipBoardPage mainCharacter is nil characterId:%s,posId:%s", tostring(characterId), tostring(posId)))

		return
	end

	local item = MonoHelper.addNoUpdateLuaComOnceToGo(mainCharacter.gameObject, CollegeRelationShipItem)

	item:onUpdateMO(stateId, characterId, state, chaTxt, true)

	local animator = item:getAnimator()

	if animator and (not CollegeController.hasOnceActionKey(CollegeEnum.PrefsKey.RelationShipBoardFirstOpenCha, posId) or self._showAllFirstOpenAnim) then
		gohelper.setActive(animator, false)

		self._firstOpenCharacter[posId] = ZProj.ProjAnimatorPlayer.Get(animator.gameObject)
	else
		for i, itemGo in ipairs(characterGos) do
			gohelper.setActive(itemGo, true)
		end
	end
end

function CollegeRelationShipBoardPage:_initChaConnect(characterId1, characterId2, relationshipId, configState)
	characterId1 = tonumber(characterId1)
	characterId2 = tonumber(characterId2)

	local pos1 = CollegeConfig.instance:getCharacterPos(configState.stateId, characterId1)
	local pos2 = CollegeConfig.instance:getCharacterPos(configState.stateId, characterId2)
	local key = self:_getLineKey(pos1, pos2)

	if self._stateConnectMap[key] then
		return
	end

	self._stateConnectMap[key] = true

	local lineGos = self._lineGoMap[key]

	if not lineGos then
		logError(string.format("CollegeRelationShipBoardPage lineGo is nil stateId:%s,characterId1:%s,characterId2:%s, pos1:%s,pos2:%s", configState.stateId, characterId1, characterId2, tostring(pos1), tostring(pos2)))

		return
	end

	local animatorList = {}

	for _, lineGo in ipairs(lineGos) do
		gohelper.setActive(lineGo, true)

		local animator = lineGo:GetComponent("Animator")

		if animator and (not CollegeController.hasOnceActionKey(CollegeEnum.PrefsKey.RelationShipBoardFirstOpenLine, key) or self._showAllFirstOpenAnim) then
			gohelper.setActive(animator, false)
			table.insert(animatorList, animator)
		end
	end

	self._firstOpenLine[key] = animatorList

	local config = lua_college_event_text.configDict[relationshipId]

	if not config then
		logError(string.format("CollegeRelationShipBoardPage stateId:%s, characterId1:%s,characterId2:%s, config is nil relationshipId:%s", configState.stateId, characterId1, characterId2, tostring(relationshipId)))

		return
	end
end

function CollegeRelationShipBoardPage:_onClickRelationShipBoardCharacter(params)
	params.pageIndex = self._curShowPageType

	CollegeController.instance:openCollegeRelationShipDetail(params)
end

function CollegeRelationShipBoardPage:onClose()
	TaskDispatcher.cancelTask(self.setShowPage, self)
end

return CollegeRelationShipBoardPage
