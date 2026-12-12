# sim_rpg
Mod for Luanti featuring customizable NPCs running peaceful household

## 1. Quick impatient start.
1.1. Install mod.  
1.2. Activate mod in main game menu for one world.  
1.3. Run world in Creative mode.  
1.3. Make sure you have privs. Type in game chat: /grantme all  
1.4. Take "egg_npc" and "scepter" from recipe list.  
1.5. Egg -> right-click on anything.  
1.6. Scepter -> right-click on NPC.  
1.7. Have fun.  

## 2. Disclaimers
2.1. Release 0.2 comes with no guarantee of compatibility or stability. Tested only on PC / Windows / Luanti 5.18.1 portable / Minetest Game / no side mods.  
2.2. Yes I'm vibecoder. Marked as 100% coded by AI. Actually <100% but without modern LLM this mod could never be released. Yet, please appreciate my contribution, too: understanding Lua, understanding Luanti modding, understanding and using LLM, understanding and using Git, understanding and applying legal (licensing) realm. MANY hours of debugging. Writing this manual manually, all in all :)  
   
## 3. Detailed documentation
Name and conception of this mod inspired by two famous programs. One has "sim" in its name form v.1 to v.4. Another one is for making "rpg".  
Main idea is to simulate peaceful householding life in Luanti worlds. I've studied thousands of mods and found nothing close, as of today (Dec.2026). What I have tried, either don't work at all, or operate totally out of my (Player's) control. So I had to build all by myself.  
NPCs tend to "live" inside one mapblock unless resettled by player's direct commands. To learn what is "mapblock" (officially) or conventional synonym "chunk", please refer to Luanti guides https://docs.luanti.org/for-engine-devs/basic-data-structures/).  
Item 'egg_npc' added in game. Texture 'egg_npc.png' initially AI generated, resized, recolored by myself.  
Item 'scepter' added in game. Texture 'scepter.png' painted by myself.  
FIXME 1 formspec added in game. Exact buttons and commands are subject to regular modification.  
Model 'character.b3d' and texture 'character.png' from Minetest Game by Luanti copied into sim_rpg mod folders for convenience.  
Items 'egg_npc" and 'scepter' require Creative privilege to be obtained.  
Items 'egg_npc" and 'scepter' require no privileges to be used.  
While in hand, right-click 'egg_npc' on any node to spawn and NPC.  
Default NPC state is idle. Use mod mechanics to command them.  
Default NPC name is randomly taken from mod code. Use mod mechanics to rename them.  
While in hand, right-click 'scepter' to call formspec menu.  
Click on menu commands accordingly to their headers.  
Fundamental command pattern is: "Go to x,y,z and start doing Something".  
Available destination coordinates are taken from the chunk where NPC is currently located.  
If you wand NPC to reach exact node, discover target node coordinates. Use debug info mode (F5) or some navigation mod.  
Any NPC action is available at any position inside the current chunk.  
As of now, NPCs can walk as player does: across snow, stairs, any half-nodes. Please don't expect too much pathfinding AI. Best, settle them inside flat house.  

## 4. Roadmap
#### 4.1. No's
4.1.1. I don't need any combat & survival mechanics for my NPCs. We already have tons of aggressive monster mobs.  
4.1.2. I don't need any inventory & logistics mechanics for my NPCs. We already have tons of industrial mods to process items.  
4.1.3. My NPCs are more of decoration: they do not actually "starve", they do not actually "work". I feel satisfied with that.  
4.1.4. I don't plan any crafting recipes. In solo, use Creative mode. If you are a server admin, use shop prices from zero to high, you know what to do.  
#### 4.2. Maybe's
4.2.1. I'm not an artist even more so 3D modeler. If you want new skeletons, textures, animations, commands,- please deliver Luanti-compatible models (.b3d, .png) and I'll extend mod with them.  
4.2.2. If you really really want your CPU burned with horde of these guys, let's discuss a random NPC spawn mechanics.  
4.2.3. You still can fork this mod to any direction, as long as you are able to do it and follow Luanti ideology.  
#### 4.3. ToDo
4.3.1. More commands / animations.  
4.3.2. Customizable all-day-long personal schedule for each NPC.  
4.3.3. NPCs use stairs so that they can live in multistory houses.  
4.3.4. More 3D models and/or next paragraph.  
4.3.5. Standardized spritesheet-based models for extra easy appending by users.  
4.3.6. Infinite improvements of pathfinding.  
4.3.7. SkinsDB integration.  
4.3.8. Naming.  
4.3.9. Dialogues.  
4.3.10. Save status on game shutdown.  
4.3.11. Fear of height.  
4.3.12. Fear of lava.  
4.3.13. Swimming in water.  

## 5. Boring stuff
#### 5.1. License
MIT
#### 5.2. 
