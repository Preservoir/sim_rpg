-- sim_rpg/src/jobs.lua
-- Команды NPC. Универсальная механика: дойти до точки (по прямой) ->
-- играть заданную анимацию бесконечно, до новой команды.
-- Точку и действие выбирает игрок; POI-поиска больше нет.

sim_rpg.jobs = {}

-- Код команды (приходит из scepter.lua) -> имя приёмника прибытия
local ARRIVE = {
	sleep = "sleep_in",
	work  = "work_in",
	stand = "stand_in",
}

local WALK_SPEED = 2.0  -- блоков в секунду; эталонная скорость NPC

function sim_rpg.jobs.stop(self)
	self.target_pos = nil
	self.arrive_action = nil
	self.arrive_pos = nil
	sim_rpg.visual.set_action(self, "stand")
end

function sim_rpg.jobs.execute(self, cmd, pos)
	if cmd == "stop" then
		sim_rpg.jobs.stop(self)
		return true
	end

	local arrive = ARRIVE[cmd]
	if not arrive then return false end

	-- уже на месте — прибытие сразу, без прогулки
	if vector.distance(self.object:get_pos(), pos) < 1.5 then
		sim_rpg.visual[arrive](self, pos)
		return true
	end

	-- КЛЮЧЕВАЯ строка: скорость обязана быть задана до старта.
	-- Раньше execute ставил target_pos напрямую, минуя nav.start_goto,
	-- и NPC шёл со скоростью по умолчанию из entity.lua (~0.2 м/с).
	self.move_speed = WALK_SPEED
	self.target_pos = pos
	self.arrive_pos = pos
	self.arrive_action = arrive
	self.nav_last_pos = nil
	self.stuck_time = nil
	sim_rpg.visual.set_action(self, "walk")
	return true
end
