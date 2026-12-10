-- chunkname: @modules/logic/tac/battle/system/TacPrewarmSystem.lua

module("modules.logic.tac.battle.system.TacPrewarmSystem", package.seeall)

local TacPrewarmSystem = class("TacPrewarmSystem", QComponent)
local TaskType = {
	Chess = 1,
	CueActor = 5,
	Cue = 6,
	CoinText = 8,
	HpBar = 2,
	TimelinePlayer = 7,
	Area = 4,
	Projectile = 3
}

function TacPrewarmSystem:onInitData()
	self._tasks = {}
	self._taskIndex = 1
	self._isRunning = false
	self._stepHandlers = {
		[TaskType.Chess] = self._stepChess,
		[TaskType.HpBar] = self._stepHpBar,
		[TaskType.Projectile] = self._stepProjectile,
		[TaskType.Area] = self._stepArea,
		[TaskType.CueActor] = self._stepCueActor,
		[TaskType.Cue] = self._stepCue,
		[TaskType.TimelinePlayer] = self._stepTimelinePlayer,
		[TaskType.CoinText] = self._stepCoinText
	}
end

function TacPrewarmSystem:onRegister()
	self:addEventCb(self.world, TacBattleEvent.OnBattleStart_TacBattle, self.stop, self)
end

function TacPrewarmSystem:onUnregister()
	self:stop()
end

function TacPrewarmSystem:onRelease()
	self._tasks = nil
	self._stepHandlers = nil
	self._taskIndex = nil
	self._isRunning = nil
end

function TacPrewarmSystem:startGradual(extraActors, prewarmChessActors, extraChessCounts)
	self:stop()
	self:_rebuildTasks(extraActors, prewarmChessActors, extraChessCounts)

	if #self._tasks == 0 then
		return
	end

	self._isRunning = true

	TaskDispatcher.runRepeat(self._onTick, self, 0)
end

function TacPrewarmSystem:executeImmediately()
	self:stop()
	self:_rebuildTasks()

	for index = 1, #self._tasks do
		local task = self._tasks[index]
		local handler = self._stepHandlers[task.taskType]

		for _ = 1, task.remain do
			handler(self, task.key)
		end
	end

	tabletool.clear(self._tasks)

	self._taskIndex = 1
end

function TacPrewarmSystem:stop()
	if self._isRunning then
		self._isRunning = false

		TaskDispatcher.cancelTask(self._onTick, self)
	end

	tabletool.clear(self._tasks)

	self._taskIndex = 1
end

function TacPrewarmSystem:_rebuildTasks(extraActors, prewarmChessActors, extraChessCounts)
	local chessCounts, totalUnits = self:_collectChessCounts(extraActors)
	local hasExtraChess = false

	if extraChessCounts then
		for _, count in pairs(extraChessCounts) do
			if count > 0 then
				hasExtraChess = true

				break
			end
		end
	end

	if totalUnits == 0 and not hasExtraChess then
		return
	end

	local targets = self:_buildTargets(chessCounts, totalUnits, prewarmChessActors, extraChessCounts)

	self:_appendDiffTasks(targets)
end

function TacPrewarmSystem:_collectChessCounts(extraActors)
	local chessCounts = {}
	local totalUnits = 0
	local battleActors = self.world.actorMgr:getCharacterList()

	if #battleActors > 0 then
		totalUnits = totalUnits + self:_accumulateActors(chessCounts, battleActors)
	else
		for _, campId in ipairs(self.world.campIds) do
			local camp = self.world:getCamp(campId)

			totalUnits = totalUnits + self:_accumulateActors(chessCounts, camp.previewActors)
		end
	end

	if extraActors then
		totalUnits = totalUnits + self:_accumulateActors(chessCounts, extraActors)
	end

	return chessCounts, totalUnits
end

function TacPrewarmSystem:_accumulateActors(chessCounts, actors)
	for index = 1, #actors do
		local chessType = actors[index].data.chessType

		chessCounts[chessType] = (chessCounts[chessType] or 0) + 1
	end

	return #actors
end

function TacPrewarmSystem:_buildTargets(chessCounts, totalUnits, prewarmChessActors, extraChessCounts)
	local targets = {
		timelinePlayer = 0,
		coinText = 0,
		hpBar = 0,
		cueActor = 0,
		chess = {},
		projectiles = {},
		areas = {},
		cues = {}
	}

	if prewarmChessActors then
		self:_accumulateActors(targets.chess, prewarmChessActors)
	end

	if extraChessCounts then
		for chessType, count in pairs(extraChessCounts) do
			if count > (targets.chess[chessType] or 0) then
				targets.chess[chessType] = count
			end
		end
	end

	if totalUnits == 0 then
		return targets
	end

	local common = TacPrewarmAsset.common

	if common.hpBar then
		targets.hpBar = self:_calcCount(totalUnits, common.hpBar)
	end

	if common.timelinePlayer then
		targets.timelinePlayer = self:_calcCount(totalUnits, common.timelinePlayer)
	end

	if common.cues then
		self:_mergeRuleMap(targets.cues, totalUnits, common.cues)
	end

	for chessType, unitCount in pairs(chessCounts) do
		local config = TacPrewarmAsset.chess[chessType]

		if config then
			if config.projectiles then
				self:_mergeRuleMap(targets.projectiles, unitCount, config.projectiles)
			end

			if config.areas then
				self:_mergeRuleMap(targets.areas, unitCount, config.areas, TacPrewarmAsset.maxAreaCounts)
			end

			if config.cueActor then
				local addCount = self:_calcCount(unitCount, config.cueActor)

				targets.cueActor = math.min(targets.cueActor + addCount, TacPrewarmAsset.maxCueActorCount)
			end

			if config.cues then
				self:_mergeRuleMap(targets.cues, unitCount, config.cues)
			end

			if config.coinText then
				targets.coinText = targets.coinText + self:_calcCount(unitCount, config.coinText)
			end
		end
	end

	return targets
end

function TacPrewarmSystem:_mergeRuleMap(targetMap, unitCount, ruleMap, globalMaxMap)
	for key, rule in pairs(ruleMap) do
		local addCount = self:_calcCount(unitCount, rule)

		if addCount > 0 then
			local total = (targetMap[key] or 0) + addCount
			local limit = globalMaxMap and globalMaxMap[key] or rule.max

			if limit then
				total = math.min(total, limit)
			end

			targetMap[key] = total
		end
	end
end

function TacPrewarmSystem:_calcCount(unitCount, rule)
	local count = (rule.count or 0) + math.ceil(unitCount * (rule.perUnit or 0))

	if rule.max then
		count = math.min(count, rule.max)
	end

	return count
end

function TacPrewarmSystem:_appendDiffTasks(targets)
	local poolMgr = self.world.tacPoolMgr

	for chessType, targetCount in pairs(targets.chess) do
		self:_addTask(TaskType.Chess, chessType, targetCount - poolMgr:getChessPoolCount(chessType))
	end

	local battleView = self:_getBattleView()

	if battleView then
		if targets.hpBar > 0 then
			self:_addTask(TaskType.HpBar, nil, targets.hpBar - battleView:getHpBarCount())
		end

		if targets.coinText > 0 and not QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPvp) then
			self:_addTask(TaskType.CoinText, nil, targets.coinText - battleView:getCoinTextCount())
		end
	end

	if targets.timelinePlayer > 0 then
		self:_addTask(TaskType.TimelinePlayer, nil, targets.timelinePlayer - self.world.poolMgr.timelinePlayerPool:getCount())
	end

	for projectileType, targetCount in pairs(targets.projectiles) do
		self:_addTask(TaskType.Projectile, projectileType, targetCount - poolMgr:getProjectilePoolCount(projectileType))
	end

	for areaType, targetCount in pairs(targets.areas) do
		self:_addTask(TaskType.Area, areaType, targetCount - poolMgr:getAreaPoolCount(areaType))
	end

	if targets.cueActor > 0 then
		self:_addTask(TaskType.CueActor, nil, targets.cueActor - poolMgr:getCueActorPoolCount())
	end

	local cueTargetByPath = {}
	local cueRepTypeByPath = {}

	for cueType, targetCount in pairs(targets.cues) do
		local resPath = TacCueAsset[cueType].resPath

		cueTargetByPath[resPath] = (cueTargetByPath[resPath] or 0) + targetCount

		if not cueRepTypeByPath[resPath] or cueType == TacBattleAssetEnum.CueType.HitEffect then
			cueRepTypeByPath[resPath] = cueType
		end
	end

	local hitResPath = TacCueAsset[TacBattleAssetEnum.CueType.HitEffect].resPath
	local hitTargetCount = cueTargetByPath[hitResPath]

	if hitTargetCount then
		local repType = cueRepTypeByPath[hitResPath]

		self:_addTask(TaskType.Cue, repType, math.min(hitTargetCount, 96) - poolMgr:getCuePoolCount(repType))
	end

	for resPath, targetCount in pairs(cueTargetByPath) do
		if resPath ~= hitResPath then
			local repType = cueRepTypeByPath[resPath]

			self:_addTask(TaskType.Cue, repType, math.min(targetCount, 64) - poolMgr:getCuePoolCount(repType))
		end
	end
end

function TacPrewarmSystem:_addTask(taskType, key, diff)
	if diff > 0 then
		table.insert(self._tasks, {
			taskType = taskType,
			key = key,
			remain = diff
		})
	end
end

function TacPrewarmSystem:_onTick()
	local startTime = Time.realtimeSinceStartup
	local budgetS = TacPrewarmAsset.frameBudgetS

	while self._taskIndex <= #self._tasks do
		local task = self._tasks[self._taskIndex]

		self._stepHandlers[task.taskType](self, task.key)

		task.remain = task.remain - 1

		if task.remain <= 0 then
			self._taskIndex = self._taskIndex + 1
		end

		if budgetS <= Time.realtimeSinceStartup - startTime then
			return
		end
	end

	self:stop()
end

function TacPrewarmSystem:_stepChess(chessType)
	self.world.tacPoolMgr:prewarmChessActor(chessType)
end

function TacPrewarmSystem:_stepHpBar()
	local battleView = self:_getBattleView()

	if battleView then
		battleView:prewarmHpBar()
	end
end

function TacPrewarmSystem:_stepCoinText()
	local battleView = self:_getBattleView()

	if battleView then
		battleView:prewarmCoinText()
	end
end

function TacPrewarmSystem:_stepProjectile(projectileType)
	self.world.tacPoolMgr:prewarmProjectileActor(projectileType)
end

function TacPrewarmSystem:_stepArea(areaType)
	self.world.tacPoolMgr:prewarmAreaActor(areaType)
end

function TacPrewarmSystem:_stepCueActor()
	self.world.tacPoolMgr:prewarmCueActor()
end

function TacPrewarmSystem:_stepCue(cueType)
	self.world.tacPoolMgr:prewarmCue(cueType)
end

function TacPrewarmSystem:_stepTimelinePlayer()
	local pool = self.world.poolMgr.timelinePlayerPool

	pool:prewarm(pool:getCount() + 1)
end

function TacPrewarmSystem:_getBattleView()
	if not ViewMgr.instance:isOpen(ViewName.TacBattleView) then
		return nil
	end

	local container = ViewMgr.instance:getContainer(ViewName.TacBattleView)

	return container and container.battleView or nil
end

return TacPrewarmSystem
