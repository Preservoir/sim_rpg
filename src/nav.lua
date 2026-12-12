-- sim_rpg/src/nav.lua
-- Движение к точке по прямой. Автоподъём на низкие препятствия
-- (ступеньки, снежный наст) — сущностный аналог авто-шага игрока.
-- Полный поиск пути — на будущее.

sim_rpg.nav = {}

local CHUNK_SIZE = 16

local JUMP_SPEED = 5.0  -- хватает на подъём чуть выше полного блока

function sim_rpg.nav.chunk_key(pos)
	return ("%d_%d_%d"):format(
		math.floor(pos.x / CHUNK_SIZE),
		math.floor(pos.y / CHUNK_SIZE),
		math.floor(pos.z / CHUNK_SIZE)
	)
end

function sim_rpg.nav.can_go_to(npc_id, target_pos)
	local record = sim_rpg.simsnpc.get(npc_id)
	if not record then return false end

	local home_key = record.chunk_key
	local target_key = sim_rpg.nav.chunk_key(target_pos)

	return home_key == target_key
end

function sim_rpg.nav.start_goto(self, target_pos, speed)
	speed = speed or 2.0

	if not sim_rpg.nav.can_go_to(self.id, target_pos) then
		return false
	end

	self.target_pos = target_pos
	self.move_speed = speed
	self.action = "walk"
	self.nav_last_pos = nil
	self.stuck_time = nil
	return true
end

-- Шаг движения: идём к target_pos по прямой
function sim_rpg.nav.step(self, dtime)
	if not self.target_pos then return end

	local pos = self.object:get_pos()

	-- Дистанция только по горизонтали: Y у цели и у NPC почти никогда
	-- не совпадает (снег, пригорки), а вертикально мы не навигируем.
	-- Без этого NPC, стоя на цели, вечно «шёл бы» из-за разницы высот.
	local diff = vector.subtract(self.target_pos, pos)
	diff.y = 0
	local dist = vector.length(diff)

	if dist < 0.4 then
		self.target_pos = nil
		local vel = self.object:get_velocity()
		vel.x, vel.z = 0, 0
		self.object:set_velocity(vel)

		self.nav_last_pos = nil
		self.stuck_time = nil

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

	local dir = vector.normalize(diff)
	local vel = self.object:get_velocity()

	-- ВАЖНО: set_velocity ждёт метры в СЕКУНДУ. Раньше сюда попадал
	-- путь за кадр (speed * dtime) — отсюда черепаший шаг.
	vel.x = dir.x * self.move_speed
	vel.z = dir.z * self.move_speed

	-- Автоподъём: если за кадр NPC почти не сдвинулся, хотя скорость
	-- задана — упёрся в ступеньку/снег. Копим «застревание» и толкаемся.
	local last = self.nav_last_pos
	if last then
		local moved = vector.distance(
			vector.new(pos.x, 0, pos.z),
			vector.new(last.x, 0, last.z))
		if moved < self.move_speed * dtime * 0.3 then
			self.stuck_time = (self.stuck_time or 0) + dtime
			if self.stuck_time > 0.15 and math.abs(vel.y) < 0.5 then
				vel.y = JUMP_SPEED
				self.stuck_time = 0
			end
		else
			self.stuck_time = nil
		end
	end
	self.nav_last_pos = vector.copy(pos)

	self.object:set_velocity(vel)
end
