class_name Seasons
## What a season looks like and what it changes in the rules.
const LAYERS := ["sand_03", "aerial_sand", "gravelly_sand", "brown_mud_dry", "aerial_grass_rock", "leafy_grass", "withered_grass", "snow_02", "snow_field_aerial", "rock_face_04", "rocky_terrain_02", "gravel_road", "asphalt_02", "dry_mud_field_001", "forest_leaves_03", "yellow_plaster_02", "concrete_wall_007", "red_sandstone_wall", "damp_sand", "burned_ground_01"]
const RULES := {
	"spring": {"text": "Mud: vehicles are slower off the road. Rivers are high, fords are closed.", "mud": 0.78, "sight": 1.0, "dust": 0.5},
	"summer": {"text": "Dry and clear: everyone sees farther, but vehicles raise big dust clouds.", "mud": 1.0, "sight": 1.1, "dust": 1.5},
	"autumn": {"text": "Morning fog: everyone sees less far.", "mud": 0.92, "sight": 0.85, "dust": 0.7},
	"winter": {"text": "Snow: vehicles are slower off the road. Rivers and lakes freeze, so armies can cross the ice.", "mud": 0.86, "sight": 1.0, "dust": 0.6},
}
## Ground layers: a, b = open ground, veg, road, plus tints.
const LOOK := {
	"desert": {
		"spring": {"a": 0, "b": 2, "veg": 5, "road": 3, "ca": Color(0.86, 0.90, 0.90), "cb": Color(0.84, 0.85, 0.82), "cv": Color(0.80, 0.84, 0.56), "grass": Color(0.20, 0.215, 0.080), "grass2": Color(0.32, 0.29, 0.125), "amount": 0.55},
		"summer": {"a": 0, "b": 2, "veg": 6, "road": 3, "ca": Color(0.96, 0.99, 0.98), "cb": Color(0.95, 0.94, 0.90), "cv": Color(0.95, 0.90, 0.66), "grass": Color(0.32, 0.265, 0.125), "grass2": Color(0.43, 0.345, 0.18), "amount": 0.35},
		"autumn": {"a": 0, "b": 13, "veg": 6, "road": 3, "ca": Color(0.88, 0.88, 0.86), "cb": Color(0.88, 0.86, 0.80), "cv": Color(0.88, 0.76, 0.54), "grass": Color(0.31, 0.225, 0.105), "grass2": Color(0.40, 0.305, 0.155), "amount": 0.4}},
	"green": {
		"spring": {"a": 5, "b": 3, "veg": 5, "road": 3, "ca": Color(0.98, 1.10, 0.62), "cb": Color(0.80, 0.80, 0.62), "cv": Color(0.90, 1.0, 0.55), "grass": Color(0.115, 0.180, 0.040), "grass2": Color(0.20, 0.26, 0.07), "amount": 1.0},
		"summer": {"a": 5, "b": 6, "veg": 5, "road": 3, "ca": Color(0.78, 0.98, 0.54), "cb": Color(0.84, 0.92, 0.56), "cv": Color(0.76, 0.94, 0.50), "grass": Color(0.105, 0.145, 0.040), "grass2": Color(0.21, 0.225, 0.075), "amount": 1.0},
		"autumn": {"a": 6, "b": 14, "veg": 14, "road": 3, "ca": Color(0.80, 0.80, 0.52), "cb": Color(0.74, 0.66, 0.52), "cv": Color(0.80, 0.72, 0.50), "grass": Color(0.27, 0.235, 0.095), "grass2": Color(0.42, 0.345, 0.155), "amount": 0.9}},
	"winter": {"a": 8, "b": 7, "veg": 3, "road": 3, "ca": Color(0.90, 0.95, 1.04), "cb": Color(0.86, 0.91, 1.0), "cv": Color(0.80, 0.78, 0.75), "grass": Color(0.24, 0.205, 0.15), "grass2": Color(0.36, 0.32, 0.26), "amount": 0.25},
}
static func look(biome: String, season: String) -> Dictionary: return LOOK.winter if season == "winter" else LOOK[biome][season]
