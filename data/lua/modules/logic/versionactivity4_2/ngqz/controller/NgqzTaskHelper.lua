-- chunkname: @modules/logic/versionactivity4_2/ngqz/controller/NgqzTaskHelper.lua

module("modules.logic.versionactivity4_2.ngqz.controller.NgqzTaskHelper", package.seeall)

local NgqzTaskHelper = _M

function NgqzTaskHelper.calcProgress(gameMo, taskId)
	local taskCo = NgqzConfig.instance:getTaskData(taskId)

	if not taskCo then
		return 0, 0, "", NgqzEnum.TaskState.InProgress
	end

	local fn = NgqzTaskHelper["_calcCurrent_" .. taskCo.type]

	if not fn then
		return 0, 0, "", NgqzEnum.TaskState.InProgress
	end

	return fn(gameMo, taskCo)
end

function NgqzTaskHelper._calcCurrent_1(gameMo, taskCo)
	local done = 0

	for _, block in ipairs(gameMo.blocks) do
		if block.lock and block.lock ~= 0 and gameMo:isLockUnlocked(block.lock) then
			done = done + 1
		end
	end

	local total = taskCo.maxprogress
	local displayText = GameUtil.getSubPlaceholderLuaLangTwoParam(taskCo.desc, done, total)
	local state = total <= done and NgqzEnum.TaskState.Completed or NgqzEnum.TaskState.InProgress

	return done, total, displayText, state
end

function NgqzTaskHelper._calcCurrent_2(gameMo, taskCo)
	local current = tabletool.len(gameMo.defeatedMonsters)
	local total = taskCo.maxprogress
	local displayText = GameUtil.getSubPlaceholderLuaLangTwoParam(taskCo.desc, current, total)
	local state = total <= current and NgqzEnum.TaskState.Completed or NgqzEnum.TaskState.InProgress

	return current, total, displayText, state
end

function NgqzTaskHelper._calcCurrent_3(gameMo, taskCo)
	local current = gameMo.dragCount or 0
	local total = taskCo.maxprogress
	local displayText = GameUtil.getSubPlaceholderLuaLangTwoParam(taskCo.desc, current, total)
	local state = total < current and NgqzEnum.TaskState.Failed or NgqzEnum.TaskState.Completed

	return current, total, displayText, state
end

function NgqzTaskHelper.isPlayerAtExit(gameMo)
	if not gameMo then
		return false
	end

	local px, py = gameMo.playerPos.x, gameMo.playerPos.y
	local element = gameMo:getElementAtSmallPos(px, py)

	return element and element.type == NgqzEnum.ElementType.Door
end

return NgqzTaskHelper
