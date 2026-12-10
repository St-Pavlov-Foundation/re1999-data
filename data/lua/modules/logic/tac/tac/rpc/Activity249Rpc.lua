-- chunkname: @modules/logic/tac/tac/rpc/Activity249Rpc.lua

module("modules.logic.tac.tac.rpc.Activity249Rpc", package.seeall)

local Activity249Rpc = class("Activity249Rpc", BaseRpc)

function Activity249Rpc:reInit()
	return
end

function Activity249Rpc:sendGetAct249InfoRequest(activityId, callback, callbackObj)
	local req = Activity249Module_pb.GetAct249InfoRequest()

	req.activityId = activityId

	self:sendMsg(req, callback, callbackObj)
end

function Activity249Rpc:onReceiveGetAct249InfoReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacOuterModel.instance:onReceiveGetAct249InfoReply(msg)
end

function Activity249Rpc:sendGetAct249SnapshotsRequest(activityId, callback, callbackObj)
	local req = Activity249Module_pb.GetAct249SnapshotsRequest()

	req.activityId = activityId

	self:sendMsg(req, callback, callbackObj)
end

function Activity249Rpc:onReceiveGetAct249SnapshotsReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacOuterModel.instance:onReceiveGetAct249SnapshotsReply(msg)
end

function Activity249Rpc:sendAct249SetTalentLocksRequest(activityId, actorId, lockedSlotIndexes)
	local req = Activity249Module_pb.Act249SetTalentLocksRequest()

	req.activityId = activityId
	req.troopId = actorId

	for _, lockedSlotIndex in ipairs(lockedSlotIndexes) do
		table.insert(req.lockedSlotIndexes, lockedSlotIndex)
	end

	self:sendMsg(req)
end

function Activity249Rpc:onReceiveAct249SetTalentLocksReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacOuterModel.instance:onReceiveAct249SetTalentLocksReply(msg)
	TacController.instance:dispatchEvent(TacOuterEvent.RefreshTalentSlotLockState, true)
end

function Activity249Rpc:sendAct249RefreshTalentRequest(activityId, actorId)
	local req = Activity249Module_pb.Act249RefreshTalentRequest()

	req.activityId = activityId
	req.troopId = actorId

	self:sendMsg(req)
end

function Activity249Rpc:onReceiveAct249RefreshTalentReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacOuterModel.instance:onReceiveAct249RefreshTalentReply(msg)
	TacController.instance:dispatchEvent(TacOuterEvent.RefreshTalentInfo)
end

function Activity249Rpc:sendAct249SaveSnapshotSlotRequest(activityId, slotId)
	local req = Activity249Module_pb.Act249SaveSnapshotSlotRequest()

	req.activityId = activityId
	req.slotId = slotId

	self:sendMsg(req)
end

function Activity249Rpc:onReceiveAct249SaveSnapshotSlotReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacOuterModel.instance:onReceiveAct249SaveSnapshotSlotReply(msg)
	TacController.instance:dispatchEvent(TacOuterEvent.CoverRecordSuccess)
end

function Activity249Rpc:sendGetAct249PvpInfoRequest(activityId, callback, callbackObj)
	local req = Activity249Module_pb.GetAct249PvpInfoRequest()

	req.activityId = activityId

	return self:sendMsg(req, callback, callbackObj)
end

function Activity249Rpc:onReceiveGetAct249PvpInfoReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacOuterModel.instance:onReceiveGetAct249PvpInfoReply(msg)
	TacController.instance:dispatchEvent(TacOuterEvent.RefreshPvpInfo)
end

function Activity249Rpc:sendAct249PvpStartMatchRequest(activityId, slotId, callback, callbackObj)
	local req = Activity249Module_pb.Act249PvpStartMatchRequest()

	req.activityId = activityId
	req.slotId = slotId

	return self:sendMsg(req, callback, callbackObj)
end

function Activity249Rpc:onReceiveAct249PvpStartMatchReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacOuterModel.instance:onReceiveAct249PvpStartMatchReply(msg)
end

function Activity249Rpc:sendAct249PvpAdjustLineupRequest(activityId, duelId, boardUnits, callback, callbackObj)
	local req = Activity249Module_pb.Act249PvpAdjustLineupRequest()

	req.activityId = activityId
	req.duelId = duelId

	for _, unit in ipairs(boardUnits) do
		local config = TacBattleConfig.instance:getUnitConfig(unit.troopId)
		local boardUnit = Activity249Module_pb.Act249SnapshotBoardUnitNO()

		boardUnit.troopId = unit.troopId
		boardUnit.star = unit.star
		boardUnit.posXIndex = unit.posXIndex
		boardUnit.posYIndex = unit.posYIndex
		boardUnit.width = config.gridX
		boardUnit.height = config.gridY

		table.insert(req.boardUnits, boardUnit)
	end

	return self:sendMsg(req, callback, callbackObj)
end

function Activity249Rpc:onReceiveAct249PvpAdjustLineupReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacOuterModel.instance:onReceiveAct249PvpAdjustLineupReply(msg)
end

function Activity249Rpc:sendAct249PvpSettleDuelRequest(activityId, duelId, result, boardUnitAttrs)
	local req = Activity249Module_pb.Act249PvpSettleDuelRequest()

	req.activityId = activityId
	req.duelId = duelId
	req.result = result

	if result == TacEnum.FightResult.Win then
		for _, unitAttrs in ipairs(boardUnitAttrs) do
			table.insert(req.attrs, unitAttrs)
		end
	end

	self:sendMsg(req)
end

function Activity249Rpc:onReceiveAct249PvpSettleDuelReply(resultCode, msg)
	if resultCode == 0 then
		TacOuterModel.instance:onReceiveAct249PvpSettleDuelReply(msg)
	end

	TacController.instance:dispatchEvent(TacOuterEvent.OnPvpSettleDuelReply, resultCode)
end

function Activity249Rpc:sendGiveUpAct249PvpRequest(activityId, duelId, callBack, callbackObj)
	local req = Activity249Module_pb.GiveUpAct249PvpRequest()

	req.activityId = activityId
	req.duelId = duelId

	self:sendMsg(req, callBack, callbackObj)
end

function Activity249Rpc:onReceiveGiveUpAct249PvpReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacOuterModel.instance:onReceiveGiveUpAct249PvpReply(msg)
	TacStatHelper.instance:sendPvpSettlement(TacEnum.FightSettleState.Reset)
	TacOuterModel.instance:cleanTempPvpDuelMo()
	TacController.instance:dispatchEvent(TacOuterEvent.GiveUpPvp)
end

function Activity249Rpc:sendGetAct249PvpRankRequest(activityId, callBack, callbackObj)
	local req = Activity249Module_pb.GetAct249PvpRankRequest()

	req.activityId = activityId

	self:sendMsg(req, callBack, callbackObj)
end

function Activity249Rpc:onReceiveGetAct249PvpRankReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacOuterRankModel.instance:onUpdateRankInfo(msg)
end

function Activity249Rpc:sendGetAct249PvpPlayerDetailRequest(activityId, targetUserId)
	local req = Activity249Module_pb.GetAct249PvpPlayerDetailRequest()

	req.activityId = activityId
	req.targetUserId = targetUserId

	self:sendMsg(req)
end

function Activity249Rpc:onReceiveGetAct249PvpPlayerDetailReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacOuterRankModel.instance:onUpdateTargetUserLineUpData(msg)
end

Activity249Rpc.instance = Activity249Rpc.New()

return Activity249Rpc
