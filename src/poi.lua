-- sim_rpg/src/poi.lua
-- Реестр POI. Решение «что такое POI» — за программистом.

sim_rpg.poi = {}

sim_rpg.poi.registry = {
	"beds:bed_bottom",
	"beds:bed_top",
}

local POI_SET = {}
for _, name in ipairs(sim_rpg.poi.registry) do
	POI_SET[name] = true
end

local CHUNK = 16
local NEIGHBORS = {
	{ x =  1, z =  0 }, { x = -1, z =  0 },
	{ x =  0, z =  1 }, { x =  0, z = -1 },
}

-- Все POI в чанке точки pos. Одна кровать = две ноды, берём bed_bottom,
-- bed_top рядом с bed_bottom пропускаем, чтобы не плодить дубли кнопок.
function sim_rpg.poi.find_in_chunk(pos)
	local cx = CHUNK * math.floor(pos.x / CHUNK)
	local cy = CHUNK * math.floor(pos.y / CHUNK)
	local cz = CHUNK * math.floor(pos.z / CHUNK)

	local found = {}

	for x = cx, cx + CHUNK - 1 do
	for y = cy, cy + CHUNK - 1 do
	for z = cz, cz + CHUNK - 1 do
		local node = core.get_node({ x = x, y = y, z = z })
		if POI_SET[node.name] then
			local use = true
			if node.name == "beds:bed_top" then
				for _, d in ipairs(NEIGHBORS) do
					local n = core.get_node({ x = x + d.x, y = y, z = z + d.z })
					if n.name == "beds:bed_bottom" then
						use = false
						break
					end
				end
			end
			if use then
				table.insert(found, { x = x, y = y, z = z })
			end
		end
	end
	end
	end

	return found
end