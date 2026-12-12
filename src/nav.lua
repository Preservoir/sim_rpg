-- sim_rpg/src/nav.lua
-- Движение к точке + ограничение «домашний чанк».

sim_rpg.nav = {}

local CHUNK_SIZE = 16

function sim_rpg.nav.chunk_key(pos)
	return ("%d_%d_%d"):format(
		math.floor(pos.x / CHUNK_SIZE),
		math.floor(pos.y / CHUNK_SIZE),
		math.floor(pos.z / CHUNK_SIZE)
	)
end

-- Проверка: можно ли идти в эту точку (в пределах домашнего чанка)
function sim_rpg.nav.can_go_to(npc_id, target_pos)
	local record = sim_rpg.simsnpc.get(npc_id)
	if not record then return false end

	local home_key = record.chunk_key
	local target_key = sim_rpg.nav.chunk_key(target_pos)

	-- Если чанки разные — нельзя (без команды игрока)
	return home_key == target_key
end

-- Запуск движения к точке. Возвращает true, если начали идти.
function sim_rpg.nav.start_goto(self, target_pos, speed)
	speed = speed or 2.0

	if not sim_rpg.nav.can_go_to(self.id, target_pos) then
		-- Можно добавить звук/частицы «нельзя», пока тишина
		return false
	end

	self.target_pos = target_pos
	self.move_speed = speed
	self.action = "walk"
	return true
end

-- Шаг движения: идём к target_pos по прямой
function sim_rpg.nav.step(self, dtime)
	if not self.target_pos then return end

	local vel = self.object:get_velocity()
	local diff = vector.subtract(self.target_pos, self.object:get_pos())
	local dist = vector.length(diff)

	if dist < 0.4 then
		self.target_pos = nil
		vel.x, vel.z = 0, 0
		self.object:set_velocity(vel)

		local after = self.arrive_action
		local at = self.arrive_pos
		self.arrive_action = nil
		self.arrive_pos = nil

		if after and sim_rpg.visual[after] then
			sim_rpg.visual[after](self, at)
		else
			sim_rpg.visual.set_action(self, "stand")
		end
		return
	end

	local move = self.move_speed * dtime
	if move > dist then move = dist end
	local dir = vector.normalize(diff)
	vel.x = dir.x * move
	vel.z = dir.z * move
	self.object:set_velocity(vel)
end