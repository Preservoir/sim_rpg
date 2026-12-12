-- sim_rpg/src/scepter.lua
-- Скипетр: регистрация предмета + formspec-меню команд.
-- Механики здесь нет: команды исполняет jobs, каркас рисует showchunk.

sim_rpg.scepter = {}

local CHUNK = 16  -- согласовано с showchunk.lua и nav.lua

core.register_tool("sim_rpg:sim_scepter", {
	description     = "Scepter of Command",
	inventory_image = "sim_scepter.png",
	wield_image     = "sim_scepter.png",
	stack_max       = 1,
	-- без tool_capabilities: скипетр не бьёт, только управляет
})

-- Действия меню: подпись для игрока + код команды
local ACTIONS = {
	{ label = "Спать",    cmd = "sleep" },
	{ label = "Работать", cmd = "work"  },
	{ label = "Стоять",   cmd = "stand" },
}

local ACTION_LABELS = {}
for i, a in ipairs(ACTIONS) do ACTION_LABELS[i] = a.label end

-- Смещения внутри чанка: 0..15 от угла чанка
local OFFSETS = {}
for i = 0, CHUNK - 1 do OFFSETS[i + 1] = tostring(i) end

function sim_rpg.scepter.show_menu(player, self)
	local record = sim_rpg.simsnpc.get(self.id)

	local fs = "size[12,4]"
	fs = fs .. ("label[0.3,0.3;NPC: %s — команда]")
		:format(record and record.name or "?")

	-- главная строка: действие + X + Z, всё в один ряд
	fs = fs .. "label[0.3,0.9;Действие]"
	fs = fs .. "dropdown[0.3,1.2;3,0.8;action;" .. table.concat(ACTION_LABELS, ",") .. ";1]"
	fs = fs .. "label[3.8,0.9;X чанка]"
	fs = fs .. "dropdown[3.8,1.2;3,0.8;offset_x;" .. table.concat(OFFSETS, ",") .. ";1]"
	fs = fs .. "label[7.3,0.9;Z чанка]"
	fs = fs .. "dropdown[7.3,1.2;3,0.8;offset_z;" .. table.concat(OFFSETS, ",") .. ";1]"

	-- разделитель: тонкий бокс во всю ширину
	fs = fs .. "box[0.3,2.4;11.4,0.05;#808080]"

	-- нижняя строка: чанк слева, пустое место в центре, выполнение справа
	fs = fs .. "button[0.3,2.8;3,0.8;chunk;Показать чанк]"
	fs = fs .. "button[8.7,2.8;3,0.8;execute;Выполнить]"

	-- запоминаем, чьё меню открыто
	player:get_meta():set_string("sim_rpg_menu_npc", tostring(self.id))

	core.show_formspec(player:get_player_name(), "sim_rpg:scepter_menu", fs)
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "sim_rpg:scepter_menu" then return false end

	local id = player:get_meta():get_string("sim_rpg_menu_npc")

	if fields.chunk then
		local entity = sim_rpg.actors[id]
		local center = entity and entity.object:get_pos() or player:get_pos()
		sim_rpg.showchunk.show(player, center)
		return true
	end

	if fields.execute then
		local entity = sim_rpg.actors[id]
		if not entity then
			core.chat_send_player(player:get_player_name(),
				"[sim_rpg] NPC сейчас выгружен — чанк далеко.")
			return true
		end

		-- подпись действия -> код команды
		local cmd
		for _, a in ipairs(ACTIONS) do
			if fields.action == a.label then cmd = a.cmd end
		end
		if not cmd then return true end

		local ox = tonumber(fields.offset_x)
		local oz = tonumber(fields.offset_z)
		if not ox or not oz then return true end

		-- угол чанка считаем сейчас, а не при отрисовке меню
		local pos = entity.object:get_pos()
		local cx = CHUNK * math.floor(pos.x / CHUNK)
		local cz = CHUNK * math.floor(pos.z / CHUNK)

		local target = vector.new(cx + ox, pos.y, cz + oz)

		core.chat_send_player(player:get_player_name(),
			("[sim_rpg] %s: %s -> (%d, %d)")
				:format(sim_rpg.simsnpc.get(entity.id).name, cmd, target.x, target.z))

		sim_rpg.jobs.execute(entity, cmd, target)
		return true
	end

	return false
end)
