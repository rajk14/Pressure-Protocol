extends Node
# res://autoloads/SuspectGenerator.gd
# Generates randomized suspects with clues for imposter detection.

var first_names = [
	"Xerxes", "Bob", "Alice", "Unit-7", "Zoltan", "Kael", "Nyx",
	"Garrus", "Tali", "Wrex", "Saren", "Liara", "Mordin", "Thane",
	"Rex", "Nova", "Cipher", "Flux", "Vega", "Orion", "Echo"
]

var last_names = [
	"Smith", "Blorp", "Jones", "Alpha", "Prime", "Vane", "Vakarian",
	"Zorah", "Urdnot", "Kryos", "Nexus", "Omega", "Solus", "Vex"
]

var origins = [
	"Mars Colony", "Earth", "Station Alpha", "Titan Outpost",
	"Deep Belt", "Omega Nebula", "Citadel", "Proxima B",
	"Kepler-442b", "Lunar Base", "Ganymede Hub"
]

var type_names = ["CREW", "CIVILIAN", "ALIEN", "ANDROID"]

var valid_clues = [
	"All documents verified and valid.",
	"Biometric scan matches records.",
	"Cargo manifest checks out.",
	"Clearance level confirmed.",
	"Identity cross-referenced. No anomalies.",
	"Behavioral analysis: NORMAL.",
]

var imposter_clues = [
	"ID expiration date is in the past.",
	"Heart rate abnormally high (180 BPM).",
	"Listed origin does not exist in records.",
	"Facial scan mismatch: 34% deviation.",
	"Void radiation traces on cargo.",
	"Behavioral analysis: EXTREME STRESS.",
	"Vocal pattern mismatch with species.",
	"Cargo weight exceeds manifest by 40kg.",
	"Security clearance code is REVOKED.",
	"Body temperature inconsistent with species.",
	"Travel log has impossible timestamps.",
	"Name not found in any station registry.",
]

func generate_suspect(current_round: int) -> Dictionary:
	var suspect = {}
	suspect["first_name"] = first_names.pick_random()
	suspect["last_name"] = last_names.pick_random()
	suspect["origin"] = origins.pick_random()
	suspect["type"] = type_names.pick_random()
	suspect["portrait_index"] = randi() % 6

	# Higher rounds = higher imposter chance
	var imposter_chance = 0.35 + (current_round * 0.04)
	imposter_chance = clamp(imposter_chance, 0.35, 0.7)
	suspect["is_imposter"] = randf() < imposter_chance

	if suspect["is_imposter"]:
		suspect["clue"] = imposter_clues.pick_random()
	else:
		suspect["clue"] = valid_clues.pick_random()

	return suspect
