-- chunkname: @modules/logic/gm/view/tac/GMSubViewTac.lua

module("modules.logic.gm.view.tac.GMSubViewTac", package.seeall)

local GMSubViewTac = class("GMSubViewTac", GMSubViewBase)
local fixedScreenLineup = "10001#10002#10003#10004#10005#10006#10007"

function GMSubViewTac:ctor()
	self.tabName = "团战自走棋"
	self._settingsKey = "GMSubViewTac_settings"
end

function GMSubViewTac:_editableInitView()
	GMSubViewTac.super._editableInitView(self)

	self._goTabTemplate = gohelper.findChild(self._goSubViewTabs, "TacTab")
	self._goSubViewTemplate = gohelper.findChild(self._goSubViews, "TacView")
end

function GMSubViewTac:initViewContent()
	if self._inited then
		return
	end

	GMSubViewTac.super.initViewContent(self)

	self._pveDifficultyInput = gohelper.findChildInputField(self._content, "Pve/DifficultyInput")
	self._pveLeaderInput = gohelper.findChildInputField(self._content, "Pve/CommanderInput")
	self._pveChessInput = gohelper.findChildInputField(self._content, "Pve/ChessInput")
	self._pveTechIdInput = gohelper.findChildInputField(self._content, "Pve/TechIdInput")
	self._pveEventIdInput = gohelper.findChildInputField(self._content, "Pve/EventIdInput")
	self._pveGoldAmountInput = gohelper.findChildInputField(self._content, "Pve/GoldAmountInput")
	self._pveUnitIdInput = gohelper.findChildInputField(self._content, "Pve/UnitIdInput")
	self._pveUnitStarInput = gohelper.findChildInputField(self._content, "Pve/UnitStarInput")
	self._pveSkipNodeIdInput = gohelper.findChildInputField(self._content, "Pve/SkipNodeIdInput")
	self._battleLeaderInput = gohelper.findChildInputField(self._content, "Battle/Controls/CommanderInput")
	self._battleEnemyLeaderInput = gohelper.findChildInputField(self._content, "Battle/Controls/EnemyCommanderInput")
	self._lineupBattleLeaderInput = gohelper.findChildInputField(self._content, "LineupBattle/Controls/CommanderInput")
	self._lineupRobotTypeInput = gohelper.findChildInputField(self._content, "LineupBattle/Controls/RobotTypeInput")
	self._lineupRobotIdInput = gohelper.findChildInputField(self._content, "LineupBattle/Controls/RobotIdInput")
	self._screenLeaderInput = gohelper.findChildInputField(self._content, "ScreenTest/CommanderInput")
	self._screenEnemyLeaderInput = gohelper.findChildInputField(self._content, "ScreenTest/EnemyCommanderInput")
	self._screenCountInput = gohelper.findChildInputField(self._content, "ScreenTest/CountInput")
	self._screenLeftInput = gohelper.findChildInputField(self._content, "ScreenTest/CustomMode/LeftInput")
	self._screenRightInput = gohelper.findChildInputField(self._content, "ScreenTest/CustomMode/RightInput")

	self:_bindButton("Pve/EnterButton", self._onEnterPve)
	self:_bindButton("Pve/WinButton", self._onBattleWin)
	self:_bindButton("Pve/LoseButton", self._onBattleLose)
	self:_bindButton("Pve/GrantTechButton", self._onGrantAllPveTech)
	self:_bindButton("Pve/GrantSpecifiedTechButton", self._onGrantSpecifiedPveTech)
	self:_bindButton("Pve/GrantSpecifiedEventButton", self._onGrantSpecifiedPveEvent)
	self:_bindButton("Pve/GrantGoldButton", self._onGrantPveGold)
	self:_bindButton("Pve/GrantUnitButton", self._onGrantPveUnit)
	self:_bindButton("Pve/SkipToNodeButton", self._onSkipToPveNode)
	self:_bindButton("Battle/Title/StartButton", self._onStartBattle)
	self:_bindButton("Battle/LeftHeader/AddButton", self._onAddLeft)
	self:_bindButton("Battle/RightHeader/AddButton", self._onAddRight)
	self:_bindButton("LineupBattle/Title/StartButton", self._onStartLineupBattle)
	self:_bindButton("LineupBattle/LeftHeader/AddButton", self._onAddLineupLeft)
	self:_bindButton("ScreenTest/FixedMode/StartButton", self._onStartFixedScreenTest)
	self:_bindButton("ScreenTest/CustomMode/StartButton", self._onStartCustomScreenTest)

	self._animModeTitle = gohelper.findChildTextMesh(self._content, "AnimMode/Title/Text")

	self:_bindButton("AnimMode/GpuButton", self._onSelectGpuAnim)
	self:_bindButton("AnimMode/AnimatorButton", self._onSelectAnimator)
	self:_refreshAnimMode()

	self._audioSwitchText = gohelper.findChildTextMesh(self._content, "BattleSwitches/AudioButton/Text")
	self._cueSwitchText = gohelper.findChildTextMesh(self._content, "BattleSwitches/CueButton/Text")

	self:_bindButton("BattleSwitches/AudioButton", self._onToggleAudio)
	self:_bindButton("BattleSwitches/CueButton", self._onToggleCue)
	self:_refreshBattleSwitches()
	self:_bindButton("Exit/ExitButton", self._onExit)

	self._inputFields = {
		pveDifficulty = self._pveDifficultyInput,
		pveCommander = self._pveLeaderInput,
		pveChess = self._pveChessInput,
		pveTechId = self._pveTechIdInput,
		pveEventId = self._pveEventIdInput,
		pveGoldAmount = self._pveGoldAmountInput,
		pveUnitId = self._pveUnitIdInput,
		pveUnitStar = self._pveUnitStarInput,
		pveSkipNodeId = self._pveSkipNodeIdInput,
		battleCommander = self._battleLeaderInput,
		battleEnemyCommander = self._battleEnemyLeaderInput,
		lineupBattleCommander = self._lineupBattleLeaderInput,
		lineupRobotType = self._lineupRobotTypeInput,
		lineupRobotId = self._lineupRobotIdInput,
		screenCommander = self._screenLeaderInput,
		screenEnemyCommander = self._screenEnemyLeaderInput,
		screenCount = self._screenCountInput,
		screenCustomLeft = self._screenLeftInput,
		screenCustomRight = self._screenRightInput
	}

	self:_loadSettings()

	self._leftFormationList = self:_createFormationList("Battle/LeftFormation", self._settings.leftFormation)
	self._rightFormationList = self:_createFormationList("Battle/RightFormation", self._settings.rightFormation)
	self._lineupLeftFormationList = self:_createFormationList("LineupBattle/LeftFormation", self._settings.lineupLeftFormation)

	for _, input in pairs(self._inputFields) do
		input:AddOnValueChanged(self.saveSettings, self)
		table.insert(self._inputTexts, input)
	end
end

function GMSubViewTac:_loadSettings()
	local saved = PlayerPrefsHelper.getString(self._settingsKey, "")

	if string.nilorempty(saved) then
		self._settings = {
			inputs = {
				screenCommander = "20001",
				screenCount = "150"
			},
			leftFormation = {
				{
					gridIds = "1",
					chessId = "10000",
					level = "1"
				},
				{
					gridIds = "3",
					chessId = "10004",
					level = "1"
				}
			},
			rightFormation = {
				{
					gridIds = "1",
					chessId = "10000",
					level = "1"
				},
				{
					gridIds = "5",
					chessId = "10004",
					level = "1"
				}
			},
			lineupLeftFormation = {
				{
					gridIds = "1",
					chessId = "10000",
					level = "1"
				},
				{
					gridIds = "3",
					chessId = "10004",
					level = "1"
				}
			}
		}
	else
		self._settings = cjson.decode(saved)

		if not self._settings.lineupLeftFormation then
			self._settings.lineupLeftFormation = {
				{
					gridIds = "1",
					chessId = "10000",
					level = "1"
				},
				{
					gridIds = "3",
					chessId = "10004",
					level = "1"
				}
			}
		end

		local inputs = self._settings.inputs

		if inputs.screenEnemyCommander == nil then
			inputs.screenEnemyCommander = inputs.screenCommander
		end

		for _, side in ipairs({
			"Left",
			"Right"
		}) do
			local key = "screen" .. side

			if inputs[key] and inputs[key] ~= "10001#10002#10003#10004#10005#10006#10007" then
				inputs["screenCustom" .. side] = inputs[key]
			end

			inputs[key] = nil
		end
	end

	for key, input in pairs(self._inputFields) do
		local value = self._settings.inputs[key]

		if value ~= nil then
			input:SetText(value)
		end
	end
end

function GMSubViewTac:saveSettings()
	for key, input in pairs(self._inputFields) do
		self._settings.inputs[key] = input:GetText()
	end

	PlayerPrefsHelper.setString(self._settingsKey, cjson.encode(self._settings))
end

function GMSubViewTac:_createFormationList(path, datas)
	local content = gohelper.findChild(self._content, path)
	local template = gohelper.findChild(content, "RowTemplate")
	local param = GameFacade.createSimpleListParam(GMSubViewTacFormationItem, false, self)
	local list = GameFacade.createSimpleListComp(content, param, template, self.viewContainer)

	list:setData(datas)

	return list
end

function GMSubViewTac:_onAddLeft()
	self:_addFormationRow(self._leftFormationList)
end

function GMSubViewTac:_onAddRight()
	self:_addFormationRow(self._rightFormationList)
end

function GMSubViewTac:_onAddLineupLeft()
	self:_addFormationRow(self._lineupLeftFormationList)
end

function GMSubViewTac:_addFormationRow(list)
	local datas = list.datas
	local row

	if #datas > 0 then
		row = tabletool.copy(datas[#datas])
	else
		row = {
			gridIds = "1",
			chessId = "10000",
			level = "1"
		}
	end

	table.insert(datas, row)
	list:setData(datas)
	list:rebuildLayout()
	self:saveSettings()
end

function GMSubViewTac:removeFormationItem(list, index)
	table.remove(list.datas, index)
	list:setData(list.datas)
	list:rebuildLayout()
	self:saveSettings()
end

function GMSubViewTac:_bindButton(path, callback)
	local button = gohelper.findChildButtonWithAudio(self._content, path)

	button:AddClickListener(callback, self)
	table.insert(self._buttons, button)
end

function GMSubViewTac:_onEnterPve()
	local difficultyId = tonumber(self._pveDifficultyInput:GetText())
	local leaderId = tonumber(self._pveLeaderInput:GetText())
	local chessIds = self:_parseChessIds(self._pveChessInput:GetText(), ",")

	if not difficultyId or not TacOuterConfig.instance:getDifficultyConfig(difficultyId) then
		GameFacade.showToastString("请输入有效的难度ID")

		return
	end

	if not leaderId or not TacOuterConfig.instance:getLeaderConfig(leaderId) then
		GameFacade.showToastString("请输入有效的指挥官ID")

		return
	end

	if not chessIds then
		GameFacade.showToastString("请输入有效的棋子ID，多个用英文逗号分隔")

		return
	end

	if #chessIds > 4 then
		GameFacade.showToastString("PVE最多只能填写4个棋子ID")

		return
	end

	self:closeThis()
	TacController.instance:exeGM({
		cmd = "进入pve",
		难度ID = difficultyId,
		指挥官ID = leaderId,
		棋子ID = chessIds
	})
end

function GMSubViewTac:_getBattleLeaderIds(leaderInput, enemyLeaderInput)
	local leaderId = tonumber(leaderInput:GetText())

	if not leaderId or not TacOuterConfig.instance:getLeaderConfig(leaderId) then
		GameFacade.showToastString("请输入有效的我方指挥官ID")

		return
	end

	local enemyLeaderId = tonumber(enemyLeaderInput:GetText())

	if not enemyLeaderId or not TacOuterConfig.instance:getLeaderConfig(enemyLeaderId) then
		GameFacade.showToastString("请输入有效的敌方指挥官ID")

		return
	end

	return leaderId, enemyLeaderId
end

function GMSubViewTac:_onStartBattle()
	local leaderId, enemyLeaderId = self:_getBattleLeaderIds(self._battleLeaderInput, self._battleEnemyLeaderInput)

	if not leaderId then
		return
	end

	local leftChessTypes = self:_parseFormation(self._leftFormationList.datas)
	local rightChessTypes = self:_parseFormation(self._rightFormationList.datas)

	if not leftChessTypes or not rightChessTypes then
		GameFacade.showToastString("左右方阵容至少各填一行，棋子ID、等级和格子ID需有效")

		return
	end

	self:closeThis()
	TacController.instance:exeGM({
		cmd = "开启战斗",
		指挥官ID = leaderId,
		敌方指挥官ID = enemyLeaderId,
		左方阵容 = leftChessTypes,
		右方阵容 = rightChessTypes
	})
end

function GMSubViewTac:_onStartLineupBattle()
	local leaderId = tonumber(self._lineupBattleLeaderInput:GetText())

	if not leaderId or not TacOuterConfig.instance:getLeaderConfig(leaderId) then
		GameFacade.showToastString("请输入有效的我方指挥官ID")

		return
	end

	local robotType = tonumber(self._lineupRobotTypeInput:GetText())

	if robotType ~= 1 and robotType ~= 2 then
		GameFacade.showToastString("类型请输入 1(PVE) 或 2(PVP)")

		return
	end

	local robotId = tonumber(self._lineupRobotIdInput:GetText())

	if not robotId or robotId < 1 or robotId % 1 ~= 0 then
		GameFacade.showToastString("请输入有效的机器人配置ID")

		return
	end

	local leftChessTypes = self:_parseFormation(self._lineupLeftFormationList.datas)

	if not leftChessTypes then
		GameFacade.showToastString("左方阵容至少填一行，棋子ID、等级和格子ID需有效")

		return
	end

	self:closeThis()
	TacController.instance:exeGM({
		cmd = "机器人阵容战斗",
		指挥官ID = leaderId,
		左方阵容 = leftChessTypes,
		robotType = robotType,
		robotId = robotId
	})
end

function GMSubViewTac:_onBattleWin()
	self:closeThis()
	TacController.instance:exeGM({
		cmd = "战斗胜利"
	})
end

function GMSubViewTac:_onBattleLose()
	self:closeThis()
	TacController.instance:exeGM({
		cmd = "战斗失败"
	})
end

function GMSubViewTac:_onGrantAllPveTech()
	self:closeThis()
	TacController.instance:exeGM({
		cmd = "一键加所有科技"
	})
end

function GMSubViewTac:_onGrantSpecifiedPveTech()
	local techId = tonumber(self._pveTechIdInput:GetText())

	if techId then
		TacController.instance:exeGM({
			cmd = "添加指定科技",
			techId = techId
		})
	end
end

function GMSubViewTac:_onGrantSpecifiedPveEvent()
	TacController.instance:exeGM({
		cmd = "添加指定事件",
		eventId = self._pveEventIdInput:GetText()
	})
end

function GMSubViewTac:_onGrantPveGold()
	TacController.instance:exeGM({
		cmd = "添加金币",
		amount = self._pveGoldAmountInput:GetText()
	})
end

function GMSubViewTac:_onGrantPveUnit()
	TacController.instance:exeGM({
		cmd = "获取指定星级单位",
		chessId = self._pveUnitIdInput:GetText(),
		level = self._pveUnitStarInput:GetText()
	})
end

function GMSubViewTac:_onSkipToPveNode()
	local nodeId = tonumber(self._pveSkipNodeIdInput:GetText())

	if not nodeId or nodeId < 1 or nodeId % 1 ~= 0 then
		GameFacade.showToastString("请输入正整数节点编号")

		return
	end

	self:closeThis()
	TacController.instance:exeGM({
		cmd = "跳到指定节点",
		nodeId = nodeId
	})
end

function GMSubViewTac:_onStartFixedScreenTest()
	self:_startScreenTest(fixedScreenLineup, fixedScreenLineup)
end

function GMSubViewTac:_onStartCustomScreenTest()
	self:_startScreenTest(self._screenLeftInput:GetText(), self._screenRightInput:GetText())
end

function GMSubViewTac:_startScreenTest(leftLineup, rightLineup)
	local leaderId, enemyLeaderId = self:_getBattleLeaderIds(self._screenLeaderInput, self._screenEnemyLeaderInput)

	if not leaderId then
		return
	end

	local chessCount = tonumber(self._screenCountInput:GetText())

	if not chessCount or chessCount <= 0 or chessCount % 2 ~= 0 then
		GameFacade.showToastString("棋子总数量必须为正偶数")

		return
	end

	local leftChessTypes = self:_parseChessIds(leftLineup, "#")
	local rightChessTypes = self:_parseChessIds(rightLineup, "#")

	if not leftChessTypes or not rightChessTypes then
		GameFacade.showToastString("左右方阵容需填写有效的棋子ID，多个用#分隔")

		return
	end

	self:closeThis()
	TacController.instance:exeGM({
		cmd = "同屏测试",
		指挥官ID = leaderId,
		敌方指挥官ID = enemyLeaderId,
		棋子总数量 = chessCount,
		左方阵容 = leftChessTypes,
		右方阵容 = rightChessTypes
	})
end

function GMSubViewTac:_onSelectGpuAnim()
	self:_selectAnimMode("GPU")
end

function GMSubViewTac:_onSelectAnimator()
	self:_selectAnimMode("Animator")
end

function GMSubViewTac:_selectAnimMode(mode)
	TacController.instance:exeGM({
		cmd = "动画模式",
		模式 = mode
	})
	self:_refreshAnimMode()
	GameFacade.showToastString("已切换为 " .. self:_getAnimModeName() .. "，下次进入团战时生效")
end

function GMSubViewTac:_refreshAnimMode()
	self._animModeTitle.text = "棋子动画模式（当前：" .. self:_getAnimModeName() .. "）"
end

function GMSubViewTac:_getAnimModeName()
	return TacResMgr.isGpuAnimEnabled() and "GPU 帧动画" or "Animator"
end

function GMSubViewTac:_onToggleAudio()
	local isOpen = not self:_isBattleAudioOpen()

	TacController.instance:exeGM({
		cmd = "音效开关",
		isOpen = isOpen
	})
	self:_refreshBattleSwitches()
	GameFacade.showToastString(isOpen and "战斗音效已开启" or "战斗音效已屏蔽")
end

function GMSubViewTac:_onToggleCue()
	local isOpen = not self:_isBattleCueOpen()

	TacController.instance:exeGM({
		cmd = "Cue开关",
		isOpen = isOpen
	})
	self:_refreshBattleSwitches()
	GameFacade.showToastString(isOpen and "战斗 Cue 已开启" or "战斗 Cue 已关闭")
end

function GMSubViewTac:_refreshBattleSwitches()
	self._audioSwitchText.text = self:_isBattleAudioOpen() and "屏蔽音效" or "已屏蔽音效"
	self._cueSwitchText.text = self:_isBattleCueOpen() and "关闭 Cue" or "已关闭 Cue"
end

function GMSubViewTac:_isBattleAudioOpen()
	return PlayerPrefsHelper.getNumber(PlayerPrefsKey.TacBattleAudioOpen, 1) == 1
end

function GMSubViewTac:_isBattleCueOpen()
	return PlayerPrefsHelper.getNumber(PlayerPrefsKey.TacBattleCueOpen, 1) == 1
end

function GMSubViewTac:_onExit()
	self:closeThis()
	TacController.instance:exeGM({
		cmd = "退出"
	})
end

function GMSubViewTac:_parseIdList(text, separator)
	if string.nilorempty(text) then
		return
	end

	local ids = {}

	for _, value in ipairs(string.split(text, separator)) do
		local id = tonumber(value)

		if not id or id <= 0 or id % 1 ~= 0 then
			return
		end

		table.insert(ids, id)
	end

	return ids
end

function GMSubViewTac:_parseChessIds(text, separator)
	local ids = self:_parseIdList(text, separator)

	if not ids then
		return
	end

	for _, id in ipairs(ids) do
		if not TacBattleConfig.instance:getUnitConfig(id) or not TacOuterConfig.instance:getActorOffsetConfig(id, 1) then
			return
		end
	end

	return ids
end

function GMSubViewTac:_parseFormation(datas)
	if #datas == 0 then
		return
	end

	local board = TacBattleConfig.instance.formationBoard
	local gridCount = board.columnCount * board.rowCount
	local chesses = {}

	for _, entry in ipairs(datas) do
		local chessType = tonumber(entry.chessId)
		local level = tonumber(entry.level)
		local gridIds = self:_parseIdList(entry.gridIds, ",")

		if not chessType or not TacBattleConfig.instance:getUnitConfig(chessType) then
			return
		end

		if not level or not TacOuterConfig.instance:getActorOffsetConfig(chessType, level) or not gridIds then
			return
		end

		for _, gridId in ipairs(gridIds) do
			if gridCount < gridId then
				return
			end
		end

		table.insert(chesses, {
			棋子ID = chessType,
			等级 = level,
			格子ID = gridIds
		})
	end

	return chesses
end

return GMSubViewTac
