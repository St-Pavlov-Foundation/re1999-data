-- chunkname: @modules/logic/tac/tac/rpc/TeamAutoChessRpc.lua

module("modules.logic.tac.tac.rpc.TeamAutoChessRpc", package.seeall)

local TeamAutoChessRpc = class("TeamAutoChessRpc", BaseRpc)

function TeamAutoChessRpc:sendTeamAutoChessStartPveRequest(difficultyId, commanderId, troopIds)
	local req = TeamAutoChessModule_pb.TeamAutoChessStartPveRequest()

	req.activityId = TacOuterModel.instance:getActivityId()
	req.difficultyId = difficultyId
	req.commanderId = commanderId

	for _, troopId in ipairs(troopIds) do
		table.insert(req.troopIds, troopId)
	end

	self:sendMsg(req)
end

function TeamAutoChessRpc:onReceiveTeamAutoChessStartPveReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacController.instance:onStartPve(msg.scene, false)
	TacOuterModel.instance:setPveSceneMo(msg.scene)
end

function TeamAutoChessRpc:sendGetTeamAutoChessSceneRequest()
	local req = TeamAutoChessModule_pb.GetTeamAutoChessSceneRequest()

	req.activityId = TacOuterModel.instance:getActivityId()

	self:sendMsg(req)
end

function TeamAutoChessRpc:onReceiveGetTeamAutoChessSceneReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacController.instance:onStartPve(msg.scene, true)
	TacOuterModel.instance:setPveSceneMo(msg.scene)
end

function TeamAutoChessRpc:onReceiveTeamAutoChessSavePrepareReply(resultCode, msg)
	TacController.instance:dispatchEvent(TacOuterEvent.OnPvePrepareReply, resultCode, true)
end

function TeamAutoChessRpc:sendTeamAutoChessSaveEnemyLineupRequest(enemyLineupId)
	local req = TeamAutoChessModule_pb.TeamAutoChessSaveEnemyLineupRequest()

	req.activityId = TacOuterModel.instance:getActivityId()
	req.enemyLineupId = enemyLineupId

	self:sendMsg(req)
end

function TeamAutoChessRpc:onReceiveTeamAutoChessSaveEnemyLineupReply(resultCode, msg)
	return
end

function TeamAutoChessRpc:onReceiveTeamAutoChessBeginBattleReply(resultCode, msg)
	TacController.instance:dispatchEvent(TacOuterEvent.OnPvePrepareReply, resultCode)
end

function TeamAutoChessRpc:onReceiveTeamAutoChessFinishBattleReply(resultCode, msg)
	TacController.instance:dispatchEvent(TacOuterEvent.OnPvePrepareReply, resultCode)

	if resultCode ~= 0 then
		local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

		if world and world.rpc and world.rpc:isSavingBattleEventReward() then
			return
		end
	end

	TacOuterModel.instance:onReceiveTeamAutoChessFinishBattleReply(msg)
	TacController.instance:dispatchEvent(TacOuterEvent.OnPveFinishBattleReply)
end

function TeamAutoChessRpc:sendTeamAutoChessSaveEventChoicesRequest(choiceIds)
	local req = TeamAutoChessModule_pb.TeamAutoChessSaveEventChoicesRequest()

	req.activityId = TacOuterModel.instance:getActivityId()

	for _, effectId in ipairs(choiceIds) do
		table.insert(req.pendingEventEffectIds, effectId)
	end

	self:sendMsg(req)
end

function TeamAutoChessRpc:onReceiveTeamAutoChessSaveEventChoicesReply(resultCode, msg)
	return
end

function TeamAutoChessRpc:onReceiveTeamAutoChessCompleteEventReply(resultCode, msg)
	TacController.instance:dispatchEvent(TacOuterEvent.OnPvePrepareReply, resultCode)
end

function TeamAutoChessRpc:sendTeamAutoChessAbandonPveRequest(callback, callbackObj)
	local req = TeamAutoChessModule_pb.TeamAutoChessAbandonPveRequest()

	req.activityId = TacOuterModel.instance:getActivityId()

	self:sendMsg(req, callback, callbackObj)
end

function TeamAutoChessRpc:onReceiveTeamAutoChessAbandonPveReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacOuterModel.instance:onReceiveTeamAutoChessAbandonPveReply(msg)
	TacController.instance:dispatchEvent(TacOuterEvent.OnPveAbandonReply)
end

function TeamAutoChessRpc:onReceiveTeamAutoChessLineupNOPush(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	TacGMController.instance:onReceiveLineupBattlePush(msg.lineup, msg.maxWins)
end

TeamAutoChessRpc.instance = TeamAutoChessRpc.New()

return TeamAutoChessRpc
