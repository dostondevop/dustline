class_name MapPlans
## Twenty more battlefields. Same rules as Maps.DEFS: one share of the plan is written down, the rest is that share turned around the centre.
static func v(x: float, y: float) -> Vector2: return Vector2(x, y)
static func turned(l: Array, n: int) -> Array: return l.map(func(p): return Maps.rot(p, 1, n))
## A line through the centre that looks the same from both ends.
static func through(half: Array) -> Array:
	var o := half.duplicate(); o.append(Vector2.ZERO)
	for i in range(half.size() - 1, -1, -1): o.append(-half[i])
	return o

static func all() -> Dictionary:
	var cross := through([v(-300, -34), v(-190, 16), v(-120, 20), v(-60, -8)]); var big := through([v(-345, 40), v(-250, 14), v(-170, -16), v(-90, 10)])
	return {
	# --- two players ---------------------------------------------------------------------------------------
	"oasis": {"name": "Palm Oasis", "players": 2, "half": 160.0, "sym": 2, "biome": "desert", "seed": 41, "about": "A lake under palms in the middle of the sand. Two roads lead round it.",
		"starts": [v(-108, 98)], "dumps": [v(-138, 66), v(-72, 130), v(-116, 6)], "ponds": [{"p": v(0, 0), "r": 34.0, "once": true}],
		"towns": [{"p": v(-66, -34), "n": 10}, {"p": v(20, 78), "n": 6}], "mesas": [{"p": v(-128, -76), "r": 15.0, "h": 8.0, "ramps": [0.4]}],
		"roads": [[v(-108, 98), v(-84, 40), v(-66, -34), v(-24, -72), v(40, -96), v(108, -98)]], "fields": [v(-46, 34)], "trees": 60, "water_trees": 240},
	"ravine": {"name": "Dry Ravine", "players": 2, "half": 160.0, "sym": 2, "biome": "desert", "seed": 52, "about": "A wall of rock with three gaps. Whoever closes the gaps wins.",
		"starts": [v(-114, 60)], "dumps": [v(-140, 24), v(-104, 108), v(-60, 118), v(-120, -50)], "ridges": [{"pts": [v(-34, 150), v(-26, 112), v(-22, 78)], "w": 12.0, "h": 16.0}, {"pts": [v(-10, 44), v(-6, 30), v(-14, 18)], "w": 10.0, "h": 13.0}],
		"towns": [{"p": v(-66, 14), "n": 8}, {"p": v(-70, -104), "n": 9}], "roads": [[v(-114, 60), v(-66, 14), v(-30, 0), v(0, 0)], [v(-66, 14), v(-84, -50), v(-70, -104), v(-20, -108)]], "fields": [v(-126, -96)], "trees": 90},
	"quarry": {"name": "Stone Quarry", "players": 2, "half": 160.0, "sym": 2, "biome": "desert", "seed": 63, "about": "Old works between heaps of stone. Good cover, few straight lines of fire.",
		"starts": [v(-112, -96)], "dumps": [v(-138, -62), v(-72, -128), v(-126, 6), v(-20, -92)], "towns": [{"p": v(0, 0), "n": 14, "works": true, "once": true}, {"p": v(-96, 70), "n": 7, "works": true}],
		"mesas": [{"p": v(-52, -40), "r": 14.0, "h": 7.0, "ramps": [2.4]}, {"p": v(-44, 58), "r": 17.0, "h": 9.0, "ramps": [-1.2, 1.9]}, {"p": v(-34, 122), "r": 12.0, "h": 10.0, "ramps": []}],
		"roads": [[v(-112, -96), v(-92, -30), v(-46, 0), v(0, 0)], [v(-92, -30), v(-96, 70), v(-70, 112)]], "fields": [], "trees": 60},
	"orchard": {"name": "Orchard Fields", "players": 2, "half": 160.0, "sym": 2, "biome": "green", "seed": 74, "about": "Open farmland and small villages. Tanks have room here.",
		"starts": [v(-110, 104)], "dumps": [v(-138, 72), v(-76, 134), v(-110, 26), v(-10, 118)], "towns": [{"p": v(-86, -36), "n": 7}, {"p": v(-28, 40), "n": 7}, {"p": v(-118, -120), "n": 5}], "ponds": [{"p": v(-40, -84), "r": 11.0}],
		"roads": [[v(-110, 104), v(-70, 66), v(-28, 40), v(0, 0)], [v(-70, 66), v(-86, -36), v(-118, -120)], [v(-86, -36), v(-40, -50), v(28, -40)]], "fields": [v(-60, 6), v(-124, -10), v(-66, 98), v(-12, -40), v(-70, -70), v(20, 100)], "trees": 260},
	"twins": {"name": "Twin Lakes", "players": 2, "half": 170.0, "sym": 2, "biome": "green", "seed": 85, "about": "Two lakes and a land bridge between them.",
		"starts": [v(-124, 0)], "dumps": [v(-146, 38), v(-146, -36), v(-88, 92), v(-88, -92)], "ponds": [{"p": v(8, 70), "r": 38.0}], "towns": [{"p": v(-64, 30), "n": 8}, {"p": v(-60, -112), "n": 8}], "mesas": [{"p": v(-104, 128), "r": 14.0, "h": 8.0, "ramps": [-0.8]}],
		"roads": [[v(-124, 0), v(-70, 2), v(0, 0)], [v(-124, 0), v(-92, -60), v(-60, -112), v(0, -136), v(60, -124)]], "fields": [v(-112, 70), v(-30, -128)], "trees": 340, "water_trees": 120},
	"oldtown": {"name": "Old Town", "players": 2, "half": 160.0, "sym": 2, "biome": "desert", "seed": 96, "about": "Street by street. Soldiers in the houses decide this battle.",
		"starts": [v(-114, 108)], "dumps": [v(-140, 76), v(-78, 136), v(-112, 34)], "towns": [{"p": v(0, 0), "n": 30, "city": true, "once": true}, {"p": v(-98, -54), "n": 9}],
		"roads": [[v(-114, 108), v(-70, 60), v(-36, 27), v(0, 0)], [v(-114, 108), v(-104, 20), v(-98, -54), v(-50, -100), v(0, -112)]], "fields": [], "trees": 70},
	"fords": {"name": "Three Fords", "players": 2, "half": 165.0, "sym": 2, "biome": "green", "seed": 107, "about": "A river without a single bridge. Three shallow places are the only way over.",
		"starts": [v(-20, 118)], "dumps": [v(-58, 134), v(20, 134), v(-112, 84), v(98, 78)], "rivers": [{"pts": through([v(-225, 40), v(-150, 6), v(-92, -14), v(-40, 14)]), "w": 9.0}], "fords": [Vector2.ZERO, v(-92, -14), v(92, 14)],
		"towns": [{"p": v(-66, 56), "n": 9}, {"p": v(62, 60), "n": 7}], "mesas": [{"p": v(0, 58), "r": 13.0, "h": 6.0, "ramps": [1.57]}], "roads": [[v(-20, 118), v(-24, 80), v(-22, 40), v(0, 0)], [v(-24, 80), v(-66, 56), v(-88, 20), v(-92, -14)], [v(-20, 118), v(30, 90), v(62, 60), v(84, 40), v(92, 14)]], "fields": [v(-120, 46), v(110, 116)], "trees": 300, "water_trees": 160},
	"heights": {"name": "Red Heights", "players": 2, "half": 165.0, "sym": 2, "biome": "desert", "seed": 118, "about": "High ground everywhere. Guns on top see far, the roads run below.",
		"starts": [v(-118, 74)], "dumps": [v(-142, 40), v(-94, 122), v(-126, -40), v(-30, 128)], "mesas": [{"p": v(-52, 44), "r": 22.0, "h": 9.0, "ramps": [2.6, -0.7]}, {"p": v(-70, -78), "r": 24.0, "h": 11.0, "ramps": [1.7, -0.3]}, {"p": v(24, 100), "r": 16.0, "h": 8.0, "ramps": [-1.7]}],
		"towns": [{"p": v(-12, -34), "n": 7}, {"p": v(-130, -104), "n": 6}], "roads": [[v(-118, 74), v(-98, 10), v(-60, 0), v(0, 0)], [v(-98, 10), v(-114, -50), v(-130, -104)]], "fields": [], "trees": 60},
	# --- three and four ------------------------------------------------------------------------------------
	"triangle": {"name": "Three Kings", "players": 3, "half": 190.0, "sym": 3, "biome": "green", "seed": 129, "about": "Three bases, three villages and one lake. Watch both neighbours.",
		"starts": [v(0, 136)], "dumps": [v(-38, 150), v(38, 150), v(-62, 92), v(58, 84)], "ponds": [{"p": Vector2.ZERO, "r": 24.0, "once": true}], "towns": [{"p": v(74, 44), "n": 10}], "ridges": [{"pts": [v(98, 86), v(116, 72), v(128, 62)], "w": 10.0, "h": 13.0}],
		"roads": [[v(0, 136), v(4, 90), v(38, 62), v(74, 44)], [v(74, 44), v(78, 0), v(70, -44), v(75, -86)]], "fields": [v(-22, 62)], "trees": 420},
	"saltsea": {"name": "Salt Sea", "players": 4, "half": 205.0, "sym": 4, "biome": "desert", "seed": 131, "about": "A deep salt lake fills the middle. Ships rule the centre, tanks the shore.",
		"starts": [v(-150, 146)], "dumps": [v(-178, 112), v(-114, 176), v(-128, 74), v(-60, 118)], "ponds": [{"p": Vector2.ZERO, "r": 54.0, "deep": 4.6, "once": true}], "towns": [{"p": v(0, 116), "n": 11}], "mesas": [{"p": v(-84, 84), "r": 15.0, "h": 8.0, "ramps": [2.36]}],
		"roads": [[v(-150, 146), v(-96, 126), v(0, 116), v(70, 100), v(116, 60), v(116, 0)]], "fields": [v(-30, 160)], "trees": 110, "water_trees": 200},
	"works": {"name": "Factory District", "players": 4, "half": 200.0, "sym": 4, "biome": "green", "seed": 142, "about": "Halls, yards and blocks of flats on every side. Close fighting for four.",
		"starts": [v(-146, 0)], "dumps": [v(-176, 34), v(-176, -34), v(-104, 56), v(-96, -66)], "towns": [{"p": Vector2.ZERO, "n": 24, "city": true, "works": true, "once": true}, {"p": v(-104, 118), "n": 12, "works": true}],
		"roads": [[v(-146, 0), v(-80, 0), v(-38, 0), Vector2.ZERO], [v(-146, 0), v(-134, 60), v(-104, 118), v(-50, 138), v(0, 146)]], "paved": true, "fields": [], "trees": 260},
	"delta": {"name": "River Delta", "players": 4, "half": 205.0, "sym": 4, "biome": "green", "seed": 153, "about": "Two rivers cross in the middle. Four islands of land, four bridges.",
		"starts": [v(-142, 142)], "dumps": [v(-176, 112), v(-110, 174), v(-66, 122), v(-126, 62)], "rivers": [{"pts": cross, "w": 10.0}, {"pts": turned(cross, 4), "w": 10.0}], "bridges": [{"p": v(-120, 20), "yaw": 0.0, "len": 32.0, "along": v(0, 1)}], "fords": [v(-60, -8), v(-8, 60), v(60, 8), v(8, -60)],
		"towns": [{"p": v(-60, 56), "n": 9}, {"p": v(-160, 58), "n": 6}], "roads": [[v(-142, 142), v(-128, 90), v(-120, 40), v(-120, 20), v(-120, -10), v(-90, -60)], [v(-142, 142), v(-96, 96), v(-60, 56)]], "fields": [v(-96, 40)], "trees": 420, "water_trees": 200},
	"border": {"name": "Border Wall", "players": 4, "half": 205.0, "sym": 2, "biome": "desert", "seed": 164, "about": "Two against two across a mountain wall with four gates.",
		"starts": [v(-96, 142), v(92, 146)], "dumps": [v(-134, 128), v(-60, 172), v(128, 118), v(56, 174), v(-150, 60), v(0, 110), v(152, 62)],
		"ridges": [{"pts": [v(-190, 14), v(-164, 6), v(-140, 4)], "w": 12.0, "h": 17.0}, {"pts": [v(-102, 0), v(-76, 8), v(-52, 4)], "w": 12.0, "h": 17.0}], "towns": [{"p": Vector2.ZERO, "n": 12, "once": true}, {"p": v(-78, 66), "n": 9}, {"p": v(90, 58), "n": 8}],
		"roads": [[v(-96, 142), v(-90, 96), v(-78, 66), v(-40, 34), Vector2.ZERO], [v(92, 146), v(94, 100), v(90, 58), v(40, 30), Vector2.ZERO], [v(-78, 66), v(-116, 34), v(-121, 0), v(-116, -36), v(-90, -58)]], "fields": [v(-30, 78)], "trees": 120},
	"silk": {"name": "Caravan Road", "players": 4, "half": 205.0, "sym": 2, "biome": "desert", "seed": 175, "about": "Five towns on one old trade road. Take them and you are rich.",
		"starts": [v(-146, 128), v(120, 142)], "dumps": [v(-176, 94), v(-108, 162), v(152, 108), v(84, 172), v(-60, 110), v(40, 104), v(-168, 20)], "towns": [{"p": Vector2.ZERO, "n": 14, "once": true}, {"p": v(-72, 26), "n": 9}, {"p": v(-146, -16), "n": 9}],
		"mesas": [{"p": v(-20, 144), "r": 17.0, "h": 9.0, "ramps": [-1.2]}, {"p": v(100, 62), "r": 15.0, "h": 8.0, "ramps": [1.2]}], "roads": [[v(-220, -30), v(-146, -16), v(-72, 26), Vector2.ZERO], [v(-146, 128), v(-116, 70), v(-72, 26)], [v(120, 142), v(74, 80), v(30, 40), Vector2.ZERO]], "fields": [v(-40, 62), v(-116, 24)], "trees": 100},
	"pines": {"name": "Pine Hills", "players": 4, "half": 200.0, "sym": 4, "biome": "green", "seed": 186, "about": "Deep forest and low hills. Hide, wait and strike.",
		"starts": [v(-144, 140)], "dumps": [v(-174, 104), v(-108, 172), v(-62, 104), v(-116, 50)], "mesas": [{"p": Vector2.ZERO, "r": 24.0, "h": 8.0, "ramps": [0.0, 1.571, 3.142, 4.712], "once": true}, {"p": v(-78, 62), "r": 15.0, "h": 7.0, "ramps": [2.3]}, {"p": v(-30, 158), "r": 15.0, "h": 8.0, "ramps": [-1.6]}],
		"towns": [{"p": v(0, 96), "n": 8}], "roads": [[v(-144, 140), v(-96, 116), v(-44, 112), v(0, 96), v(40, 68), v(96, 0)]], "fields": [], "trees": 900},
	# --- six and eight ------------------------------------------------------------------------------------
	"sixwinds": {"name": "Six Winds", "players": 6, "half": 245.0, "sym": 6, "biome": "desert", "seed": 197, "about": "Six bases in a circle and one city everybody can see.",
		"starts": [v(0, 192)], "dumps": [v(-38, 208), v(38, 208), v(-44, 146), v(52, 134)], "towns": [{"p": Vector2.ZERO, "n": 22, "city": true, "once": true}, {"p": v(68, 118), "n": 6}], "mesas": [{"p": v(0, 92), "r": 14.0, "h": 8.0, "ramps": [1.57]}],
		"roads": [[v(0, 192), v(24, 140), v(30, 84), v(16, 40), Vector2.ZERO], [v(24, 140), v(68, 118), v(110, 96), v(133, 49)]], "fields": [], "trees": 180},
	"longvalley": {"name": "Long Valley", "players": 6, "half": 250.0, "sym": 2, "biome": "green", "seed": 208, "about": "Three against three along a green valley with a stream.",
		"starts": [v(-180, 170), v(0, 184), v(178, 172)], "dumps": [v(-216, 146), v(-144, 206), v(-40, 206), v(40, 212), v(146, 208), v(214, 146), v(-90, 140), v(90, 140), v(-200, 84), v(196, 86)],
		"rivers": [{"pts": through([v(-312, 20), v(-200, -12), v(-100, 14)]), "w": 10.0}], "bridges": [{"p": v(-190, -10), "yaw": 0.0, "len": 32.0, "along": v(0, 1)}, {"p": v(-86, 14), "yaw": 0.0, "len": 32.0, "along": v(0, 1)}], "fords": [Vector2.ZERO],
		"towns": [{"p": v(-134, 74), "n": 11}, {"p": v(0, 84), "n": 12}, {"p": v(136, 72), "n": 9}], "ridges": [{"pts": [v(-92, 220), v(-90, 192), v(-96, 172)], "w": 10.0, "h": 12.0}, {"pts": [v(92, 222), v(90, 196), v(88, 176)], "w": 10.0, "h": 12.0}],
		"roads": [[v(-180, 170), v(-168, 110), v(-134, 74), v(-60, 78), v(0, 84), v(70, 80), v(136, 72), v(170, 110), v(178, 172)], [v(-134, 74), v(-176, 40), v(-190, -10)], [v(0, 184), v(4, 130), v(0, 84), v(-60, 50), v(-86, 14)]], "paved": true, "fields": [v(-60, 116), v(64, 112), v(-220, 40), v(214, 44)], "trees": 700, "water_trees": 220},
	"metropolis": {"name": "Metropolis", "players": 8, "half": 280.0, "sym": 4, "biome": "green", "seed": 219, "about": "One large city and four suburbs between eight armies.",
		"starts": [v(-226, 96), v(-96, 226)], "dumps": [v(-254, 60), v(-250, 134), v(-134, 250), v(-58, 252), v(-150, 60), v(-60, 150)], "towns": [{"p": Vector2.ZERO, "n": 44, "city": true, "once": true}, {"p": v(-128, 128), "n": 16}, {"p": v(-166, 0), "n": 9}],
		"roads": [[v(-226, 96), v(-174, 110), v(-128, 128), v(-70, 70), Vector2.ZERO], [v(-128, 128), v(-110, 176), v(-96, 226)], [v(-226, 96), v(-190, 40), v(-166, 0), v(-90, 0), Vector2.ZERO], [v(-166, 0), v(-190, -50), v(-226, -96)]], "paved": true, "fields": [v(-210, 170), v(-170, 214)], "trees": 520},
	"steppe": {"name": "Great Steppe", "players": 8, "half": 280.0, "sym": 4, "biome": "desert", "seed": 220, "about": "Wide and open. Long guns, fast wheels and nowhere to hide.",
		"starts": [v(-220, 100), v(-100, 220)], "dumps": [v(-250, 64), v(-244, 140), v(-140, 244), v(-64, 250), v(-150, 40), v(-40, 150), v(-90, 90)], "towns": [{"p": v(-150, 150), "n": 9}, {"p": v(-70, 20), "n": 8}], "mesas": [{"p": Vector2.ZERO, "r": 26.0, "h": 8.0, "ramps": [0.785, 2.356, 3.927, 5.498], "once": true}, {"p": v(-200, 6), "r": 16.0, "h": 8.0, "ramps": [0.0]}],
		"roads": [[v(-220, 100), v(-150, 80), v(-70, 20), v(-60, -30), v(-20, -70)], [v(-220, 100), v(-190, 140), v(-150, 150), v(-130, 190), v(-100, 220)]], "fields": [v(-110, 190)], "trees": 160},
	"crossrivers": {"name": "Crossed Rivers", "players": 8, "half": 280.0, "sym": 4, "biome": "green", "seed": 231, "about": "Two wide rivers cut the land in four. Two allies share each quarter.",
		"starts": [v(-216, 110), v(-110, 216)], "dumps": [v(-248, 76), v(-244, 146), v(-146, 246), v(-74, 250), v(-150, 74), v(-70, 150)], "rivers": [{"pts": big, "w": 17.0, "deep": 4.6}, {"pts": turned(big, 4), "w": 17.0, "deep": 4.6}],
		"bridges": [{"p": v(-170, -16), "yaw": 0.0, "len": 54.0, "along": v(0, 1), "wide": 10.0}, {"p": v(-76, 10), "yaw": 0.0, "len": 54.0, "along": v(0, 1), "wide": 10.0}], "towns": [{"p": v(-84, 84), "n": 14}, {"p": v(-170, 170), "n": 8}],
		"roads": [[v(-216, 110), v(-184, 60), v(-170, 20), v(-170, -16), v(-176, -60), v(-150, -120), v(-110, -216)], [v(-216, 110), v(-150, 108), v(-84, 84), v(-76, 44), v(-76, 10)], [v(-84, 84), v(-108, 150), v(-110, 216)]], "paved": true, "fields": [v(-130, 50), v(-196, 200)], "trees": 720, "water_trees": 160},
	}
