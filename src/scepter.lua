-- sim_rpg/src/scepter.lua
-- Скипетр управления NPC: регистрация предмета и formspec-меню.
-- Вся механика — в jobs.lua (команды) и showchunk.lua (границы чанка).

sim_rpg.scepter = {}

core.register_tool("sim_rpg:sim_scepter", {
	description     = "Scepter of Command",
	inventory_image = "sim_scepter.png",
	wield_image     = "sim_scepter.png",
	stack_max       = 1,
	-- без tool_capabilities: скипетр не бьёт, только управляет
})

function sim_rpg.scepter.show_menu(player, self)
	local npc_pos = self.object:get_pos()
	local beds = sim_rpg.poi.find_in_chunk(npc_pos)
	local record = sim_rpg.simsnpc.get(self.id)

	local fs = ("size[10,%.1f]"):format(1.6 + math.max(#beds, 1) * 0.9)
	fs = fs .. ("label[0.3,0.3;NPC: %s — выбор команды]")
		:format(record and record.name or "?")

	if #beds == 0 then
		fs = fs .. "label[0.5,1.1;В этом чанке кроватей нет]"
	else
		for i, bed in ipairs(beds) do
			local btn = ("sleep_%d_%d_%d_%d"):format(self.id, bed.x, bed.y, bed.z)
			local lab = ("Спать (%d, %d, %d)"):format(bed.x, bed.y, bed.z)
			fs = fs .. ("button[0.5,%.1f;4.5,0.8;%s;%s]"):format(0.8 + i * 0.9, btn, lab)
		end
	end

	fs = fs .. "button[5.5,0.8;4,0.8;chunk;Показать чанк]"

	player:get_meta():set_string("sim_rpg_menu_npc", tostring(self.id))

	core.show_formspec(player:get_player_name(), "sim_rpg:scepter_menu", fs)
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "sim_rpg:scepter_menu" then return false end

	if fields.chunk then
		local id = player:get_meta():get_string("sim_rpg_menu_npc")
		local entity = sim_rpg.actors[id]
		local center = entity and entity.object:get_pos() or player:get_pos()
		sim_rpg.showchunk.show(player, center)
		return true
	end

	for name in pairs(fields) do
		if name:sub(1, 6) == "sleep_" then
			local id, x, y, z = name:match("^sleep_(%S+)_(%S+)_(%S+)_(%S+)$")
			if id then
				local entity = sim_rpg.actors[id]
				if not entity then
					core.chat_send_player(player:get_player_name(),
						"[sim_rpg] NPC сейчас выгружен — чанк далеко.")
					return true
				end
				local bed_pos = vector.new(tonumber(x), tonumber(y), tonumber(z))
				core.chat_send_player(player:get_player_name(),
					("[sim_rpg] %s идёт спать: (%d, %d, %d)")
						:format(sim_rpg.simsnpc.get(entity.id).name, bed_pos.x, bed_pos.y, bed_pos.z))
				sim_rpg.jobs.sleep(entity, bed_pos)
			end
			return true
		end
	end
	return false
end)