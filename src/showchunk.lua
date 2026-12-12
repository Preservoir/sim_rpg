-- sim_rpg/src/showchunk.lua
-- Визуализация границ чанка. Только детерминированные маркеры:
-- точные координаты, один размер, одно время жизни. Ни спавнера, ни случайности.

sim_rpg.showchunk = {}

local CHUNK = 16
local STEP  = 2   -- шаг маркеров вдоль ребра: 16/2 + 1 = 9 маркеров на ребро
local SIZE  = 2   -- размер одного маркера
local LIFE  = 5   -- сек до исчезновения всех маркеров разом

-- 12 рёбер куба чанка: из 8 вершин соединяем те,
-- что отличаются ровно одной координатой (28 пар минус диагонали).
local function chunk_edges(cx, cy, cz)
	local x1, y1, z1 = cx + CHUNK, cy + CHUNK, cz + CHUNK
	local v = {
		{ cx, cy, cz }, { x1, cy, cz }, { cx, cy, z1 }, { x1, cy, z1 },
		{ cx, y1, cz }, { x1, y1, cz }, { cx, y1, z1 }, { x1, y1, z1 },
	}
	local edges = {}
	for i = 1, 7 do
		for j = i + 1, 8 do
			local d = (v[i][1] ~= v[j][1] and 1 or 0)
			        + (v[i][2] ~= v[j][2] and 1 or 0)
			        + (v[i][3] ~= v[j][3] and 1 or 0)
			if d == 1 then
				edges[#edges + 1] = {
					{ x = v[i][1], y = v[i][2], z = v[i][3] },
					{ x = v[j][1], y = v[j][2], z = v[j][3] },
				}
			end
		end
	end
	return edges
end

-- Точки на ребре строго через STEP блоков, включая оба конца
local function edge_points(a, b)
	local pts = {}
	for t = 0, CHUNK, STEP do
		pts[#pts + 1] = {
			x = a.x + (b.x - a.x) * t / CHUNK,
			y = a.y + (b.y - a.y) * t / CHUNK,
			z = a.z + (b.z - a.z) * t / CHUNK,
		}
	end
	return pts
end

function sim_rpg.showchunk.show(player, center)
	local name = player:get_player_name()

	local cx = CHUNK * math.floor(center.x / CHUNK)
	local cy = CHUNK * math.floor(center.y / CHUNK)
	local cz = CHUNK * math.floor(center.z / CHUNK)

	for _, e in ipairs(chunk_edges(cx, cy, cz)) do
		for _, p in ipairs(edge_points(e[1], e[2])) do
			core.add_particle({
				pos             = p,
				velocity        = { x = 0, y = 0, z = 0 },
				acceleration    = { x = 0, y = 0, z = 0 },
				expirationtime  = LIFE,
				size            = SIZE,
				collisiondetection = false,
				texture         = "sim_scepter.png",
				glow            = 14,
				playername      = name,
			})
		end
	end

	core.chat_send_player(name,
		("[sim_rpg] Чанк: X %d..%d, Y %d..%d, Z %d..%d (каркас 5 сек)")
			:format(cx, cx + CHUNK - 1, cy, cy + CHUNK - 1, cz, cz + CHUNK - 1))
end