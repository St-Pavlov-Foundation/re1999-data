-- chunkname: @modules/logic/versionactivity4_2/common/VersionActivity4_2JumpHandleFunc.lua

module("modules.logic.versionactivity4_2.common.VersionActivity4_2JumpHandleFunc", package.seeall)

local VersionActivity4_2JumpHandleFunc = class("VersionActivity4_2JumpHandleFunc")

function VersionActivity4_2JumpHandleFunc:jumpTo14203(paramsList)
	VersionActivityMainFixedHelper.getVersionActivityDungeonController().instance:openStoreView()

	return JumpEnum.JumpResult.Success
end

function VersionActivity4_2JumpHandleFunc:jumpTo14216()
	local actId = paramsList[2]

	table.insert(self.waitOpenViewNames, VersionActivityFixedHelper.getVersionActivityEnterViewName())

	local ctrInst = VersionActivityFixedHelper.getVersionActivityEnterController().instance

	ctrInst:openVersionActivityEnterViewIfNotOpened(function()
		table.insert(self.waitOpenViewNames, ViewName.Act191MainView)
		Activity191Controller.instance:enterActivity()
	end, nil, actId, true)

	return JumpEnum.JumpResult.Success
end

function VersionActivity4_2JumpHandleFunc:jumpTo14217()
	local actId = paramsList[2]

	table.insert(self.waitOpenViewNames, VersionActivityFixedHelper.getVersionActivityEnterViewName())

	local ctrInst = VersionActivityFixedHelper.getVersionActivityEnterController().instance

	ctrInst:openVersionActivityEnterViewIfNotOpened(function()
		Activity191Controller.instance:enterActivity()
		Activity191Controller.instance:openStoreView()
	end, nil, actId, true)

	return JumpEnum.JumpResult.Success
end

return VersionActivity4_2JumpHandleFunc
