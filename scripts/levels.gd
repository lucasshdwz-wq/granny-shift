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
	var s: float = d.get("grow", 1.25 if d.has("cat") else 1.15)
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
	_house(o, ROOMS.map(func(r): return r.name).find(d.name))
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

## ---------------------------------------------------------------- FLOORS
## Every floor is a row of full-size rooms (main room first, then 3 more), like a real
## house cut open. Room furniture rows: [model, u, v, rot, flags, kind, y]
##   u = metres from the room's left wall (room is RW wide), v = metres from the back wall.
##   K = the key can sit on top of this (tall), U = the key can hide under this (low).
const RW := 10.5
const FLOORS := {
	"The Garden": ["shed", "patio", "veggie", "shed"],
	"The Hallway": ["bathroom", "living", "bedroom", "office"],
	"The Kitchen": ["laundry", "dining", "storage", "bathroom"],
	"The Living Room": ["bathroom", "office", "bedroom", "kitchen"],
	"The Dining Room": ["bathroom", "kitchen", "living", "office"],
	"The Bathroom": ["laundry", "bedroom", "office", "kitchen"],
	"The Laundry Room": ["storage", "bathroom", "kitchen", "living"],
	"Grandpa's Old Study": ["bathroom", "living", "bedroom", "dining"],
	"Granny's Bedroom": ["bathroom", "office", "dining", "living"],
	"The Great Escape": ["shed", "patio", "veggie", "patio"],
}
## wallpaper a, wallpaper b, panel, floor a, floor b
const LOOK := {
	"bedroom": [Color("7a5e8f"), Color("856a9a"), Color("eadfcf"), Color("8a5f3e"), Color("9b6c47")],
	"bathroom": [Color("6f9aa6"), Color("7ba6b1"), Color("f2f2ee"), Color("c9cfd2"), Color("dfe3e4")],
	"kitchen": [Color("9a8f5a"), Color("a69b66"), Color("efe6d0"), Color("b9a684"), Color("c8b693")],
	"living": [Color("8f5a5a"), Color("9a6565"), Color("eadcc6"), Color("7a4c30"), Color("8f5c3a")],
	"dining": [Color("5a7a5e"), Color("65856a"), Color("e8dcc6"), Color("6e4a30"), Color("825838")],
	"office": [Color("4e5f7d"), Color("596a88"), Color("d9cdb6"), Color("5e4330"), Color("6e4f39")],
	"laundry": [Color("8aa0b0"), Color("95abbb"), Color("eeeeea"), Color("aeb3b5"), Color("bfc4c6")],
	"storage": [Color("7d7060"), Color("887b6a"), Color("cfc4b0"), Color("6f665a"), Color("7d7366")],
	"patio": [Color("3d6a3b"), Color("477644"), Color("a39886"), Color("9a958a"), Color("aaa598")],
	"veggie": [Color("3d6a3b"), Color("477644"), Color("a39886"), Color("5a4630"), Color("67513a")],
	"shed": [Color("3d6a3b"), Color("477644"), Color("a39886"), Color("6d5a44"), Color("7b6650")],
}
const ROOM_NAME := {"living": "LIVING ROOM", "veggie": "VEGGIE PATCH", "dining": "DINING ROOM"}
const ROOMS_T := {
	"bedroom": [["bedDouble", 5.25, 1.2, 0, "lU"], ["cabinetBedDrawerTable", 3.95, 0.3, 0, ""], ["cabinetBedDrawerTable", 6.55, 0.3, 0, ""],
		["lampRoundTable", 3.95, 0.3, 0, "n", "", 0.53], ["lampRoundTable", 6.55, 0.3, 0, "n", "", 0.53], ["rugRectangle", 5.25, 3.4, 0, "n"],
		["bookcaseClosedWide", 1.2, 0.3, 0, "K"], ["bookcaseClosedDoors", 8.9, 0.3, 0, "K"], ["cabinetBed", 9.9, 0.3, 0, ""], ["radio", 9.9, 0.3, 0, "n", "", 0.47],
		["lampRoundFloor", 2.4, 0.3, 0, "d", "lamp"], ["lampRoundFloor", 7.9, 0.3, 0, "d", "lamp"],
		["loungeChair", 1.0, 2.6, 90, "d", "armchair"], ["pillowBlue", 9.3, 2.4, 20, "d", "pillow"], ["pillowBlue", 9.7, 2.8, 70, "d", "pillow"],
		["pillowBlue", 9.2, 3.2, -30, "d", "pillow"], ["@shoes", 3.9, 3.9, 10, "d", "shoes"], ["@shoes", 6.5, 3.9, -15, "d", "shoes"],
		["pottedPlant", 0.5, 4.3, 0, "d", "plant"], ["pottedPlant", 10.0, 4.3, 0, "d", "plant"], ["@yarn", 2.0, 3.5, 0, "d", "yarn"], ["@yarn2", 2.4, 3.8, 0, "d", "yarn"]],
	"bathroom": [["bathtub", 1.4, 0.6, 0, ""], ["showerRound", 9.8, 0.62, 0, "K"], ["toilet", 4.0, 0.5, 0, "d", "toilet"],
		["bathroomSink", 5.4, 0.32, 0, ""], ["bathroomMirror", 5.4, 0.16, 0, "n", "", 1.25], ["bathroomSink", 6.3, 0.32, 0, ""], ["bathroomMirror", 6.3, 0.16, 0, "n", "", 1.25],
		["bathroomCabinetDrawer", 7.8, 0.35, 0, ""], ["trashcan", 4.7, 0.3, 0, "d", "bin"], ["trashcan", 8.6, 0.3, 0, "d", "bin"],
		["rugRound", 5.25, 2.6, 0, "n"], ["coatRackStanding", 2.0, 2.1, 0, "d", "coat"], ["coatRackStanding", 2.9, 2.2, 0, "d", "coat"],
		["washer", 9.8, 2.4, -90, "d", "washer"], ["pottedPlant", 0.5, 2.6, 0, "d", "plant"], ["pottedPlant", 0.5, 4.3, 0, "d", "plant"], ["pottedPlant", 10.0, 4.3, 0, "d", "plant"],
		["pillowBlue", 7.4, 2.9, 0, "d", "pillow"], ["pillowBlue", 7.8, 3.2, 40, "d", "pillow"]],
	"kitchen": [["kitchenFridgeLarge", 0.7, 0.45, 0, "K"], ["kitchenCabinet", 1.7, 0.47, 0, ""], ["kitchenStove", 2.56, 0.47, 0, ""], ["kitchenSink", 3.42, 0.47, 0, ""],
		["kitchenCabinetDrawer", 4.28, 0.47, 0, ""], ["kitchenCabinet", 5.14, 0.47, 0, ""],
		["kitchenCabinetUpper", 1.7, 0.2, 0, "n", "", 1.6], ["hoodModern", 2.56, 0.28, 0, "n", "", 1.5], ["kitchenCabinetUpper", 3.42, 0.2, 0, "n", "", 1.6],
		["kitchenCabinetUpperDouble", 4.28, 0.2, 0, "n", "", 1.6], ["kitchenCabinetUpper", 5.14, 0.2, 0, "n", "", 1.6],
		["kitchenMicrowave", 1.7, 0.4, 0, "n", "", 0.9], ["toaster", 4.28, 0.4, 0, "n", "", 0.9], ["kitchenCoffeeMachine", 5.14, 0.45, 0, "n", "", 0.9],
		["trashcan", 5.95, 0.35, 0, "d", "bin"], ["trashcan", 6.45, 0.35, 0, "d", "bin"],
		["rugRounded", 3.3, 3.2, 0, "n"], ["table", 3.3, 3.2, 0, "lU"],
		["chairCushion", 2.9, 2.55, 0, "d", "chair"], ["chairCushion", 3.7, 2.55, 0, "d", "chair"], ["chairCushion", 2.9, 3.85, 180, "d", "chair"], ["chairCushion", 3.7, 3.85, 180, "d", "chair"],
		["kitchenBar", 7.6, 1.8, 0, ""], ["kitchenBar", 8.46, 1.8, 0, ""], ["stoolBar", 7.6, 2.4, 180, "d", "stool"], ["stoolBar", 8.46, 2.4, 180, "d", "stool"],
		["lampRoundFloor", 10.0, 0.3, 0, "d", "lamp"], ["lampRoundFloor", 7.0, 0.3, 0, "d", "lamp"],
		["cardboardBoxClosed", 9.9, 2.6, 0, "d", "box"], ["cardboardBoxClosed", 9.7, 3.1, 20, "d", "box"],
		["pottedPlant", 0.5, 4.3, 0, "d", "plant"], ["pottedPlant", 10.0, 4.3, 0, "d", "plant"], ["@yarn3", 5.6, 3.8, 0, "d", "yarn"]],
	"living": [["cabinetTelevision", 5.25, 0.3, 0, ""], ["televisionModern", 5.25, 0.25, 0, "n", "", 0.62],
		["speaker", 4.1, 0.25, 0, "d", "speaker"], ["speaker", 6.4, 0.25, 0, "d", "speaker"],
		["rugRectangle", 5.25, 2.6, 0, "n"], ["tableCoffee", 5.25, 2.3, 0, "lU"], ["loungeSofa", 5.25, 3.6, 180, ""],
		["loungeChair", 3.5, 2.3, 90, "d", "armchair"], ["loungeChair", 7.0, 2.3, -90, "d", "armchair"],
		["bookcaseClosedWide", 1.2, 0.3, 0, "K"], ["bookcaseOpen", 9.6, 0.3, 0, "K"], ["bookcaseOpen", 8.75, 0.3, 0, ""],
		["lampSquareFloor", 2.4, 0.3, 0, "d", "lamp"], ["lampSquareFloor", 7.9, 0.3, 0, "d", "lamp"],
		["@yarn", 1.0, 3.6, 0, "d", "yarn"], ["@yarn3", 1.4, 3.9, 0, "d", "yarn"],
		["pillowBlue", 9.2, 3.0, 20, "d", "pillow"], ["pillowBlue", 9.6, 3.4, 70, "d", "pillow"],
		["pottedPlant", 0.5, 4.4, 0, "d", "plant"], ["pottedPlant", 10.0, 4.4, 0, "d", "plant"]],
	"dining": [["rugRectangle", 5.25, 2.6, 0, "n"], ["tableCloth", 5.25, 2.6, 0, "lU"],
		["chairCushion", 4.75, 1.95, 0, "d", "chair"], ["chairCushion", 5.75, 1.95, 0, "d", "chair"], ["chairCushion", 4.75, 3.25, 180, "d", "chair"],
		["chairCushion", 5.75, 3.25, 180, "d", "chair"], ["chairCushion", 4.05, 2.6, 90, "d", "chair"], ["chairCushion", 6.45, 2.6, -90, "d", "chair"],
		["sideTableDrawers", 5.25, 0.25, 0, ""], ["@clock", 4.9, 0.25, 0, "dn", "clock", 0.77], ["lampSquareTable", 5.65, 0.25, 0, "n", "", 0.77],
		["bookcaseClosedDoors", 1.0, 0.3, 0, "K"], ["bookcaseClosedDoors", 1.85, 0.3, 0, ""], ["bookcaseClosedDoors", 9.5, 0.3, 0, "K"], ["bookcaseClosedDoors", 8.65, 0.3, 0, ""],
		["lampRoundFloor", 3.0, 0.3, 0, "d", "lamp"], ["lampRoundFloor", 7.5, 0.3, 0, "d", "lamp"],
		["pottedPlant", 0.5, 4.3, 0, "d", "plant"], ["pottedPlant", 10.0, 4.3, 0, "d", "plant"], ["pottedPlant", 0.5, 2.0, 0, "d", "plant"],
		["@shoes", 8.6, 3.6, 30, "d", "shoes"], ["@shoes", 9.1, 3.9, -10, "d", "shoes"]],
	"office": [["rugSquare", 5.25, 2.4, 0, "n"], ["desk", 5.25, 0.45, 0, "lU"], ["laptop", 5.0, 0.4, 0, "n", "", 0.77], ["lampSquareTable", 5.75, 0.35, 0, "n", "", 0.77],
		["chairDesk", 5.25, 1.3, 180, "d", "chair"], ["bookcaseOpen", 0.3, 1.3, 90, ""], ["bookcaseOpen", 0.3, 2.15, 90, ""],
		["bookcaseClosedWide", 2.5, 0.3, 0, "K"], ["bookcaseClosed", 8.0, 0.3, 0, "K"], ["bookcaseClosed", 8.85, 0.3, 0, ""],
		["lampRoundFloor", 3.6, 0.3, 0, "d", "lamp"], ["lampRoundFloor", 6.8, 0.3, 0, "d", "lamp"],
		["loungeChair", 9.4, 2.6, -90, "d", "armchair"], ["loungeChair", 7.2, 3.4, 200, "d", "armchair"],
		["cardboardBoxClosed", 1.0, 3.6, 0, "d", "box"], ["cardboardBoxClosed", 1.5, 3.8, 15, "d", "box"], ["cardboardBoxOpen", 1.2, 4.25, -10, "d", "box"],
		["@clock", 3.3, 3.0, 0, "d", "clock"], ["pottedPlant", 10.0, 4.3, 0, "d", "plant"], ["pottedPlant", 10.0, 0.4, 0, "d", "plant"]],
	"laundry": [["washer", 0.6, 0.45, 0, "d", "washer"], ["washer", 1.45, 0.45, 0, "d", "washer"], ["dryer", 2.3, 0.45, 0, ""], ["washerDryerStacked", 3.15, 0.45, 0, "K"],
		["table", 7.0, 0.55, 0, "lU"], ["cardboardBoxOpen", 6.7, 0.5, 0, "n", "", 0.66],
		["trashcan", 4.1, 0.35, 0, "d", "bin"], ["trashcan", 4.6, 0.35, 0, "d", "bin"],
		["coatRackStanding", 9.6, 0.5, 0, "d", "coat"], ["coatRackStanding", 9.6, 1.4, 0, "d", "coat"], ["lampSquareFloor", 8.6, 0.3, 0, "d", "lamp"],
		["rugRectangle", 5.0, 3.0, 0, "n"], ["cardboardBoxOpen", 1.0, 2.8, 20, "d", "box"], ["cardboardBoxOpen", 1.5, 3.1, -15, "d", "box"], ["cardboardBoxClosed", 1.1, 3.5, 0, "d", "box"],
		["@shoes", 5.0, 3.0, 0, "d", "shoes"], ["@shoes", 5.6, 3.3, 30, "d", "shoes"], ["pillowBlue", 8.0, 2.6, 0, "d", "pillow"], ["pillowBlue", 8.4, 2.9, 50, "d", "pillow"],
		["pottedPlant", 10.0, 4.3, 0, "d", "plant"]],
	"storage": [["bookcaseOpen", 0.6, 0.3, 0, "K"], ["bookcaseOpen", 1.45, 0.3, 0, ""], ["bookcaseOpenLow", 2.3, 0.3, 0, ""], ["bookcaseClosed", 9.6, 0.3, 0, "K"],
		["cardboardBoxClosed", 4.0, 0.5, 0, "d", "box"], ["cardboardBoxClosed", 4.5, 0.6, 15, "d", "box"], ["cardboardBoxClosed", 4.1, 1.0, -10, "d", "box"],
		["cardboardBoxClosed", 7.0, 2.8, 0, "d", "box"], ["cardboardBoxClosed", 7.5, 2.9, 20, "d", "box"], ["cardboardBoxOpen", 7.2, 3.35, -10, "d", "box"],
		["cardboardBoxClosed", 1.0, 3.5, 0, "d", "box"], ["cardboardBoxClosed", 1.5, 3.6, 10, "d", "box"],
		["table", 4.6, 2.8, 0, "lU"], ["coatRackStanding", 8.6, 0.5, 0, "d", "coat"], ["coatRackStanding", 7.9, 0.5, 0, "d", "coat"],
		["@yarn2", 3.0, 4.0, 0, "d", "yarn"], ["trashcan", 10.0, 2.0, 0, "d", "bin"], ["trashcan", 10.0, 2.5, 0, "d", "bin"], ["lampRoundFloor", 3.2, 0.3, 0, "d", "lamp"],
		["@shoes", 5.8, 4.2, 0, "d", "shoes"]],
	"patio": [["tableRound", 5.25, 2.6, 0, "lU"], ["chair", 4.2, 2.6, 90, "d", "chair"], ["chair", 6.3, 2.6, -90, "d", "chair"],
		["chair", 5.25, 1.55, 0, "d", "chair"], ["chair", 5.25, 3.65, 180, "d", "chair"],
		["lampRoundFloor", 0.5, 0.4, 0, "d", "lamp"], ["lampRoundFloor", 10.0, 0.4, 0, "d", "lamp"], ["lampRoundFloor", 3.0, 0.4, 0, "d", "lamp"],
		["pottedPlant", 1.3, 0.45, 0, "d", "plant"], ["pottedPlant", 2.1, 0.45, 0, "d", "plant"], ["pottedPlant", 8.6, 0.45, 0, "d", "plant"], ["pottedPlant", 9.3, 0.45, 0, "d", "plant"],
		["bench", 6.0, 0.4, 0, ""], ["@gnome", 1.0, 3.8, 0, "d", "gnome"], ["@gnome", 1.5, 4.1, -30, "d", "gnome"],
		["@bush", 9.6, 3.3, 0, "d", "bush"], ["@bush", 9.9, 4.2, 40, "d", "bush"], ["speaker", 7.2, 0.3, 0, "d", "speaker"]],
	"veggie": [["@bush", 1.0, 0.7, 0, "d", "bush"], ["@bush", 1.9, 0.75, 40, "d", "bush"], ["@bush", 2.8, 0.7, 70, "d", "bush"],
		["@bush", 7.6, 0.7, 10, "d", "bush"], ["@bush", 8.5, 0.75, 50, "d", "bush"], ["@bush", 9.4, 0.7, 20, "d", "bush"],
		["@bush", 1.2, 3.0, 0, "d", "bush"], ["@bush", 2.0, 3.3, 60, "d", "bush"],
		["@gnome", 4.5, 1.3, 0, "d", "gnome"], ["@gnome", 6.0, 1.2, 20, "d", "gnome"], ["@gnome", 4.8, 3.9, -20, "d", "gnome"],
		["bench", 5.25, 0.35, 0, ""], ["coatRackStanding", 6.4, 3.4, 0, "d", "coat"],
		["table", 8.2, 3.4, 0, "lU"], ["pottedPlant", 7.9, 3.4, 0, "n", "", 0.66], ["lampRoundFloor", 9.9, 2.1, 0, "d", "lamp"], ["@shoes", 3.5, 3.7, 0, "d", "shoes"]],
	"shed": [["bookcaseOpen", 0.6, 0.3, 0, "K"], ["bookcaseOpen", 1.45, 0.3, 0, ""], ["table", 5.25, 0.5, 0, "lU"],
		["cardboardBoxClosed", 3.2, 0.4, 0, "d", "box"], ["cardboardBoxClosed", 3.6, 0.5, 15, "d", "box"], ["cardboardBoxClosed", 3.3, 0.9, -10, "d", "box"],
		["trashcan", 7.2, 0.35, 0, "d", "bin"], ["trashcan", 7.7, 0.35, 0, "d", "bin"], ["coatRackStanding", 9.6, 0.5, 0, "d", "coat"],
		["lampRoundFloor", 8.6, 0.3, 0, "d", "lamp"], ["@yarn3", 4.0, 3.5, 0, "d", "yarn"], ["@gnome", 8.0, 3.4, 0, "d", "gnome"], ["@gnome", 8.4, 3.8, 30, "d", "gnome"],
		["cardboardBoxClosed", 1.0, 3.4, 0, "d", "box"], ["cardboardBoxOpen", 1.5, 3.6, 20, "d", "box"], ["bench", 5.25, 4.0, 180, ""], ["@shoes", 6.3, 3.0, 0, "d", "shoes"]],
}

## Extra furniture for the front half of each room (v counts back from the open front edge).
const FRONT := {
	"bedroom": [["rugRound", 5.25, -2.3, 0, "n"], ["benchCushion", 5.25, -2.6, 0, ""], ["pottedPlant", 3.0, -2.3, 0, "d", "plant"],
		["sideTable", 7.6, -2.3, 0, ""], ["lampSquareTable", 7.9, -2.3, 0, "n", "", 0.77], ["@yarn3", 7.3, -2.3, 0, "dn", "yarn", 0.77]],
	"bathroom": [["pottedPlant", 3.0, -2.3, 0, "d", "plant"], ["trashcan", 7.2, -2.3, 0, "d", "bin"], ["@shoes", 5.0, -2.2, 20, "d", "shoes"],
		["bathroomCabinetDrawer", 5.9, -2.5, 180, ""]],
	"kitchen": [["cardboardBoxClosed", 6.2, -2.4, 0, "d", "box"], ["cardboardBoxClosed", 6.6, -2.3, 20, "d", "box"], ["pottedPlant", 2.6, -2.3, 0, "d", "plant"],
		["trashcan", 4.4, -2.4, 0, "d", "bin"]],
	"living": [["rugRound", 5.25, -2.4, 0, "n"], ["loungeChair", 3.2, -2.5, 160, "d", "armchair"], ["sideTable", 5.25, -2.4, 0, ""],
		["lampSquareTable", 5.0, -2.4, 0, "n", "", 0.77], ["loungeChair", 7.3, -2.5, 200, "d", "armchair"], ["pottedPlant", 8.6, -2.3, 0, "d", "plant"]],
	"dining": [["benchCushion", 5.25, -2.5, 0, ""], ["pottedPlant", 3.0, -2.3, 0, "d", "plant"], ["pottedPlant", 7.5, -2.3, 0, "d", "plant"],
		["chairCushion", 4.2, -2.4, 30, "d", "chair"]],
	"office": [["rugRound", 5.25, -2.4, 0, "n"], ["tableCoffee", 5.25, -2.4, 0, "l"], ["books", 5.0, -2.4, 10, "n", "", 0.46],
		["chair", 3.8, -2.4, 90, "d", "chair"], ["pottedPlant", 7.6, -2.3, 0, "d", "plant"]],
	"laundry": [["cardboardBoxOpen", 3.0, -2.4, 10, "d", "box"], ["trashcan", 7.0, -2.4, 0, "d", "bin"], ["pottedPlant", 8.0, -2.3, 0, "d", "plant"],
		["benchCushion", 5.25, -2.5, 0, ""]],
	"storage": [["cardboardBoxClosed", 3.0, -2.4, 0, "d", "box"], ["cardboardBoxClosed", 3.5, -2.3, 20, "d", "box"], ["bookcaseOpenLow", 6.2, -2.4, 180, ""],
		["coatRackStanding", 7.6, -2.4, 0, "d", "coat"]],
	"patio": [["pottedPlant", 3.0, -2.3, 0, "d", "plant"], ["pottedPlant", 7.6, -2.3, 0, "d", "plant"], ["benchCushionLow", 5.25, -2.5, 0, ""],
		["@gnome", 6.2, -2.2, 0, "d", "gnome"]],
	"veggie": [["@bush", 3.2, -2.5, 0, "d", "bush"], ["@bush", 4.0, -2.4, 40, "d", "bush"], ["@bush", 7.0, -2.5, 20, "d", "bush"], ["@gnome", 5.5, -2.3, 0, "d", "gnome"]],
	"shed": [["cardboardBoxClosed", 3.0, -2.4, 0, "d", "box"], ["cardboardBoxClosed", 3.4, -2.2, 25, "d", "box"], ["trashcan", 7.2, -2.4, 0, "d", "bin"],
		["@gnome", 5.6, -2.3, 0, "d", "gnome"]],
}

## Every floor is a real house plan: the main room at the back, more rooms beside it and a
## second row of rooms in front, all joined by doorways. Four different plans.
static func _house(o: Dictionary, fi: int) -> void:
	var types: Array = FLOORS.get(o.name, ["living", "bedroom", "bathroom", "office"])
	var D: float = o.size.y; var W0: float = o.size.x
	var DF := 8.6
	var rng := RandomNumberGenerator.new(); rng.seed = hash(o.name) + 7
	var plan := fi % 4
	var cols: Array; var mi: int
	match plan:
		0: cols = [W0, RW]; mi = 0
		1: cols = [RW, W0]; mi = 1
		2: cols = [RW, W0, RW]; mi = 1
		_: cols = [W0, RW, RW]; mi = 0
	var Wt := 0.0
	for c in cols: Wt += c
	var mx := 0.0
	for k in mi: mx += cols[k]
	_shift(o, mx, 0)
	o.window_x = o.get("window_x", -1.0)
	var rooms := []   # [x0, z0, x1, z1, type]
	var ti := 0
	var x := 0.0
	for k in cols.size():
		if k == mi: rooms.append([x, 0.0, x + cols[k], D, "main"])
		else: rooms.append([x, 0.0, x + cols[k], D, types[ti]]); ti += 1
		x += cols[k]
	var fw: Array = [W0, RW] if plan == 0 else [Wt / 2.0, Wt / 2.0]
	x = 0.0
	for w in fw:
		rooms.append([x, D, x + w, D + DF, types[ti % types.size()]]); ti += 1
		x += w
	var Dt := D + DF
	# furnish
	for rm in rooms:
		if rm[4] == "main": continue
		var front: bool = rm[1] > 0.0
		_place(o, ROOMS_T[rm[4]], rm, front, false)
		_place(o, FRONT.get(rm[4], []), rm, front, true)
		o.lights.append([Vector3((rm[0] + rm[2]) / 2.0, 2.3, (rm[1] + rm[3]) / 2.0), Color("ffcf8f"), 1.6, 8.0, false])
	# big rooms get extra furniture sets that belong there
	for rm in rooms:
		if rm[4] == "main": continue
		_fill_rect(o, rm, FILL.get(rm[4], ["pots"]), rng)
	# walls between rooms, each shared stretch gets a doorway where nothing stands
	var walls := []
	var doors := []
	for i in rooms.size():
		for j in range(i + 1, rooms.size()):
			var A: Array = rooms[i]; var B: Array = rooms[j]
			if abs(A[2] - B[0]) < 0.01 or abs(B[2] - A[0]) < 0.01:
				var wx: float = A[2] if abs(A[2] - B[0]) < 0.01 else A[0]
				var z0: float = max(A[1], B[1]); var z1: float = min(A[3], B[3])
				if z1 - z0 > 2.0: doors.append([true, wx, z0, z1, i, j])
			elif abs(A[3] - B[1]) < 0.01 or abs(B[3] - A[1]) < 0.01:
				var wz: float = A[3] if abs(A[3] - B[1]) < 0.01 else A[1]
				var x0: float = max(A[0], B[0]); var x1: float = min(A[2], B[2])
				if x1 - x0 > 2.0: doors.append([false, wz, x0, x1, i, j])
	var cuts := {}    # wall key -> list of door centres
	var door_pts := []
	for dd in doors:
		var vert: bool = dd[0]; var c: float = dd[1]
		var best: float = (dd[2] + dd[3]) / 2.0; var bs := -1e9
		var t: float = dd[2] + 1.2
		while t <= dd[3] - 1.2:
			var p := Vector2(c, t) if vert else Vector2(t, c)
			var m := 3.0
			for r in o.props:
				if String(r[4]).contains("n"): continue
				m = min(m, Vector2(r[1], r[2]).distance_to(p))
			m -= abs(t - (dd[2] + dd[3]) / 2.0) * 0.04
			if m > bs: bs = m; best = t
			t += 0.25
		dd.insert(4, best)
		door_pts.append(Vector3(c, 0, best) if vert else Vector3(best, 0, c))
	# build wall segments: every room edge that is inside the house
	var segs := {}
	for dd in doors:
		var key := ("v%.2f" if dd[0] else "h%.2f") % dd[1]
		if not segs.has(key): segs[key] = [dd[0], dd[1], [], []]
		segs[key][2].append([dd[2], dd[3]])
		segs[key][3].append(dd[4])
	for key in segs:
		var sg: Array = segs[key]
		var spans: Array = sg[2]
		var lo := 1e9; var hi := -1e9
		for sp in spans: lo = min(lo, sp[0]); hi = max(hi, sp[1])
		var holes: Array = sg[3]; holes.sort()
		var cur := lo
		for hcen in holes:
			if hcen - 0.8 - cur > 0.05: walls.append([sg[0], sg[1], cur, hcen - 0.8])
			cur = hcen + 0.8
		if hi - cur > 0.05: walls.append([sg[0], sg[1], cur, hi])
	# one locked door per floor: a shortcut only something small can squeeze under
	var lock_i := -1
	var cand := range(doors.size())
	for k in range(cand.size() - 1, 0, -1):
		var r2 := rng.randi_range(0, k); var tmp = cand[k]; cand[k] = cand[r2]; cand[r2] = tmp
	for di in cand:
		var dd: Array = doors[di]
		if rooms[dd[5]][4] == "main" or rooms[dd[6]][4] == "main": continue
		var seen := {0: true}; var todo := [0]
		while not todo.is_empty():
			var a: int = todo.pop_back()
			for k in doors.size():
				if k == di: continue
				var e: Array = doors[k]
				for pr in [[e[5], e[6]], [e[6], e[5]]]:
					if pr[0] == a and not seen.has(pr[1]): seen[pr[1]] = true; todo.append(pr[1])
		if seen.size() == rooms.size(): lock_i = di; break
	if lock_i >= 0:
		var dd: Array = doors[lock_i]
		o.locked = [dd[0], dd[1], dd[4]]
		var lp: Vector3 = door_pts[lock_i]
		var nrm := Vector3(1, 0, 0) if dd[0] else Vector3(0, 0, 1)
		var along := Vector3(0, 0, 1) if dd[0] else Vector3(1, 0, 0)
		for sgn: float in [-1.0, 1.0]:
			var yp: Vector3 = lp + nrm * 1.3 * sgn + along * 1.1
			o.props.append(["@yarn2", yp.x, yp.z, 0, "d", "yarn"])
		o.coins.append(lp + nrm * 1.1 - along * 0.9)
	# exit on the east wall of the front row
	var ez := D + DF * 0.55
	var keep := []
	for r in o.props:
		var ok := true
		for dp in door_pts:
			var big := false
			for bp in ["bed", "bookcase", "lounge", "table", "kitchen", "desk", "washer", "dryer", "bathtub", "shower", "sofa", "cabinet"]:
				if String(r[0]).begins_with(bp): big = true
			var rad := 2.0 if big else 1.45
			if Vector2(r[1] - dp.x, r[2] - dp.z).length() < rad and not (String(r[4]).contains("n") and r[0].begins_with("rug")): ok = false
		if Vector2(r[1] - Wt, r[2] - ez).length() < 1.7: ok = false
		if ok: keep.append(r)
	o.props = keep
	o.size = Vector2(Wt, Dt)
	o.exit_z = ez
	o.walls = walls
	o.rooms = rooms
	# one coin in every new room, on a free spot
	for rm in rooms:
		if rm[4] == "main": continue
		var bp := Vector3((rm[0] + rm[2]) / 2.0, 0, (rm[1] + rm[3]) / 2.0); var bd := -1.0
		for k in 40:
			var p := Vector3(rng.randf_range(rm[0] + 1.0, rm[2] - 1.0), 0, rng.randf_range(rm[1] + 1.2, rm[3] - 1.0))
			var m := 9.0
			for r in o.props:
				if String(r[4]).contains("n") and r[0].begins_with("rug"): continue
				m = min(m, Vector2(r[1] - p.x, r[2] - p.z).length())
			for dp in door_pts: m = min(m, Vector2(dp.x - p.x, dp.z - p.z).length())
			if m > bd: bd = m; bp = p
		o.coins.append(bp)
	# Granny visits every room through its open doorways
	var pts: Array = o.granny.patrol
	for k in door_pts.size():
		if k != lock_i: pts.append(door_pts[k])
	o.granny.patrol = pts
	# the key
	var need := "tall" if fi % 2 == 0 else "small"
	var host := -1
	var hrm: Array = []
	var order := range(rooms.size())
	order.reverse()
	for pass_ in 2:
		for ri in order:
			if host >= 0: break
			var rm: Array = rooms[ri]
			if rm[4] == "main": continue
			var flag := "K" if need == "tall" else "U"
			var cands := []
			for i in o.props.size():
				var r: Array = o.props[i]
				if r[1] > rm[0] and r[1] < rm[2] and r[2] > rm[1] and r[2] < rm[3] and String(r[4]).contains(flag): cands.append(i)
			if not cands.is_empty():
				host = cands[rng.randi() % cands.size()]
				hrm = rm
				o.key = {"need": need, "room": ROOM_NAME.get(rm[4], String(rm[4]).to_upper())}
		if host < 0: need = "small" if need == "tall" else "tall"
	# make sure the right kind of shape stands near the key
	if host >= 0:
		var hr: Array = o.props[host]
		var want: Array = ["lamp", "coat", "speaker"] if need == "tall" else ["yarn", "shoes", "pillow", "gnome", "clock"]
		var near := false
		for r in o.props:
			if r.size() > 5 and r[5] in want and Vector2(r[1] - hr[1], r[2] - hr[2]).length() < 3.2: near = true
		if true:
			var best := Vector2(hr[1] + 1.6, hr[2] + 1.4); var bd := -1.0
			for k in 24:
				var a := k * TAU / 24.0
				var p := Vector2(hr[1], hr[2]) + Vector2(cos(a), sin(a)) * 1.6
				if p.x < hrm[0] + 0.5 or p.x > hrm[2] - 0.5 or p.y < hrm[1] + 0.5 or p.y > hrm[3] - 0.8: continue
				var m := 9.0
				for r in o.props:
					if r[0].begins_with("rug"): continue
					m = min(m, Vector2(r[1], r[2]).distance_to(p))
				if m > bd: bd = m; best = p
			if need == "tall": o.props.append(["lampRoundFloor", best.x, best.y, 0, "d", "lamp"])
			else: o.props.append(["@yarn", best.x, best.y, 0, "d", "yarn"])
	for i in o.props.size():
		var r: Array = o.props[i]
		if r.size() > 4: r[4] = String(r[4]).replace("K", "").replace("U", "") + ("KEY" if i == host else "")

const FILL := {
	"bedroom": ["reading", "pots", "bedside"], "living": ["lounge", "reading", "plants"], "dining": ["dining", "plants", "reading"],
	"kitchen": ["dining", "bins", "pots"], "bathroom": ["bath", "pots"], "office": ["desk", "reading", "boxes"],
	"laundry": ["laundry", "bins", "boxes"], "storage": ["boxes", "coats", "boxes"], "patio": ["gardenseat", "pots", "bushes"],
	"veggie": ["bushes", "bushes", "gardenseat"], "shed": ["boxes", "bins", "boxes"],
}

static func _fill_rect(o: Dictionary, rm: Array, sets: Array, rng: RandomNumberGenerator) -> void:
	var w: float = rm[2] - rm[0]; var d: float = rm[3] - rm[1]
	var want := int(max(0.0, w * d - 55.0) / 16.0) + 1
	var tries := 0; var si := 0
	while want > 0 and tries < 300:
		tries += 1
		var rows: Array = SETS[sets[si % sets.size()]]
		var R := 0.0
		for r in rows: R = max(R, Vector2(r[1], r[2]).length() + 0.45)
		var c := Vector3(rng.randf_range(rm[0] + R + 1.3, rm[2] - R - 1.3), 0, rng.randf_range(rm[1] + R + 1.0, rm[3] - R - 1.6))
		var ok := true
		for r in o.props:
			if r[0].begins_with("rug"): continue
			if Vector2(r[1] - c.x, r[2] - c.z).length() < R + 0.9: ok = false; break
		if Vector2(o.start.x - c.x, o.start.z - c.z).length() < R + 1.5: ok = false
		if not ok: continue
		var turn: float = [0.0, 90.0, 180.0, 270.0][rng.randi() % 4]
		for r in rows:
			var nr: Array = r.duplicate()
			var off := Vector2(r[1], r[2]).rotated(deg_to_rad(-turn))
			nr[1] = c.x + off.x; nr[2] = c.z + off.y; nr[3] = r[3] + turn
			o.props.append(nr)
		want -= 1; si += 1

## Put a room's furniture into a rectangle. Things that belong together (a table and its
## chairs) move as one group; groups against a wall stay against it; the rest spread out
## to fill bigger rooms. In front-row rooms nothing hangs on the (low) back wall.
static func _place(o: Dictionary, rows: Array, rm: Array, front: bool, from_front: bool) -> void:
	var w: float = rm[2] - rm[0]; var d: float = rm[3] - rm[1]
	var n := rows.size()
	var grp := range(n)
	var find := func(a: int) -> int:
		while grp[a] != a: a = grp[a]
		return a
	for a in n:
		for b in range(a + 1, n):
			if Vector2(rows[a][1] - rows[b][1], rows[a][2] - rows[b][2]).length() <= 1.15:
				grp[find.call(a)] = find.call(b)
	var lo := {}; var hi := {}
	for a in n:
		var g: int = find.call(a)
		var p := Vector2(rows[a][1], rows[a][2])
		if not lo.has(g): lo[g] = p; hi[g] = p
		lo[g] = Vector2(min(lo[g].x, p.x), min(lo[g].y, p.y)); hi[g] = Vector2(max(hi[g].x, p.x), max(hi[g].y, p.y))
	var ku: float = w / RW
	var kv: float = max(1.0, (d - 2.6) / 4.4)
	for a in n:
		var r: Array = rows[a]
		if front and r.size() > 6 and r[6] >= 1.0 and String(r[4]).contains("n"): continue
		var g: int = find.call(a)
		var c: Vector2 = (lo[g] + hi[g]) / 2.0
		var du: float
		if lo[g].x < 1.3: du = 0.0
		elif hi[g].x > RW - 1.3: du = w - RW
		else: du = c.x * ku - c.x
		var dv := 0.0
		if not from_front and lo[g].y > 0.9: dv = c.y * kv - c.y
		var nr: Array = r.duplicate()
		nr[1] = rm[0] + r[1] + du
		nr[2] = (rm[3] + r[2]) if from_front else (rm[1] + r[2] + dv)
		o.props.append(nr)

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
