# This function is used by reds_vehicles:define/action/type/modify_transform to premultiply the parameter scale by its precision.
#
# The premultiplication is done by abusing how display entities decompose 4x4 transformation matrices:
# 1) Set value in the top-left corner of the matrix to the first number
# 2) Set the value in the bottom-right corner of the matrix to the reciprocal of the second number
# 3) Write the matrix to the display entity's "transformation" field
# 4) The result will be stored in the first element of the display entity's "transformation.scale" array
#
# This MUST be called using /execute summon minecraft:block_display, otherwise the block display might not be selectable by commands
# if a player hasn't joined the server yet.

# Add tag for emergency cleanup - this SHOULDN'T ever matter if the /kill command below gets run
tag @s add vehicle.temp.premultiply

# Perform the premultiplication using display entity magic
data modify storage reds_vehicles:definitions args.transform set value [1.0f,0.0f,0.0f,0.0f,0.0f,0.0f,0.0f,0.0f,0.0f,0.0f,0.0f,0.0f,0.0f,0.0f,0.0f,1.0f]
data modify storage reds_vehicles:definitions args.transform[0] set from storage reds_vehicles:definitions working_action.arguments.scale
execute store result storage reds_vehicles:definitions args.transform[15] float 1.0 run scoreboard players get vehicle.score_precision vehicle.local
data modify entity @e[tag=vehicle.temp.premultiply,type=minecraft:block_display,limit=1] transformation set from storage reds_vehicles:definitions args.transform
data modify storage reds_vehicles:definitions working_action.arguments.scale set from entity @e[tag=vehicle.temp.premultiply,type=minecraft:block_display,limit=1] transformation.scale[0]

# Clean up temporary storage and entity
data remove storage reds_vehicles:definitions args.transform
kill @s[type=minecraft:block_display]
