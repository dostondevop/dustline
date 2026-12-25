class_name Seasons
## What a season looks like and what it changes in the rules.
const MEAN := [Color(0.149, 0.117, 0.077), Color(0.349, 0.260, 0.221), Color(0.290, 0.161, 0.075), Color(0.196, 0.122, 0.058), Color(0.170, 0.123, 0.027), Color(0.319, 0.235, 0.105), Color(0.421, 0.301, 0.199), Color(0.378, 0.378, 0.387), Color(0.258, 0.259, 0.315), Color(0.097, 0.069, 0.044), Color(0.083, 0.079, 0.014), Color(0.192, 0.099, 0.051), Color(0.113, 0.112, 0.099), Color(0.135, 0.102, 0.064), Color(0.070, 0.046, 0.018), Color(0.137, 0.098, 0.057), Color(0.257, 0.224, 0.156), Color(0.269, 0.209, 0.151), Color(0.205, 0.114, 0.040), Color(0.153, 0.115, 0.082)]      # average colour of each photo in light values, used by the grass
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
		"spring": {"a": 0, "b": 2, "veg": 5, "road": 3, "ca": Color(0.86, 0.90, 0.90), "cb": Color(0.84, 0.85, 0.82), "cv": Color(0.80, 0.84, 0.56), "grass": Color(0.20, 0.215, 0.080), "grass2": Color(0.32, 0.29, 0.125), "amount": 0.34},
		"summer": {"a": 0, "b": 2, "veg": 6, "road": 3, "ca": Color(0.96, 0.99, 0.98), "cb": Color(0.95, 0.94, 0.90), "cv": Color(0.95, 0.90, 0.66), "grass": Color(0.31, 0.27, 0.165), "grass2": Color(0.40, 0.345, 0.22), "amount": 0.16},
		"autumn": {"a": 0, "b": 13, "veg": 6, "road": 3, "ca": Color(0.88, 0.88, 0.86), "cb": Color(0.88, 0.86, 0.80), "cv": Color(0.88, 0.76, 0.54), "grass": Color(0.27, 0.225, 0.135), "grass2": Color(0.35, 0.295, 0.185), "amount": 0.2}},
	"green": {
		"spring": {"a": 5, "b": 3, "veg": 5, "road": 3, "ca": Color(0.86, 0.96, 0.60), "cb": Color(0.78, 0.78, 0.62), "cv": Color(0.82, 0.90, 0.55), "grass": Color(0.115, 0.180, 0.040), "grass2": Color(0.20, 0.26, 0.07), "amount": 1.0, "mead": 0.28, "crop": Vector3(0.10, 0.165, 0.035)},
		"summer": {"a": 5, "b": 6, "veg": 5, "road": 3, "ca": Color(0.72, 0.83, 0.52), "cb": Color(0.78, 0.82, 0.57), "cv": Color(0.70, 0.80, 0.50), "grass": Color(0.105, 0.145, 0.040), "grass2": Color(0.21, 0.225, 0.075), "amount": 1.0, "mead": 0.52, "crop": Vector3(0.30, 0.235, 0.080)},
		"autumn": {"a": 6, "b": 14, "veg": 14, "road": 3, "ca": Color(0.80, 0.80, 0.52), "cb": Color(0.74, 0.66, 0.52), "cv": Color(0.80, 0.72, 0.50), "grass": Color(0.23, 0.215, 0.095), "grass2": Color(0.38, 0.325, 0.165), "amount": 0.95, "mead": 0.62, "mg": Vector3(0.118, 0.152, 0.032), "my": Vector3(0.292, 0.232, 0.060), "crop": Vector3(0.275, 0.200, 0.085)}},
	"winter": {"a": 8, "b": 7, "veg": 3, "road": 3, "ca": Color(0.90, 0.95, 1.04), "cb": Color(0.86, 0.91, 1.0), "cv": Color(0.80, 0.78, 0.75), "grass": Color(0.24, 0.205, 0.15), "grass2": Color(0.36, 0.32, 0.26), "amount": 0.02, "crop": Vector3(0.21, 0.16, 0.10)},
}
static func look(biome: String, season: String) -> Dictionary: return LOOK.winter if season == "winter" else LOOK[biome][season]
