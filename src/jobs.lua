-- sim_rpg/src/jobs.lua
-- Команды NPC. На MVP одна проработанная команда: спать.

sim_rpg.jobs = {}

function sim_rpg.jobs.stop(self)
	self.target_pos = nil
	self.arrive_action = nil
	self.arrive_pos = nil
	sim_rpg.visual.set_action(self, "stand")
end

function sim_rpg.jobs.sleep(self, pos)
	if vector.distance(self.object:get_pos(), pos) < 1.5 then
		sim_rpg.visual.lay(self, pos)
		return
	end

	if not sim_rpg.nav.can_go_to(self.id, pos) then
		return -- кровать в чужом чанке; при поиске по чанку NPC это не случится
	end

	self.target_pos = pos
	self.arrive_pos = pos
	self.arrive_action = "lay"
	sim_rpg.visual.set_action(self, "walk")
end

-- Диспетчер на будущее: новые команды добавляются сюда
function sim_rpg.jobs.execute(self, cmd, pos)
	if cmd == "stop" then
		sim_rpg.jobs.stop(self)
	elseif cmd == "sleep" then
		sim_rpg.jobs.sleep(self, pos)
	end
end