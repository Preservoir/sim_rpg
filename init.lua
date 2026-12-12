sim_rpg = {}

local modpath = core.get_modpath("sim_rpg")

-- загружать в правильном порядке по зависимостям

dofile(modpath .. "/src/simsnpc.lua")
dofile(modpath .. "/src/physics.lua")
dofile(modpath .. "/src/poi.lua")
dofile(modpath .. "/src/nav.lua")
dofile(modpath .. "/src/visual.lua")
dofile(modpath .. "/src/jobs.lua")
dofile(modpath .. "/src/entity.lua")
dofile(modpath .. "/src/showchunk.lua")
dofile(modpath .. "/src/items.lua")
dofile(modpath .. "/src/scepter.lua")
dofile(modpath .. "/src/schedule.lua")
dofile(modpath .. "/src/dialog.lua")
dofile(modpath .. "/src/commands.lua")
