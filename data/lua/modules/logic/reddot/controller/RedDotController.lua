-- chunkname: @modules/logic/reddot/controller/RedDotController.lua

module("modules.logic.reddot.controller.RedDotController", package.seeall)

local RedDotController = class("RedDotController", BaseController)

function RedDotController:onInit()
	self:reInit()
end

function RedDotController:reInit()
	TaskDispatcher.cancelTask(self._checkExpire, self)
end

function RedDotController:onInitFinish()
	return
end

function RedDotController:addConstEvents()
	return
end

function RedDotController:addNotEventRedDot(parentGo, checkFunc, checkFuncObj, showType)
	local comp = MonoHelper.addNoUpdateLuaComOnceToGo(parentGo, CommonRedDotIconNoEvent)

	comp:setShowType(showType)
	comp:setCheckShowRedDotFunc(checkFunc, checkFuncObj)

	return comp
end

function RedDotController:addRedDotTag(parentGo, id, reverse, overrideRefreshFunc, overrideRefreshFuncObj)
	local tagCom = MonoHelper.addNoUpdateLuaComOnceToGo(parentGo, CommonRedDotTag)

	tagCom:setId(id, reverse)
	tagCom:overrideRefreshDotFunc(overrideRefreshFunc, overrideRefreshFuncObj)
	tagCom:refreshDot()

	return tagCom
end

function RedDotController:addRedDot(parentGo, id, uid, overrideRefreshFunc, overrideRefreshFuncObj)
	return self:addMultiRedDot(parentGo, {
		{
			id = id,
			uid = uid
		}
	}, overrideRefreshFunc, overrideRefreshFuncObj)
end

function RedDotController:addMultiRedDot(parentGo, infoList, overrideRefreshFunc, overrideRefreshFuncObj)
	local icon = MonoHelper.getLuaComFromGo(parentGo, CommonRedDotIcon)

	icon = icon or MonoHelper.addNoUpdateLuaComOnceToGo(parentGo, CommonRedDotIcon)

	icon:setMultiId(infoList)
	icon:overrideRefreshDotFunc(overrideRefreshFunc, overrideRefreshFuncObj)
	icon:refreshDot()

	return icon
end

function RedDotController:getRedDotComp(parentGo)
	local icon = MonoHelper.getLuaComFromGo(parentGo, CommonRedDotIcon)

	return icon
end

function RedDotController:CheckExpireDot()
	TaskDispatcher.cancelTask(self._checkExpire, self)
	TaskDispatcher.runRepeat(self._checkExpire, self, 1)
end

function RedDotController:_checkExpire()
	local time = RedDotModel.instance:getLatestExpireTime()

	if time == 0 then
		TaskDispatcher.cancelTask(self._checkExpire, self)

		return
	end

	if time <= ServerTime.now() then
		TaskDispatcher.cancelTask(self._checkExpire, self)
		RedDotRpc.instance:sendGetRedDotInfosRequest()
	end
end

function RedDotController:printRedDotTree(id)
	local rootIds = {}

	if type(id) == "number" then
		table.insert(rootIds, id)
	elseif type(id) == "string" then
		for v in string.gmatch(id, "%d+") do
			table.insert(rootIds, tonumber(v))
		end
	end

	if #rootIds == 0 then
		logWarn(string.format("printRedDotTree: invalid reddot id: %s", tostring(id)))

		return ""
	end

	local nameDict = {}

	for name, dotId in pairs(RedDotEnum.DotNode) do
		if type(dotId) == "number" then
			nameDict[dotId] = nameDict[dotId] and nameDict[dotId] .. "/" .. name or name
		end
	end

	local childrenMap = {}
	local coDict = RedDotConfig.instance:getRedDotsCO()

	for dotId, co in pairs(coDict) do
		if co.parent and co.parent ~= "" then
			local coId = tonumber(dotId)

			for _, p in ipairs(string.splitToNumber(co.parent, "#")) do
				childrenMap[p] = childrenMap[p] or {}

				table.insert(childrenMap[p], coId)
			end
		end
	end

	local lines = {}
	local totalCount = 0
	local showCount = 0

	local function walk(dotId, prefix, branch, isRoot, path)
		local co = RedDotConfig.instance:getRedDotCO(dotId)

		if not co then
			table.insert(lines, string.format("%s[%d] 配置缺失", prefix .. branch, dotId))

			return
		end

		local name = nameDict[dotId] or "无名"
		local cfgText = string.format("online=%s load=%s style=%s changeUi=%s", tostring(co.isOnline), tostring(co.canLoad), tostring(co.style), tostring(co.isChangeUi))
		local groupMo = RedDotModel.instance._dotInfos[dotId]
		local dotText = "无服务端数据"

		if groupMo then
			local parts = {}

			for uid, info in pairs(groupMo.infos) do
				table.insert(parts, string.format("uid=%s value=%s time=%s", tostring(uid), tostring(info.value), tostring(info.time)))
			end

			if #parts > 0 then
				dotText = table.concat(parts, " | ")
			end
		end

		local isCustom, customShow = RedDotCustomFunc.isCustomShow(dotId, 0)
		local show = RedDotModel.instance:isDotShow(dotId, 0)

		totalCount = totalCount + 1

		if show then
			showCount = showCount + 1
		end

		local customText = isCustom and string.format(" custom=%s", tostring(customShow)) or ""

		table.insert(lines, string.format("%s[%d] %s | show=%s%s | %s | %s", prefix .. branch, dotId, name, tostring(show), customText, cfgText, dotText))

		local children = childrenMap[dotId]

		if not children then
			return
		end

		table.sort(children)

		path[dotId] = true

		for i, childId in ipairs(children) do
			local isLast = i == #children
			local childPrefix = isRoot and "" or prefix .. (isLast and "   " or "│  ")
			local childBranch = isLast and "└─ " or "├─ "

			if path[childId] then
				table.insert(lines, string.format("%s%s[%d] 循环引用!", childPrefix, childBranch, childId))
			else
				walk(childId, childPrefix, childBranch, false, path)
			end
		end

		path[dotId] = nil
	end

	for idx, rootId in ipairs(rootIds) do
		if idx > 1 then
			table.insert(lines, "------------------------------------------------")
		end

		if not RedDotConfig.instance:getRedDotCO(rootId) then
			table.insert(lines, string.format("[%d] 配置中不存在该红点", rootId))
		else
			walk(rootId, "", "", true, {})
		end
	end

	table.insert(lines, string.format("==== 合计 %d 个节点, %d 个显示红点 ====", totalCount, showCount))

	local text = table.concat(lines, "\n")

	logWarn(text)

	return text
end

RedDotController.instance = RedDotController.New()

return RedDotController
