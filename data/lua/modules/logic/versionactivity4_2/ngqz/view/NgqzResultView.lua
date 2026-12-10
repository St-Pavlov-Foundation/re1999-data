-- chunkname: @modules/logic/versionactivity4_2/ngqz/view/NgqzResultView.lua

module("modules.logic.versionactivity4_2.ngqz.view.NgqzResultView", package.seeall)

local NgqzResultView = class("NgqzResultView", BaseView)

function NgqzResultView:onInitView()
	self._gosuccess = gohelper.findChild(self.viewGO, "#go_success")
	self._gofail = gohelper.findChild(self.viewGO, "#go_fail")
	self._gobtn = gohelper.findChild(self.viewGO, "btn")
	self._btnquitgame = gohelper.findChildButtonWithAudio(self.viewGO, "btn/#btn_quitgame")
	self._btnrestart = gohelper.findChildButtonWithAudio(self.viewGO, "btn/#btn_restart")
	self._goTaskList = gohelper.findChild(self.viewGO, "targets")
	self._goTaskItem = gohelper.findChild(self.viewGO, "targets/#go_targetitem")
	self._btnquitgame2 = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_quitgame2")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function NgqzResultView:addEvents()
	self._btnquitgame:AddClickListener(self._btnquitgameOnClick, self)
	self._btnquitgame2:AddClickListener(self._btnquitgameOnClick, self)
	self._btnrestart:AddClickListener(self._btnrestartOnClick, self)
end

function NgqzResultView:removeEvents()
	self._btnquitgame:RemoveClickListener()
	self._btnquitgame2:RemoveClickListener()
	self._btnrestart:RemoveClickListener()
end

function NgqzResultView:_btnquitgameOnClick()
	if self._isSuccess then
		NgqzController.instance:onGameFinish()
	end

	ViewMgr.instance:closeView(ViewName.NgqzGameView)
	self:closeThis()
end

function NgqzResultView:_btnrestartOnClick()
	NgqzModel.instance:resetGame()
	self:closeThis()
end

function NgqzResultView:_editableInitView()
	NavigateMgr.instance:addEscape(self.viewName, self._btnquitgameOnClick, self)
end

function NgqzResultView:onUpdateParam()
	return
end

function NgqzResultView:onOpen()
	self._actId = NgqzController.instance:getActId()
	self._gameMo = NgqzModel.instance:getGameMo()
	self._gameId = self._gameMo and self._gameMo.gameId
	self._isSuccess = self._gameMo and self._gameMo.isSuccess

	gohelper.setActive(self._gosuccess, self._isSuccess)
	gohelper.setActive(self._btnquitgame2.gameObject, self._isSuccess)
	gohelper.setActive(self._gofail, not self._isSuccess)
	gohelper.setActive(self._gobtn, not self._isSuccess)
	self:refreshTaskList()

	local audioId = self._isSuccess and AudioEnum4_2.Ngqz.OpenSuccessView or AudioEnum4_2.Ngqz.OpenFailView

	AudioMgr.instance:trigger(audioId)
end

function NgqzResultView:refreshTaskList()
	gohelper.setActive(self._goTaskList, self._isSuccess)

	if not self._isSuccess then
		return
	end

	local taskIds = NgqzConfig.instance:getTaskIds(self._actId, self._gameId) or {}
	local descList = {}
	local totalState = self._isSuccess and NgqzEnum.TaskState.Completed or NgqzEnum.TaskState.Failed
	local descInfo = {
		desc = luaLang("v4a2_ngqz_resultview_tips"),
		state = totalState
	}

	table.insert(descList, descInfo)

	for _, taskId in ipairs(taskIds) do
		local progress = self._gameMo:getTaskProgress(taskId)

		table.insert(descList, {
			desc = progress.displayText,
			state = progress.state
		})
	end

	gohelper.CreateObjList(self, self._onTaskItemCreate, descList, self._goTaskList, self._goTaskItem)
end

function NgqzResultView:_onTaskItemCreate(itemGo, descInfo, index)
	local txt = gohelper.findChildText(itemGo, "#txt_Target")

	txt.text = descInfo and descInfo.desc or ""

	local goFinish = gohelper.findChild(itemGo, "result/go_finish")
	local goUnfinish = gohelper.findChild(itemGo, "result/go_unfinish")

	gohelper.setActive(goFinish, descInfo.state == NgqzEnum.TaskState.Completed)
	gohelper.setActive(goUnfinish, descInfo.state ~= NgqzEnum.TaskState.Completed)
end

function NgqzResultView:onClose()
	return
end

function NgqzResultView:onDestroyView()
	return
end

return NgqzResultView
