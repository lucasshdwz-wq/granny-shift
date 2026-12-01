## The ten rooms. Coordinates in metres: x = left→right, z = back wall (0) → front (depth).
## Prop row: [model, x, z, rot_deg, flags, kind, y]
##   flags: d = you can become it, l = low (ball rolls under), n = not solid, g = glasses on top (with l)
## bot_under: [coin index, approach, out] — how the test robot rolls under a table for that coin.
class_name Levels
extends RefCounted

const ROOMS := [
	# ------------------------------------------------------------------ 1. GARDEN (sneak in)
	{
		"name": "The Garden",
		"sub": "Outside  ·  Room 1 of 10",
		"outdoor": true,
		"size": Vector2(12, 8),
		"paper": [Color("3d6a3b"), Color("477644")], "panel": Color("a39886"),
		"floor": [Color("6b5238"), Color("7a5e40")],
		"window_x": -1.0,
		"exit_label": "BACK DOOR LIFT",
		"start": Vector3(1.0, 0, 7.0),
		"exit_z": 5.4,
		"coins": [Vector3(3.0, 0, 2.2), Vector3(6.4, 0, 6.6), Vector3(10.2, 0, 1.7)],
		"denture": Vector3(0.55, 0.05, 2.6),
		"granny": {"spawn": Vector3(9.6, 0, 4.2), "speed": 1.2, "range": 6.2, "late": true,
			"late_line": "Who's creeping round my garden?!",
			"patrol": [Vector3(9.4, 0, 3.2), Vector3(5.0, 0, 2.6), Vector3(2.4, 0, 4.4), Vector3(5.6, 0, 6.6), Vector3(9.8, 0, 6.6)]},
		"lights": [[Vector3(11.2, 2.4, 5.4), Color("ffd9a0"), 1.6, 6.0, true], [Vector3(6.0, 1.6, 0.6), Color("ffbf73"), 0.8, 4.0, false]],
		"props": [
			["@bush", 0.7, 0.8, 0, "d", "bush"], ["@bush", 1.6, 0.8, 30, "d", "bush"], ["@bush", 2.5, 0.85, 70, "d", "bush"],
			["@bush", 7.3, 0.8, 10, "d", "bush"], ["@bush", 8.2, 0.85, 50, "d", "bush"],
			["@bush", 11.3, 2.6, 0, "d", "bush"], ["@bush", 11.3, 3.5, 40, "d", "bush"],
			["@bush", 4.2, 4.3, 0, "d", "bush"], ["@bush", 4.9, 4.5, 60, "d", "bush"],
			["bench", 5.6, 0.55, 0, ""],
			["@gnome", 3.4, 6.5, 0, "d", "gnome"], ["@gnome", 3.9, 6.9, -30, "d", "gnome"], ["@gnome", 9.2, 1.0, 20, "d", "gnome"],
			["lampRoundFloor", 6.6, 0.45, 0, "d", "lamp"],
			["pottedPlant", 0.6, 4.6, 0, "d", "plant"], ["pottedPlant", 11.4, 7.4, 0, "d", "plant"], ["pottedPlant", 8.0, 7.4, 0, "d", "plant"],
			["cardboardBoxClosed", 10.6, 6.9, 0, "d", "box"], ["cardboardBoxClosed", 11.1, 6.6, 15, "d", "box"],
		],
	},
	# ------------------------------------------------------------------ 2. HALLWAY
	{
		"name": "The Hallway",
		"sub": "Ground floor  ·  Room 2 of 10",
		"size": Vector2(13, 6.5),
		"paper": [Color("6b5a8a"), Color("766596")], "panel": Color("e6dcc8"),
		"floor": [Color("6e4a30"), Color("825838")],
		"window_x": 6.5,
		"start": Vector3(0.9, 0, 5.6),
		"exit_z": 4.7,
		"coins": [Vector3(4.6, 0, 1.3), Vector3(8.8, 0, 5.7), Vector3(12.1, 0, 1.2)],
		"denture": Vector3(0.45, 0.05, 2.0),
		"granny": {"spawn": Vector3(11.0, 0, 3.2), "speed": 1.35, "range": 6.8, "late": false,
			"patrol": [Vector3(11.0, 0, 2.6), Vector3(2.6, 0, 2.6), Vector3(2.6, 0, 5.2), Vector3(10.8, 0, 5.4)]},
		"lights": [[Vector3(3.9, 1.7, 0.4), Color("ffbf73"), 1.4, 5.0, true], [Vector3(9.4, 1.7, 0.4), Color("ffbf73"), 1.2, 5.0, false], [Vector3(6.5, 2.4, 3.2), Color("ffd9a0"), 1.2, 6.5, false]],
		"props": [
			["rugDoormat", 1.3, 5.7, 0, "n"],
			["@shoes", 1.6, 4.7, 10, "d", "shoes"], ["@shoes", 2.15, 4.85, -20, "d", "shoes"], ["@shoes", 7.4, 0.5, 0, "d", "shoes"],
			["coatRackStanding", 0.5, 0.5, 0, "d", "coat"], ["coatRackStanding", 5.6, 0.45, 0, "d", "coat"], ["coatRackStanding", 10.6, 0.45, 0, "d", "coat"],
			["benchCushion", 2.6, 0.35, 0, ""],
			["sideTable", 8.4, 0.3, 0, ""], ["@clock", 8.4, 0.3, 0, "dn", "clock", 0.76],
			["rugRectangle", 6.5, 3.2, 0, "n"],
			["lampSquareFloor", 3.9, 0.3, 0, "d", "lamp"], ["lampSquareFloor", 9.4, 0.3, 0, "d", "lamp"],
			["pottedPlant", 12.5, 6.0, 0, "d", "plant"], ["pottedPlant", 12.5, 0.5, 0, "d", "plant"], ["pottedPlant", 0.5, 3.4, 0, "d", "plant"],
			["cardboardBoxClosed", 12.4, 2.7, 0, "d", "box"], ["cardboardBoxClosed", 12.45, 3.2, 12, "d", "box"], ["cardboardBoxClosed", 11.95, 2.9, -15, "d", "box"],
		],
	},
	# ------------------------------------------------------------------ 3. KITCHEN
	{
		"name": "The Kitchen",
		"sub": "Ground floor  ·  Room 3 of 10",
		"size": Vector2(11, 8),
		"paper": [Color("5f8f86"), Color("6a9a90")], "panel": Color("e4d6bc"),
		"floor": [Color("8a5a36"), Color("a06d43")],
		"window_x": 7.9,
		"start": Vector3(1.3, 0, 6.4),
		"exit_z": 5.0,
		"coins": [Vector3(3.0, 0, 5.8), Vector3(9.6, 0, 1.7), Vector3(8.6, 0, 6.9)],
		"denture": Vector3(6.5, 0.05, 4.3),
		"granny": {"spawn": Vector3(10.2, 0, 5.0), "speed": 1.4, "range": 6.8, "late": false,
			"patrol": [Vector3(9.0, 0, 3.4), Vector3(4.0, 0, 2.2), Vector3(2.2, 0, 4.6), Vector3(4.6, 0, 6.8), Vector3(9.0, 0, 6.6)]},
		"lights": [[Vector3(6.5, 2.4, 4.3), Color("ffbf73"), 2.6, 7.5, true], [Vector3(9.0, 1.7, 0.6), Color("ffcc88"), 1.1, 4.0, false]],
		"props": [
			["kitchenFridgeLarge", 0.7, 0.5, 0, ""],
			["kitchenCabinet", 1.68, 0.53, 0, ""], ["kitchenStove", 2.54, 0.53, 0, ""], ["kitchenSink", 3.40, 0.53, 0, ""],
			["kitchenCabinetDrawer", 4.26, 0.53, 0, ""], ["kitchenCabinet", 5.12, 0.53, 0, ""],
			["kitchenCabinetUpper", 1.68, 0.22, 0, "n", "", 1.6], ["hoodModern", 2.54, 0.3, 0, "n", "", 1.5],
			["kitchenCabinetUpper", 3.40, 0.22, 0, "n", "", 1.6], ["kitchenCabinetUpperDouble", 4.26, 0.22, 0, "n", "", 1.6],
			["kitchenCabinetUpper", 5.12, 0.22, 0, "n", "", 1.6],
			["kitchenBlender", 1.68, 0.4, 0, "n", "", 0.9], ["toaster", 4.26, 0.4, 0, "n", "", 0.9], ["kitchenCoffeeMachine", 5.12, 0.45, 0, "n", "", 0.9],
			["trashcan", 5.95, 0.4, 0, "d", "bin"], ["trashcan", 0.45, 1.5, 0, "d", "bin"],
			["rugRounded", 6.5, 4.3, 0, "n"],
			["tableCloth", 6.5, 4.3, 0, "lg"],
			["chairCushion", 6.1, 3.55, 0, "d", "chair"], ["chairCushion", 6.9, 3.55, 0, "d", "chair"],
			["chairCushion", 6.1, 5.05, 180, "d", "chair"], ["chairCushion", 6.9, 5.05, 180, "d", "chair"],
			["chairCushion", 0.45, 3.6, 90, "d", "chair"],
			["@yarn", 2.2, 7.1, 0, "d", "yarn"],
			["pottedPlant", 0.55, 7.4, 0, "d", "plant"], ["pottedPlant", 10.5, 0.55, 0, "d", "plant"],
			["lampRoundFloor", 9.0, 0.4, 0, "d", "lamp"],
			["cardboardBoxClosed", 10.55, 2.6, 0, "d", "box"], ["cardboardBoxClosed", 10.55, 3.1, 10, "d", "box"], ["cardboardBoxClosed", 10.05, 2.8, -15, "d", "box"],
		],
	"bot_under": [-1, Vector3(4.9, 0, 4.3), Vector3(8.1, 0, 4.3)],
	},
	# ------------------------------------------------------------------ 4. LIVING ROOM
	{
		"name": "The Living Room",
		"sub": "Ground floor  ·  Room 4 of 10",
		"size": Vector2(12, 8),
		"paper": [Color("8a5a6e"), Color("956578")], "panel": Color("e8dcc6"),
		"floor": [Color("7a4c30"), Color("8f5c3a")],
		"window_x": 9.6,
		"start": Vector3(1.0, 0, 7.0),
		"exit_z": 6.2,
		"coins": [Vector3(6.0, 0, 3.4), Vector3(11.2, 0, 3.0), Vector3(1.5, 0, 2.0)],
		"denture": Vector3(11.4, 0.05, 7.4),
		"granny": {"spawn": Vector3(10.0, 0, 6.8), "speed": 1.5, "range": 7.5, "late": false,
			"patrol": [Vector3(10.4, 0, 2.0), Vector3(1.9, 0, 2.2), Vector3(2.0, 0, 6.6), Vector3(10.0, 0, 6.8)]},
		"lights": [[Vector3(3.3, 1.7, 0.4), Color("ffbf73"), 1.6, 5.5, true], [Vector3(8.7, 1.7, 0.4), Color("ffbf73"), 1.6, 5.5, false], [Vector3(6.0, 1.1, 0.9), Color("7fb2ff"), 0.7, 3.5, false]],
		"props": [
			["cabinetTelevision", 6.0, 0.35, 0, ""], ["televisionModern", 6.0, 0.3, 0, "n", "", 0.62],
			["speakerSmall", 4.8, 0.3, 0, ""], ["speakerSmall", 7.2, 0.3, 0, ""],
			["bookcaseClosedWide", 1.6, 0.35, 0, ""], ["bookcaseOpen", 10.6, 0.35, 0, ""],
			["lampSquareFloor", 3.3, 0.3, 0, "d", "lamp"], ["lampSquareFloor", 8.7, 0.3, 0, "d", "lamp"],
			["rugRounded", 6.0, 3.4, 0, "n"],
			["tableCoffee", 6.0, 3.4, 0, "lg"],
			["loungeSofa", 6.0, 5.0, 180, ""],
			["loungeChair", 3.6, 3.4, 90, "d", "armchair"], ["loungeChair", 8.4, 3.4, -90, "d", "armchair"],
			["@yarn", 2.75, 4.5, 0, "d", "yarn"], ["@yarn2", 3.1, 4.85, 40, "d", "yarn"], ["cardboardBoxOpen", 2.55, 5.05, 20, "", ""],
			["sideTable", 0.25, 5.4, 90, ""], ["@clock", 0.3, 5.4, 90, "dn", "clock", 0.76],
			["televisionVintage", 9.6, 7.5, 180, "d", "tv"], ["televisionVintage", 10.5, 7.5, 180, "d", "tv"],
			["pottedPlant", 0.5, 0.55, 0, "d", "plant"], ["pottedPlant", 11.5, 0.55, 0, "d", "plant"],
		],
		"bot_under": [0, Vector3(4.7, 0, 3.4), Vector3(6.0, 0, 2.2)],
	},
	# ------------------------------------------------------------------ 5. DINING ROOM
	{
		"name": "The Dining Room",
		"sub": "Ground floor  ·  Room 5 of 10",
		"size": Vector2(14, 9),
		"paper": [Color("7a6a45"), Color("857452")], "panel": Color("e6d8bd"),
		"floor": [Color("7d5233"), Color("92603d")],
		"window_x": 4.0,
		"exit_label": "ELEVATOR  ▲ UP",
		"start": Vector3(1.0, 0, 8.2),
		"exit_z": 7.0,
		"coins": [Vector3(6.05, 0, 4.0), Vector3(12.1, 0, 1.7), Vector3(1.2, 0, 2.0), Vector3(8.6, 0, 8.0)],
		"denture": Vector3(13.5, 0.05, 2.9),
		"granny": {"spawn": Vector3(11.5, 0, 4.6), "speed": 1.6, "range": 7.8, "late": false,
			"patrol": [Vector3(11.3, 0, 1.9), Vector3(3.2, 0, 2.0), Vector3(2.8, 0, 7.2), Vector3(9.0, 0, 7.8), Vector3(12.2, 0, 5.2)]},
		"lights": [[Vector3(6.05, 2.4, 4.0), Color("ffbf73"), 2.6, 7.5, true], [Vector3(12.0, 1.7, 0.9), Color("ffcc88"), 1.1, 4.0, false], [Vector3(1.6, 1.7, 0.7), Color("ffbf73"), 1.0, 4.0, false]],
		"props": [
			["bookcaseClosedWide", 1.6, 0.35, 0, ""],
			["cabinetTelevisionDoors", 7.0, 0.35, 0, ""], ["radio", 7.0, 0.3, 0, "n", "", 0.62],
			["lampSquareFloor", 5.6, 0.3, 0, "d", "lamp"], ["lampSquareFloor", 8.4, 0.3, 0, "d", "lamp"],
			["rugRectangle", 6.05, 4.0, 0, "n"],
			["tableCloth", 5.21, 4.0, 0, "lg"], ["tableCloth", 6.89, 4.0, 0, "lg"],
			["chairCushion", 4.7, 3.25, 0, "d", "chair"], ["chairCushion", 5.6, 3.25, 0, "d", "chair"],
			["chairCushion", 6.5, 3.25, 0, "d", "chair"], ["chairCushion", 7.4, 3.25, 0, "d", "chair"],
			["chairCushion", 4.7, 4.75, 180, "d", "chair"], ["chairCushion", 5.6, 4.75, 180, "d", "chair"],
			["chairCushion", 6.5, 4.75, 180, "d", "chair"], ["chairCushion", 7.4, 4.75, 180, "d", "chair"],
			["chairCushion", 4.0, 4.0, 90, "d", "chair"], ["chairCushion", 8.1, 4.0, -90, "d", "chair"],
			["sideTable", 0.25, 6.0, 90, ""], ["@clock", 0.3, 6.0, 90, "dn", "clock", 0.76],
			["loungeChair", 1.6, 4.0, 90, "d", "armchair"],
			["@yarn", 2.4, 4.9, 0, "d", "yarn"], ["@yarn2", 2.75, 5.25, 40, "d", "yarn"],
			["bookcaseOpen", 10.0, 2.6, 90, ""], ["bookcaseOpen", 10.0, 3.4, 90, ""],
			["cardboardBoxClosed", 12.9, 0.7, 0, "d", "box"], ["cardboardBoxClosed", 13.35, 1.2, 15, "d", "box"], ["cardboardBoxClosed", 12.55, 1.25, -10, "d", "box"],
			["lampRoundFloor", 13.4, 4.0, 0, "d", "lamp"],
			["coatRackStanding", 13.5, 5.7, 0, "d", "coat"],
			["pottedPlant", 0.5, 8.5, 0, "d", "plant"], ["pottedPlant", 13.5, 8.4, 0, "d", "plant"], ["pottedPlant", 3.0, 0.5, 0, "d", "plant"],
		],
		"bot_under": [0, Vector3(6.05, 0, 2.3), Vector3(6.05, 0, 5.8)],
	},
	# ------------------------------------------------------------------ 6. BATHROOM (upstairs, the cat appears)
	{
		"name": "The Bathroom",
		"sub": "Upstairs  ·  Room 6 of 10",
		"size": Vector2(10, 7),
		"paper": [Color("4f8a9a"), Color("5a96a6")], "panel": Color("eef0ea"),
		"floor": [Color("bdb7aa"), Color("ada798")],
		"window_x": 5.6,
		"start": Vector3(0.9, 0, 6.2),
		"exit_z": 5.4,
		"coins": [Vector3(1.4, 0, 2.2), Vector3(9.2, 0, 1.8), Vector3(5.0, 0, 6.4)],
		"denture": Vector3(9.5, 0.05, 6.5),
		"cat": {"spawn": Vector3(6.8, 0, 4.2), "patrol": [Vector3(6.8, 0, 4.2), Vector3(2.6, 0, 3.4), Vector3(4.6, 0, 6.0), Vector3(8.4, 0, 5.8)]},
		"granny": {"spawn": Vector3(8.0, 0, 5.0), "speed": 1.55, "range": 7.2, "late": false,
			"patrol": [Vector3(8.2, 0, 2.4), Vector3(3.0, 0, 2.6), Vector3(3.0, 0, 5.2), Vector3(8.0, 0, 5.6)]},
		"lights": [[Vector3(4.6, 2.4, 3.2), Color("e8f2ff"), 1.8, 7.0, true], [Vector3(7.0, 1.7, 0.4), Color("ffcc88"), 1.0, 4.0, false]],
		"props": [
			["bathtub", 1.4, 0.62, 0, ""],
			["toilet", 3.3, 0.45, 0, "d", "toilet"], ["toilet", 4.0, 0.45, 0, "d", "toilet"],
			["bathroomSink", 5.0, 0.3, 0, ""], ["bathroomMirror", 5.0, 0.08, 0, "n", "", 1.2],
			["bathroomCabinet", 6.0, 0.3, 0, ""],
			["lampRoundFloor", 7.0, 0.35, 0, "d", "lamp"], ["lampRoundFloor", 0.45, 4.4, 0, "d", "lamp"],
			["shower", 9.0, 0.65, 0, ""],
			["rugRound", 4.6, 3.4, 0, "n"],
			["@yarn3", 2.4, 5.2, 0, "d", "yarn"],
			["cardboardBoxOpen", 8.8, 3.2, 0, "d", "box"], ["cardboardBoxOpen", 9.35, 3.6, 20, "d", "box"], ["cardboardBoxOpen", 8.9, 4.0, -10, "d", "box"],
			["pottedPlant", 9.5, 6.4, 0, "d", "plant"], ["pottedPlant", 0.5, 2.6, 0, "d", "plant"],
		],
	},
	# ------------------------------------------------------------------ 7. LAUNDRY
	{
		"name": "The Laundry Room",
		"sub": "Upstairs  ·  Room 7 of 10",
		"size": Vector2(11, 7),
		"paper": [Color("8a7a4a"), Color("958556")], "panel": Color("e8e0cc"),
		"floor": [Color("8e8e8a"), Color("7e7e7a")],
		"window_x": 8.6,
		"start": Vector3(0.9, 0, 6.2),
		"exit_z": 4.2,
		"coins": [Vector3(3.6, 0, 1.7), Vector3(6.0, 0, 3.6), Vector3(9.8, 0, 6.0)],
		"denture": Vector3(10.6, 0.05, 1.9),
		"cat": {"spawn": Vector3(3.0, 0, 3.5), "patrol": [Vector3(2.2, 0, 2.4), Vector3(8.8, 0, 2.2), Vector3(8.8, 0, 5.8), Vector3(2.5, 0, 5.6)]},
		"granny": {"spawn": Vector3(9.0, 0, 3.0), "speed": 1.6, "range": 7.4, "late": false,
			"patrol": [Vector3(9.4, 0, 2.0), Vector3(3.0, 0, 2.0), Vector3(2.4, 0, 5.4), Vector3(8.8, 0, 5.8)]},
		"lights": [[Vector3(6.0, 2.4, 3.6), Color("fff0cc"), 2.0, 7.0, true], [Vector3(8.0, 1.7, 0.4), Color("ffbf73"), 1.0, 4.0, false]],
		"props": [
			["washer", 1.0, 0.45, 0, "d", "washer"], ["washer", 1.85, 0.45, 0, "d", "washer"], ["washer", 2.7, 0.45, 0, "d", "washer"],
			["dryer", 3.6, 0.45, 0, ""], ["washerDryerStacked", 4.5, 0.45, 0, ""],
			["trashcan", 5.5, 0.4, 0, "d", "bin"], ["trashcan", 6.0, 0.4, 0, "d", "bin"],
			["@cat", 7.0, 0.6, 20, "d", "cat"],
			["lampSquareFloor", 8.0, 0.3, 0, "d", "lamp"],
			["rugRectangle", 6.0, 3.6, 0, "n"],
			["tableCloth", 6.0, 3.6, 0, "lg"],
			["chairCushion", 5.6, 2.9, 0, "d", "chair"], ["chairCushion", 6.4, 2.9, 0, "d", "chair"],
			["chairCushion", 5.6, 4.3, 180, "d", "chair"], ["chairCushion", 6.4, 4.3, 180, "d", "chair"],
			["@yarn", 1.6, 4.2, 0, "d", "yarn"],
			["cardboardBoxClosed", 10.3, 0.6, 0, "d", "box"], ["cardboardBoxClosed", 10.6, 1.1, 15, "d", "box"], ["cardboardBoxClosed", 10.1, 1.2, -10, "d", "box"],
			["pottedPlant", 10.5, 6.5, 0, "d", "plant"], ["pottedPlant", 0.5, 2.4, 0, "d", "plant"],
		],
		"bot_under": [1, Vector3(4.4, 0, 3.6), Vector3(7.7, 0, 3.6)],
	},
	# ------------------------------------------------------------------ 8. STUDY
	{
		"name": "Grandpa's Old Study",
		"sub": "Upstairs  ·  Room 8 of 10",
		"size": Vector2(12, 8),
		"paper": [Color("3f5a4a"), Color("4a6655")], "panel": Color("e0d4b8"),
		"floor": [Color("5e3c26"), Color("704830")],
		"window_x": 2.6,
		"start": Vector3(0.9, 0, 7.0),
		"exit_z": 6.0,
		"coins": [Vector3(6.0, 0, 4.0), Vector3(11.3, 0, 1.6), Vector3(8.4, 0, 1.4)],
		"denture": Vector3(0.5, 0.05, 1.6),
		"cat": {"spawn": Vector3(6.0, 0, 6.6), "patrol": [Vector3(5.0, 0, 6.6), Vector3(9.8, 0, 6.8), Vector3(10.4, 0, 2.6), Vector3(4.4, 0, 2.0)]},
		"granny": {"spawn": Vector3(10.0, 0, 6.0), "speed": 1.65, "range": 7.6, "late": false,
			"patrol": [Vector3(10.4, 0, 2.6), Vector3(3.0, 0, 2.2), Vector3(4.2, 0, 5.4), Vector3(9.6, 0, 6.8)]},
		"lights": [[Vector3(6.0, 2.4, 4.0), Color("ffbf73"), 1.8, 7.0, true], [Vector3(10.0, 1.4, 0.6), Color("9fffb0"), 0.9, 3.5, false], [Vector3(1.6, 1.7, 0.5), Color("ffbf73"), 1.0, 4.0, false]],
		"props": [
			["bookcaseOpen", 4.6, 0.35, 0, ""], ["bookcaseClosedWide", 5.9, 0.35, 0, ""], ["bookcaseOpen", 7.2, 0.35, 0, ""],
			["desk", 10.0, 0.5, 0, "l"], ["books", 10.3, 0.45, 10, "n", "", 0.76], ["lampRoundTable", 9.6, 0.4, 0, "n", "", 0.76],
			["chairDesk", 10.0, 1.3, 180, "d", "chair"],
			["speaker", 3.6, 0.3, 0, "d", "speaker"], ["speaker", 8.2, 0.3, 0, "d", "speaker"],
			["televisionVintage", 0.5, 3.4, 90, "d", "tv"], ["televisionVintage", 0.5, 4.3, 90, "d", "tv"],
			["loungeChair", 2.6, 4.0, 90, "d", "armchair"], ["loungeChair", 9.2, 4.4, -90, "d", "armchair"],
			["rugRound", 6.0, 4.0, 0, "n"],
			["tableCoffee", 6.0, 4.0, 0, "lg"],
			["@yarn2", 3.4, 6.6, 0, "d", "yarn"],
			["lampRoundFloor", 1.6, 0.35, 0, "d", "lamp"], ["lampRoundFloor", 11.4, 3.2, 0, "d", "lamp"],
			["cardboardBoxClosed", 11.3, 4.8, 0, "d", "box"], ["cardboardBoxClosed", 11.4, 4.3, 15, "d", "box"],
			["pottedPlant", 11.5, 7.4, 0, "d", "plant"], ["pottedPlant", 6.0, 7.5, 0, "d", "plant"],
		],
		"bot_under": [0, Vector3(6.0, 0, 2.6), Vector3(6.0, 0, 5.4)],
	},
	# ------------------------------------------------------------------ 9. BEDROOM (the ruby)
	{
		"name": "Granny's Bedroom",
		"sub": "Upstairs  ·  Room 9 of 10",
		"size": Vector2(11, 8),
		"paper": [Color("5b6a9a"), Color("6574a6")], "panel": Color("ece2d0"),
		"floor": [Color("6e4630"), Color("84553a")],
		"window_x": 8.2,
		"exit_label": "ELEVATOR  ▼ DOWN",
		"start": Vector3(0.9, 0, 7.2),
		"exit_z": 5.6,
		"coins": [],
		"ruby": Vector3(6.85, 0.52, 0.32),
		"denture": Vector3(5.5, 0.05, 1.3),
		"cat": {"spawn": Vector3(3.0, 0, 6.2), "patrol": [Vector3(2.2, 0, 6.2), Vector3(8.0, 0, 5.2), Vector3(3.0, 0, 3.6)]},
		"granny": {"spawn": Vector3(9.2, 0, 4.6), "speed": 1.7, "range": 8.0, "late": false,
			"patrol": [Vector3(8.8, 0, 3.6), Vector3(7.4, 0, 2.6), Vector3(2.6, 0, 3.3), Vector3(4.4, 0, 6.8), Vector3(8.6, 0, 6.8)]},
		"lights": [[Vector3(4.15, 1.3, 0.35), Color("ffb066"), 1.5, 5.0, true], [Vector3(8.3, 1.7, 0.4), Color("ffbf73"), 1.1, 4.5, false]],
		"props": [
			["bedDouble", 5.5, 1.25, 0, "l"],
			["cabinetBedDrawerTable", 4.15, 0.3, 0, ""], ["cabinetBedDrawerTable", 6.85, 0.3, 0, ""],
			["lampRoundTable", 4.15, 0.3, 0, "n", "", 0.52],
			["bookcaseClosedDoors", 9.3, 0.35, 0, ""], ["bookcaseClosedDoors", 10.15, 0.35, 0, ""],
			["desk", 1.3, 0.45, 0, "l"], ["@clock", 1.0, 0.4, 0, "dn", "clock", 0.76], ["books", 1.7, 0.4, 10, "n", "", 0.76],
			["lampRoundFloor", 2.7, 0.35, 0, "d", "lamp"], ["lampRoundFloor", 8.3, 0.35, 0, "d", "lamp"],
			["rugRectangle", 5.5, 3.6, 0, "n"],
			["loungeChairRelax", 0.75, 4.6, 90, ""],
			["pillowBlue", 0.95, 5.6, 80, "d", "pillow"], ["pillowBlue", 0.7, 6.1, 20, "d", "pillow"],
			["@yarn", 1.8, 5.5, 0, "d", "yarn"], ["@yarn3", 2.1, 5.2, 60, "d", "yarn"],
			["cardboardBoxClosed", 9.9, 6.6, 0, "d", "box"], ["cardboardBoxClosed", 10.4, 6.6, 15, "d", "box"], ["cardboardBoxClosed", 10.15, 6.15, -10, "d", "box"],
			["pottedPlant", 0.5, 0.55, 0, "d", "plant"], ["pottedPlant", 10.5, 3.6, 0, "d", "plant"],
		],
		"bot_under": [-1, Vector3(5.5, 0, 3.2), Vector3(5.5, 0, 3.2)],
	},
	# ------------------------------------------------------------------ 10. GARDEN ESCAPE
	{
		"name": "The Great Escape",
		"sub": "Outside  ·  Room 10 of 10",
		"outdoor": true,
		"size": Vector2(13, 8),
		"paper": [Color("35603a"), Color("3f6c42")], "panel": Color("a39886"),
		"floor": [Color("6b5238"), Color("7a5e40")],
		"window_x": -1.0,
		"exit_label": "GARDEN GATE",
		"start": Vector3(0.9, 0, 6.8),
		"exit_z": 2.0,
		"coins": [Vector3(6.5, 0, 6.8), Vector3(9.6, 0, 4.2)],
		"denture": Vector3(12.5, 0.05, 7.4),
		"cat": {"spawn": Vector3(8.0, 0, 6.0), "patrol": [Vector3(8.0, 0, 6.6), Vector3(5.2, 0, 6.2), Vector3(5.0, 0, 3.0), Vector3(10.6, 0, 6.4)]},
		"granny": {"spawn": Vector3(11.0, 0, 3.0), "speed": 1.8, "range": 8.0, "late": false,
			"patrol": [Vector3(11.0, 0, 3.0), Vector3(4.0, 0, 2.4), Vector3(4.0, 0, 3.8), Vector3(7.0, 0, 5.2), Vector3(11.6, 0, 6.0)]},
		"lights": [[Vector3(12.0, 2.4, 2.0), Color("ffd9a0"), 1.6, 6.0, true], [Vector3(4.0, 1.6, 0.6), Color("ffbf73"), 0.8, 4.0, false]],
		"props": [
			["@bush", 0.7, 0.8, 0, "d", "bush"], ["@bush", 1.6, 0.85, 40, "d", "bush"],
			["@bush", 5.6, 0.8, 0, "d", "bush"], ["@bush", 6.5, 0.85, 50, "d", "bush"], ["@bush", 7.4, 0.8, 20, "d", "bush"],
			["@bush", 3.8, 4.0, 0, "d", "bush"], ["@bush", 4.6, 4.3, 60, "d", "bush"], ["@bush", 8.4, 3.0, 10, "d", "bush"], ["@bush", 8.6, 3.9, 70, "d", "bush"],
			["@gnome", 2.4, 6.6, 0, "d", "gnome"], ["@gnome", 11.0, 7.2, -20, "d", "gnome"], ["@gnome", 11.5, 6.8, 30, "d", "gnome"], ["@gnome", 10.4, 0.9, 0, "d", "gnome"],
			["bench", 3.6, 0.55, 0, ""],
			["lampRoundFloor", 9.4, 0.45, 0, "d", "lamp"],
			["trashcan", 12.5, 4.0, 0, "d", "bin"], ["trashcan", 12.5, 4.6, 0, "d", "bin"],
			["pottedPlant", 0.6, 3.6, 0, "d", "plant"], ["pottedPlant", 5.6, 7.4, 0, "d", "plant"],
			["cardboardBoxClosed", 0.6, 5.2, 0, "d", "box"], ["cardboardBoxClosed", 1.1, 5.4, 15, "d", "box"],
		],
	},
]

## Rooms were too cramped: stretch every room. Furniture moves in whole groups
## (a table keeps its chairs, a clock stays on its side table), groups hugging a wall
## stay hugging it, and the new space gets furniture sets that fit the room.
static func grow(d: Dictionary) -> Dictionary:
	var s: float = d.get("grow", 1.5 if d.has("cat") else 1.3)
	var W: float = d.size.x; var D: float = d.size.y
	var o: Dictionary = d.duplicate(true)
	o.size = Vector2(W * s, D * s)
	o.scale = s
	var fx := func(x: float) -> float:
		if x < 1.0: return x
		if x > W - 1.0: return W * s - (W - x)
		return x * s
	var fz := func(z: float) -> float:
		if z < 1.0: return z
		if z > D - 1.0: return D * s - (D - z)
		return z * s
	var fv := func(v: Vector3) -> Vector3: return Vector3(fx.call(v.x), v.y, fz.call(v.z))
	# --- group the furniture: things closer than ~1 m belong together
	var n: int = d.props.size()
	var grp := range(n)
	var find := func(a: int) -> int:
		while grp[a] != a: a = grp[a]
		return a
	for a in n:
		for b in range(a + 1, n):
			var ra: Array = d.props[a]; var rb: Array = d.props[b]
			if Vector2(ra[1] - rb[1], ra[2] - rb[2]).length() <= 1.0:
				grp[find.call(a)] = find.call(b)
	var lo := {}; var hi := {}
	for a in n:
		var g: int = find.call(a); var r: Array = d.props[a]
		if not lo.has(g): lo[g] = Vector2(r[1], r[2]); hi[g] = Vector2(r[1], r[2])
		lo[g] = Vector2(min(lo[g].x, r[1]), min(lo[g].y, r[2])); hi[g] = Vector2(max(hi[g].x, r[1]), max(hi[g].y, r[2]))
	var delta := {}
	for g in lo:
		var c: Vector2 = (lo[g] + hi[g]) / 2.0
		var dx := c.x * s - c.x; var dz := c.y * s - c.y
		if lo[g].x <= 1.05: dx = 0.0
		elif hi[g].x >= W - 1.05: dx = W * s - W
		if lo[g].y <= 1.05: dz = 0.0
		elif hi[g].y >= D - 1.05: dz = D * s - D
		delta[g] = Vector3(dx, 0, dz)
	# a point next to furniture (a coin under a table) moves with that furniture
	var mp := func(v: Vector3) -> Vector3:
		var best := -1; var bd := 0.9
		for a in n:
			var r: Array = d.props[a]
			var dd := Vector2(r[1] - v.x, r[2] - v.z).length()
			if dd < bd: bd = dd; best = a
		if best >= 0: return v + delta[find.call(best)]
		return fv.call(v)
	o.start = fv.call(d.start)
	o.exit_z = fz.call(d.exit_z)
	if d.get("window_x", -1.0) >= 0.0: o.window_x = fx.call(d.window_x)
	o.coins = d.coins.map(func(c): return mp.call(c))
	if d.has("denture"): o.denture = mp.call(d.denture)
	if d.has("ruby"): o.ruby = mp.call(d.ruby)
	o.granny.spawn = fv.call(d.granny.spawn)
	o.granny.patrol = d.granny.patrol.map(func(p): return fv.call(p))
	if d.has("cat"):
		o.cat.spawn = fv.call(d.cat.spawn)
		o.cat.patrol = d.cat.patrol.map(func(p): return fv.call(p))
		var far := 0
		for k in o.cat.patrol.size():
			if o.cat.patrol[k].distance_to(o.start) > o.cat.patrol[far].distance_to(o.start): far = k
		o.cat.patrol = o.cat.patrol.slice(far) + o.cat.patrol.slice(0, far)
		o.cat.spawn = o.cat.patrol[0]
	if d.has("bot_under"):
		var t: Vector3 = mp.call(d.coins[d.bot_under[0]] if d.bot_under[0] >= 0 else d.denture)
		var tt: Vector3 = d.coins[d.bot_under[0]] if d.bot_under[0] >= 0 else d.denture
		o.bot_under = [d.bot_under[0], d.bot_under[1] + (t - tt), d.bot_under[2] + (t - tt)]
	var ls := []
	for l in d.lights:
		var nl: Array = l.duplicate()
		nl[0] = mp.call(l[0]); nl[3] = l[3] * s
		ls.append(nl)
	o.lights = ls
	var ps := []
	for a in n:
		var nr: Array = d.props[a].duplicate()
		var dl: Vector3 = delta[find.call(a)]
		nr[1] += dl.x; nr[2] += dl.z
		ps.append(nr)
	o.props = ps
	_fill(o, W * D * s * s - W * D)
	_plan(o)
	return o

## Furniture sets that make sense on their own. Row: [model, dx, dz, rot, flags, kind, y]
const SETS := {
	"dining": [["rugRectangle", 0, 0, 0, "n"], ["tableCloth", 0, 0, 0, "l"],
		["chairCushion", -0.4, -0.75, 0, "d", "chair"], ["chairCushion", 0.4, -0.75, 0, "d", "chair"],
		["chairCushion", -0.4, 0.75, 180, "d", "chair"], ["chairCushion", 0.4, 0.75, 180, "d", "chair"]],
	"lounge": [["rugRound", 0, 0, 0, "n"], ["tableCoffee", 0, 0, 0, "l"],
		["loungeChair", -1.15, 0, 90, "d", "armchair"], ["loungeChair", 1.15, 0, -90, "d", "armchair"],
		["pottedPlant", 1.1, -0.9, 0, "d", "plant"]],
	"reading": [["bookcaseOpen", 0, -0.55, 0, ""], ["loungeChair", -0.45, 0.45, 160, "d", "armchair"],
		["lampRoundFloor", 0.6, 0.25, 0, "d", "lamp"], ["pottedPlant", -1.0, -0.5, 0, "d", "plant"]],
	"desk": [["desk", 0, 0, 0, "l"], ["lampRoundTable", -0.3, -0.05, 0, "n", "", 0.76], ["books", 0.3, -0.05, 10, "n", "", 0.76],
		["chairDesk", 0, 0.8, 180, "d", "chair"], ["lampRoundFloor", 1.0, 0.0, 0, "d", "lamp"]],
	"boxes": [["cardboardBoxClosed", 0, 0, 0, "d", "box"], ["cardboardBoxClosed", 0.5, 0.15, 15, "d", "box"],
		["cardboardBoxClosed", 0.2, 0.55, -10, "d", "box"], ["cardboardBoxOpen", -0.45, 0.4, 25, "d", "box"]],
	"plants": [["benchCushion", 0, 0, 0, ""], ["pottedPlant", -0.95, 0, 0, "d", "plant"], ["pottedPlant", 0.95, 0, 0, "d", "plant"]],
	"coats": [["benchCushion", 0, 0, 0, ""], ["coatRackStanding", -0.95, 0, 0, "d", "coat"], ["coatRackStanding", 0.95, 0, 0, "d", "coat"]],
	"bins": [["trashcan", 0, 0, 0, "d", "bin"], ["trashcan", 0.5, 0.1, 0, "d", "bin"], ["cardboardBoxOpen", -0.5, 0.25, 20, "d", "box"]],
	"bath": [["rugRound", 0, 0, 0, "n"], ["bathroomCabinet", 0, -0.45, 0, ""], ["pottedPlant", -0.65, -0.4, 0, "d", "plant"],
		["pottedPlant", 0.65, -0.4, 0, "d", "plant"], ["trashcan", 0.5, 0.45, 0, "d", "bin"]],
	"laundry": [["table", 0, 0, 0, "l"], ["cardboardBoxOpen", -0.2, 0.0, 10, "n", "", 0.76],
		["trashcan", -1.0, 0.1, 0, "d", "bin"], ["trashcan", 1.0, -0.1, 0, "d", "bin"], ["cardboardBoxOpen", 0.3, 0.75, -15, "d", "box"]],
	"bedside": [["bedSingle", 0, 0, 0, "l"], ["cabinetBedDrawerTable", 0.85, -0.75, 0, ""],
		["lampRoundFloor", -0.85, -0.75, 0, "d", "lamp"], ["pottedPlant", 0.85, 0.9, 0, "d", "plant"]],
	"pots": [["pottedPlant", 0, 0, 0, "d", "plant"], ["pottedPlant", 0.6, 0.1, 30, "d", "plant"], ["pottedPlant", 0.25, 0.6, 60, "d", "plant"]],
	"bushes": [["@bush", 0, 0, 0, "d", "bush"], ["@bush", 0.85, 0.1, 40, "d", "bush"], ["@bush", 0.4, 0.75, 70, "d", "bush"],
		["@gnome", -0.7, 0.5, 20, "d", "gnome"]],
	"gardenseat": [["bench", 0, 0, 0, ""], ["@gnome", -1.0, 0.1, 10, "d", "gnome"], ["@gnome", 1.0, 0.1, -20, "d", "gnome"],
		["pottedPlant", 0, 0.8, 0, "d", "plant"]],
}
const ROOM_SETS := {
	"The Garden": ["bushes", "gardenseat", "bushes", "pots"],
	"The Hallway": ["coats", "plants", "coats", "pots"],
	"The Kitchen": ["dining", "bins", "dining", "pots"],
	"The Living Room": ["lounge", "reading", "lounge", "plants"],
	"The Dining Room": ["dining", "lounge", "dining", "reading"],
	"The Bathroom": ["bath", "bins", "bath", "pots"],
	"The Laundry Room": ["laundry", "bins", "laundry", "boxes"],
	"Grandpa's Old Study": ["reading", "desk", "lounge", "reading"],
	"Granny's Bedroom": ["reading", "lounge", "pots", "reading"],
	"The Great Escape": ["bushes", "gardenseat", "bushes", "pots"],
}

## Fill the new space with whole furniture sets (each one is a hiding spot: its
## things come in pairs), kept clear of loot, paths, the start and the exit.
static func _fill(o: Dictionary, extra_area: float) -> void:
	var sets: Array = ROOM_SETS.get(o.name, ["boxes", "plants"])
	var rng := RandomNumberGenerator.new(); rng.seed = hash(o.name)
	var avoid: Array = [o.start, Vector3(o.size.x, 0, o.exit_z)] + o.coins
	if o.has("denture"): avoid.append(o.denture)
	if o.has("ruby"): avoid.append(o.ruby)
	if o.has("bot_under"): avoid += [o.bot_under[1], o.bot_under[2]]
	var paths: Array = o.granny.patrol.duplicate()
	paths.append(o.granny.spawn)
	if o.has("cat"): paths += o.cat.patrol + [o.cat.spawn]
	var want := int(extra_area / 14.0)
	var placed := []
	var tries := 0
	var si := 0
	while want > 0 and tries < 600:
		tries += 1
		var set_name: String = sets[si % sets.size()]
		var rows: Array = SETS[set_name]
		var R := 0.0
		for r in rows: R = max(R, Vector2(r[1], r[2]).length() + 0.45)
		var c := Vector3(rng.randf_range(R + 1.0, o.size.x - R - 1.6), 0, rng.randf_range(R + 1.0, o.size.y - R - 1.0))
		var ok := true
		for a in avoid: if Vector2(a.x - c.x, a.z - c.z).length() < R + 1.3: ok = false
		for a in paths: if Vector2(a.x - c.x, a.z - c.z).length() < R + 0.7: ok = false
		for r in o.props: if Vector2(r[1] - c.x, r[2] - c.z).length() < R + 1.0: ok = false
		for p in placed: if Vector2(p.x - c.x, p.y - c.z).length() < p.z + R + 1.2: ok = false
		if not ok: continue
		var turn: float = [0.0, 90.0, 180.0, 270.0][rng.randi() % 4]
		for r in rows:
			var nr: Array = r.duplicate()
			var off := Vector2(r[1], r[2]).rotated(deg_to_rad(-turn))
			nr[1] = c.x + off.x; nr[2] = c.z + off.y; nr[3] = r[3] + turn
			o.props.append(nr)
		placed.append(Vector3(c.x, c.z, R))
		want -= 1; si += 1

## ---------------------------------------------------------------- FLOOR PLANS
## Every floor is a small home: the main room plus 2-4 side rooms behind low walls
## with doorways. Side room furniture: [model, u, v, rot, flags, kind, y]
##   u = along the side room (>= 0 from its start, < 0 from its end, >= 50 means centre + (u - 100))
##   v = distance from the outer wall. Things stay away from the doorway side.
const PLANS := {
	"The Garden": ["back", ["shed", "veggie", "patio"]],
	"The Hallway": ["left", ["storage", "bathroom"]],
	"The Kitchen": ["back", ["storage", "bathroom", "lounge"]],
	"The Living Room": ["left", ["office", "bathroom"]],
	"The Dining Room": ["back", ["kitchen", "storage", "bathroom", "lounge"]],
	"The Bathroom": ["left", ["bedroom", "laundry"]],
	"The Laundry Room": ["back", ["bathroom", "storage", "bedroom"]],
	"Grandpa's Old Study": ["left", ["bedroom", "bathroom", "storage"]],
	"Granny's Bedroom": ["back", ["bathroom", "office", "lounge"]],
	"The Great Escape": ["left", ["shed", "veggie"]],
}
const ZONE_FLOOR := {
	"bedroom": Color("8a6f9e"), "bathroom": Color("c9d3d6"), "kitchen": Color("d8cdb4"), "office": Color("6b5a44"),
	"storage": Color("7d776c"), "laundry": Color("b9bdb4"), "lounge": Color("9a5a4a"),
	"shed": Color("6d5a44"), "veggie": Color("5a4630"), "patio": Color("a7a296"),
}
const FURNISH := {
	"bedroom": [["bedDouble", 100, 1.25, 0, "l"], ["cabinetBedDrawerTable", 98.6, 0.3, 0, ""], ["cabinetBedDrawerTable", 101.4, 0.3, 0, ""],
		["lampRoundTable", 98.6, 0.3, 0, "n", "", 0.52],
		["lampRoundFloor", 0.45, 1.7, 0, "d", "lamp"], ["lampRoundFloor", -0.45, 1.7, 0, "d", "lamp"], ["rugRectangle", 100, 2.9, 0, "n"],
		["pillowBlue", -0.6, 3.0, 20, "d", "pillow"], ["pillowBlue", -1.0, 3.2, 70, "d", "pillow"]],
	"bathroom": [["bathtub", 1.05, 0.62, 0, ""], ["toilet", 100.6, 0.45, 0, "d", "toilet"],
		["bathroomSink", -0.3, 1.4, -90, ""],
		["rugRound", 100, 2.4, 0, "n"], ["pottedPlant", 0.45, 2.6, 0, "d", "plant"], ["pottedPlant", -0.45, 2.6, 0, "d", "plant"]],
	"kitchen": [["kitchenFridge", 0.5, 0.45, 0, ""], ["kitchenCabinet", 1.35, 0.53, 0, ""], ["kitchenStove", 2.21, 0.53, 0, ""],
		["kitchenSink", 3.07, 0.53, 0, ""], ["kitchenCabinetUpper", 1.35, 0.22, 0, "n", "", 1.6], ["kitchenCabinetUpper", 3.07, 0.22, 0, "n", "", 1.6],
		["table", -1.3, 2.3, 0, "l"], ["chairCushion", -2.05, 2.3, 90, "d", "chair"], ["chairCushion", -0.55, 2.3, -90, "d", "chair"],
		["trashcan", -0.4, 1.3, 0, "d", "bin"], ["trashcan", -0.4, 1.8, 0, "d", "bin"]],
	"office": [["desk", 100, 0.5, 0, "l"], ["books", 100.3, 0.45, 10, "n", "", 0.76], ["laptop", 99.8, 0.45, 0, "n", "", 0.76],
		["chairDesk", 100, 1.3, 180, "d", "chair"], ["bookcaseOpen", 0.4, 1.5, 90, ""], ["bookcaseOpen", 0.4, 2.4, 90, ""],
		["lampRoundFloor", -0.45, 0.4, 0, "d", "lamp"], ["lampRoundFloor", 0.45, 0.4, 0, "d", "lamp"], ["pottedPlant", -0.45, 2.6, 0, "d", "plant"]],
	"storage": [["cardboardBoxClosed", 0.5, 0.5, 0, "d", "box"], ["cardboardBoxClosed", 1.0, 0.6, 15, "d", "box"], ["cardboardBoxClosed", 0.6, 1.05, -10, "d", "box"],
		["bookcaseOpenLow", 100, 0.35, 0, ""], ["cardboardBoxOpen", -0.6, 0.55, 20, "d", "box"], ["cardboardBoxClosed", -0.5, 1.1, 0, "d", "box"],
		["coatRackStanding", -0.45, 2.5, 0, "d", "coat"], ["coatRackStanding", 0.45, 2.5, 0, "d", "coat"]],
	"laundry": [["washer", 0.5, 0.45, 0, "d", "washer"], ["washer", 1.35, 0.45, 0, "d", "washer"], ["dryer", 2.2, 0.45, 0, ""],
		["trashcan", -0.4, 0.4, 0, "d", "bin"], ["trashcan", -0.9, 0.4, 0, "d", "bin"],
		["cardboardBoxOpen", -0.5, 2.2, 20, "d", "box"], ["cardboardBoxOpen", -0.45, 2.75, -15, "d", "box"]],
	"lounge": [["cabinetTelevision", 100, 0.35, 0, ""], ["televisionModern", 100, 0.3, 0, "n", "", 0.62], ["loungeSofa", 100, 2.3, 180, ""],
		["lampSquareFloor", 98.6, 0.3, 0, "d", "lamp"], ["lampSquareFloor", 101.4, 0.3, 0, "d", "lamp"],
		["pottedPlant", 0.45, 2.6, 0, "d", "plant"], ["pottedPlant", -0.45, 2.6, 0, "d", "plant"]],
	"shed": [["cardboardBoxClosed", 0.5, 0.5, 0, "d", "box"], ["cardboardBoxClosed", 1.0, 0.6, 15, "d", "box"], ["cardboardBoxClosed", 0.6, 1.05, -10, "d", "box"],
		["trashcan", -0.4, 0.4, 0, "d", "bin"], ["trashcan", -0.9, 0.4, 0, "d", "bin"], ["bench", 100, 0.5, 0, ""]],
	"veggie": [["@bush", 0.6, 0.7, 0, "d", "bush"], ["@bush", 1.5, 0.75, 40, "d", "bush"], ["@bush", -0.6, 0.7, 20, "d", "bush"], ["@bush", -1.5, 0.75, 60, "d", "bush"],
		["@gnome", 100, 1.6, 0, "d", "gnome"], ["@gnome", 100.6, 2.0, -30, "d", "gnome"]],
	"patio": [["bench", 100, 0.55, 0, ""], ["pottedPlant", 98.8, 0.5, 0, "d", "plant"], ["pottedPlant", 101.2, 0.5, 0, "d", "plant"],
		["lampRoundFloor", 0.45, 0.45, 0, "d", "lamp"], ["lampRoundFloor", -0.45, 0.45, 0, "d", "lamp"], ["rugSquare", 100, 1.9, 0, "n"]],
}

static func _shift(o: Dictionary, dx: float, dz: float) -> void:
	var dv := Vector3(dx, 0, dz)
	o.start += dv; o.exit_z += dz
	if o.get("window_x", -1.0) >= 0.0: o.window_x += dx
	o.coins = o.coins.map(func(c): return c + dv)
	if o.has("denture"): o.denture += dv
	if o.has("ruby"): o.ruby += dv
	o.granny.spawn += dv
	o.granny.patrol = o.granny.patrol.map(func(p): return p + dv)
	if o.has("cat"):
		o.cat.spawn += dv
		o.cat.patrol = o.cat.patrol.map(func(p): return p + dv)
	if o.has("bot_under"): o.bot_under = [o.bot_under[0], o.bot_under[1] + dv, o.bot_under[2] + dv]
	for l in o.lights: l[0] += dv
	for r in o.props: r[1] += dx; r[2] += dz

static func _plan(o: Dictionary) -> void:
	if not PLANS.has(o.name): return
	var side: String = PLANS[o.name][0]
	var kinds: Array = PLANS[o.name][1]
	var band := 5.0
	var back := side == "back"
	if back: _shift(o, 0, band); o.size = Vector2(o.size.x, o.size.y + band)
	else: _shift(o, band, 0); o.size = Vector2(o.size.x + band, o.size.y)
	var Wt: float = o.size.x; var Dt: float = o.size.y
	var length: float = Wt if back else Dt
	var walls := []; var zones := []
	var n: int = kinds.size()
	var cuts := []
	for k in n + 1: cuts.append(length * k / n)
	var toxz := func(u: float, v: float) -> Vector2:   # side-room coords -> world x,z
		return Vector2(u, v) if back else Vector2(v, Dt - u)
	# where is the main room's furniture pressed against the dividing wall?
	var near := []
	for r in o.props:
		var dist: float = (r[2] - band) if back else (r[1] - band)
		if dist < 1.6: near.append(r[1] if back else Dt - r[2])
	var gap := 1.2
	var doors := []
	for k in n:
		var a: float = cuts[k]; var b: float = cuts[k + 1]
		var best := (a + b) / 2.0; var bs := -1.0
		var u := a + 1.0
		while u <= b - 1.0:
			var m := 9.0
			for q in near: m = min(m, abs(q - u))
			m -= abs(u - (a + b) / 2.0) * 0.05
			if m > bs: bs = m; best = u
			u += 0.2
		doors.append(best)
	# the wall between the main room and the side rooms, broken by doorways
	var segs := []
	var cur := 0.0
	for dd in doors:
		segs.append([cur, dd - gap / 2.0]); cur = dd + gap / 2.0
	segs.append([cur, length])
	for sg in segs:
		var ln: float = sg[1] - sg[0]
		if ln < 0.05: continue
		var c: float = (sg[0] + sg[1]) / 2.0
		var cp: Vector2 = toxz.call(c, band)
		walls.append([cp.x, cp.y, ln if back else 0.16, 0.16 if back else ln])
	# walls between side rooms, each with a doorway near the main room
	for k in range(1, n):
		var cu: float = cuts[k]
		var l1 := band - 2.0
		var cp: Vector2 = toxz.call(cu, l1 / 2.0)
		walls.append([cp.x, cp.y, 0.16 if back else l1, l1 if back else 0.16])
		var cp2: Vector2 = toxz.call(cu, band - 0.2 + 0.0)
		walls.append([cp2.x, cp2.y, 0.16 if back else 0.4, 0.4 if back else 0.16])
	# furnish each side room
	for k in n:
		var a: float = cuts[k]; var b: float = cuts[k + 1]; var L := b - a
		var t: String = kinds[k]
		var z0: Vector2 = toxz.call(a, 0); var z1: Vector2 = toxz.call(b, band)
		zones.append([min(z0.x, z1.x), min(z0.y, z1.y), max(z0.x, z1.x), max(z0.y, z1.y), t])
		for r in FURNISH[t]:
			var us: float = r[1]
			var uu: float = (L / 2.0 + us - 100.0) if us >= 50.0 else (us if us >= 0.0 else L + us)
			var w: Vector2 = toxz.call(a + uu, r[2])
			var nr: Array = r.duplicate()
			nr[1] = w.x; nr[2] = w.y; nr[3] = r[3] + (0.0 if back else 90.0)
			o.props.append(nr)
		var lc: Vector2 = toxz.call((a + b) / 2.0, band / 2.0)
		o.lights.append([Vector3(lc.x, 2.2, lc.y), Color("ffcc88"), 0.9, 5.5, false])
	# Granny pops into one side room on her rounds
	var dk: int = hash(o.name) % n
	var inside: Vector2 = toxz.call(doors[dk], band - 1.6)
	var outside: Vector2 = toxz.call(doors[dk], band + 1.2)
	var pts: Array = o.granny.patrol
	var bi := 0
	for k in pts.size():
		if Vector2(pts[k].x, pts[k].z).distance_to(outside) < Vector2(pts[bi].x, pts[bi].z).distance_to(outside): bi = k
	pts.insert(bi + 1, Vector3(outside.x, 0, outside.y))
	pts.insert(bi + 2, Vector3(inside.x, 0, inside.y))
	pts.insert(bi + 3, Vector3(outside.x, 0, outside.y))
	o.granny.patrol = pts
	o.walls = walls
	o.zones = zones
