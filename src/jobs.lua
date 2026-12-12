-- sim_rpg/src/jobs.lua
-- Команды NPC. Универсальная механика: дойти до точки (по прямой) ->
-- играть заданную анимацию бесконечно, пока не придёт новая команда.
-- POI-поиска больше нет: точку и действие выбирает игрок.

sim_rpg.jobs = {}

-- Код команды (приходит из scepter.lua) -> имя приёмника прибытия
local ARRIVE = {
	sleep = "sleep_in",
	work  = "work_in",
	stand = "stand_in",
}

function sim_rpg.jobs.stop(self)
	self.target_pos = nil
	self.arrive_action = nil
	self.arrive_pos = nil
	sim_rpg.visual.set_action(self, "stand")
end

-- Приёмники прибытия: nav.step по достижении точки вызывает
-- sim_rpg.visual[<arrive_action>](self, arrive_pos).
-- Пока живём здесь; на ревизии visual.lua переедут к анимациям.

function sim_rpg.visual.sleep_in(self, pos)
	sim_rpg.visual.lay(self, pos)
	self.lay_until = nil  -- таймер «полежал 15 сек» отключён: лежит, пока не разбудят
end

function sim_rpg.visual.work_in(self, pos)
	self.action = "work"
	-- кадры «рубящего» взмаха стоковой модели — универсальная иллюзия труда;
	-- отдельная анимация «работы» появится в ревизии visual.lua
	self.object:set_animation({ x = 189, y = 198 }, 30)
end

function sim_rpg.visual.stand_in(self, pos)
	sim_rpg.visual.set_action(self, "stand")
end

-- Запуск команды. Проверку чанка сняли: игрок командует явно,
-- значит имеет право послать NPC в любую точку — механика «домашнего
-- чанка» остаётся только в nav.lua как справочная, команды её не читают.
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

	self.target_pos = pos
	self.arrive_pos = pos
	self.arrive_action = arrive
	sim_rpg.visual.set_action(self, "walk")
	return true
end
