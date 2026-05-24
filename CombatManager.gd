extends Node

# =============================================================================
# БОЕВАЯ СИСТЕМА (ПОШАГОВАЯ, ГЕКСАГОНАЛЬНАЯ)
# =============================================================================

const BODY_PART_TORSO: String = "torso"
const BODY_PART_HEAD: String = "head"
const BODY_PART_EYES: String = "eyes"
const BODY_PART_GROIN: String = "groin"
const BODY_PART_SHOULDERS: String = "shoulders"
const BODY_PART_FOREARMS: String = "forearms"
const BODY_PART_HANDS: String = "hands"
const BODY_PART_THIGHS: String = "thighs"
const BODY_PART_SHINS: String = "shins"
const BODY_PART_FEET: String = "feet"
const BODY_PART_TAIL: String = "tail"

const HIP_PENALTY: Dictionary = {
	"torso": 0, "head": -50, "eyes": -95, "groin": -40, "shoulders": -30,
	"forearms": -40, "hands": -70, "thighs": -25, "shins": -35, "feet": -70, "tail": -80
}

const AIMED_PENALTY: Dictionary = {
	"torso": 0, "head": -40, "eyes": -60, "groin": -30, "shoulders": -20,
	"forearms": -30, "hands": -40, "thighs": -15, "shins": -25, "feet": -40, "tail": -25
}

const SOKOL_PENALTY: Dictionary = {
	"torso": 0, "head": -10, "eyes": -20, "groin": -5, "shoulders": -5,
	"forearms": -10, "hands": -15, "thighs": -5, "shins": -10, "feet": -15, "tail": -5
}

const AIM_TO_EQUIP_ZONE: Dictionary = {
	"torso": "torso", "head": "head", "eyes": "head", "groin": "torso",
	"shoulders": "shoulders", "forearms": "forearms", "hands": "hands",
	"thighs": "thighs", "shins": "shins", "feet": "feet", "tail": "tail"
}

static func _get_orientation_penalty(target_facing: int, attacker_facing: int, body_part: String) -> int:
	var diff: int = abs(target_facing - attacker_facing)
	if diff > 4:
		diff = 8 - diff
	match body_part:
		"head": return 0
		"eyes": return -100 if diff >= 2 else 0
		"groin": return -100 if diff >= 2 else 0
		"shoulders": return -100 if diff == 4 else (-30 if diff >= 2 else 0)
		"forearms": return -100 if diff == 4 else (-30 if diff >= 2 else 0)
		"hands": return -100 if diff == 4 else (-40 if diff >= 2 else 0)
		"thighs": return -100 if diff == 4 else (-20 if diff >= 2 else 0)
		"shins": return -100 if diff == 4 else (-20 if diff >= 2 else 0)
		"feet": return -100 if diff == 4 else (-50 if diff >= 2 else 0)
		"tail": return -40 if diff <= 1 else (0 if diff == 4 else -10)
	return 0
	
func calculate_hit_chance(attacker: PlayerState, weapon: WeaponData, ammo: AmmoData, target: Node, body_part: String, distance_hexes: int, extra_accuracy: int = 0, fire_method: int = 0) -> float:
	var skill_id: String = weapon.required_skill_id
	var skill_value: int = attacker.get_skill_value(skill_id)
	var base_chance: float = skill_value - 30.0
	var perception_bonus: float = Formulas.perception_accuracy_bonus(attacker.get_perception())
	base_chance += perception_bonus
	base_chance += extra_accuracy

	var penalty_table: Dictionary = AIMED_PENALTY
	if fire_method == 0:   # HIP
		penalty_table = HIP_PENALTY
	elif fire_method == 2: # SOKOL
		penalty_table = SOKOL_PENALTY

	var effective_range: int = Formulas.get_effective_range(weapon)
	if distance_hexes > effective_range:
		var extra_hexes: int = distance_hexes - effective_range
		base_chance -= extra_hexes * 4.0
	base_chance += penalty_table.get(body_part, 0)

	var orientation_penalty: int = 0
	if target.has_method("get_facing"):
		orientation_penalty = _get_orientation_penalty(target.get_facing(), attacker.get_facing(), body_part)
	base_chance += orientation_penalty
	base_chance += attacker.get_environment_accuracy_penalty()
	var mod_bonus: int = 0
	base_chance += mod_bonus
	if ammo.is_tracer:
		base_chance += ammo.accuracy_bonus
	var final_chance: float = base_chance
	final_chance = min(final_chance, Formulas.ABSOLUTE_MAX_HIT_CHANCE)
	final_chance = max(final_chance, 5.0)
	return final_chance

func calculate_damage(weapon: WeaponData, ammo: AmmoData, target: Node, body_part: String, is_crit: bool, crit_level: int) -> int:
	print("=== DEBUG calculate_damage ENTRY ===")
	print("Weapon: ", weapon.display_name, " Ammo: ", ammo.display_name, " Body: ", body_part)
	var base_damage: int = int(randf_range(weapon.damage_min, weapon.damage_max))
	print("Rolled base damage: ", base_damage)
	
	var rank_mult: float = 1.0
	base_damage = int(base_damage * rank_mult)
	if ammo:
		print("Ammo DMG mult: ", ammo.damage_multiplier)
		base_damage = int(base_damage * ammo.damage_multiplier)
	else:
		print("AMMO IS NULL!")
	print("Damage after ammo mult: ", base_damage)
	
	var elemental_damage: int = ammo.elemental_damage_value if ammo else 0
	var armor_pen: int = weapon.armor_penetration + (ammo.armor_penetration_bonus if ammo else 0)
	print("Armor pen: ", armor_pen, "%")
	
	var equip_zone: String = AIM_TO_EQUIP_ZONE.get(body_part, "torso")
	print("Equip zone: ", equip_zone)
	
	var zone_dt: int = 0
	var zone_dr: float = 0.0
	if target.has_method("get_zone_dt"):
		zone_dt = target.get_zone_dt(equip_zone)
	if target.has_method("get_zone_resist"):
		zone_dr = target.get_zone_resist(equip_zone, weapon.damage_type)
	print("Zone DT: ", zone_dt, " Zone DR: ", zone_dr)
	
	var dt_ignore: float = 0.0
	var dr_ignore: float = 0.0
	if is_crit:
		dt_ignore = Formulas.get_crit_armor_ignore(crit_level)
		dr_ignore = Formulas.get_crit_armor_ignore(crit_level)
		print("Crit! Level: ", crit_level, " DT ignore: ", dt_ignore, " DR ignore: ", dr_ignore)
	
	var effective_dt: float = zone_dt * (1.0 - armor_pen / 100.0) * (1.0 - dt_ignore)
	var effective_dr: float = zone_dr * (1.0 - armor_pen / 100.0) * (1.0 - dr_ignore)
	print("Effective DT: ", effective_dt, " Effective DR: ", effective_dr)
	
	var physical_damage: int = max(1, base_damage - int(effective_dt))
	physical_damage = max(1, int(physical_damage * (1.0 - effective_dr)))
	print("Physical damage after DT/DR: ", physical_damage)
	
	var total_damage: int = physical_damage + elemental_damage
	print("Elemental: ", elemental_damage, " Total: ", total_damage)
	print("=== END DEBUG ===\n")
	return total_damage

func perform_ranged_attack(attacker: PlayerState, weapon: WeaponData, ammo: AmmoData, target: Node, body_part: String, distance_hexes: int, extra_accuracy: int = 0, fire_method: int = 0) -> Dictionary:
	print(">>> perform_ranged_attack: начало. attacker=", attacker, " weapon=", weapon.display_name, " ammo=", ammo.display_name if ammo else "null", " target=", target)
	var result: Dictionary = {
		"hit": false, "damage": 0, "crit": false, "crit_level": 0, "body_part": body_part
	}
	
	var hit_chance: float = calculate_hit_chance(attacker, weapon, ammo, target, body_part, distance_hexes, extra_accuracy, fire_method)
	print("Hit chance: ", hit_chance)
	var roll: float = randf() * 100.0
	print("Roll: ", roll)
	if roll > hit_chance:
		print("MISS!")
		return result

	print("HIT!")
	result.hit = true
	var magazine: MagazineData = weapon.current_magazine
	var inventory: Array = attacker.backpack

	print("Energy per shot: ", weapon.energy_per_shot)
	if weapon.energy_per_shot > 0:
		print("Checking railgun resources...")
		if not _check_railgun_resources(weapon, magazine, inventory):
			print("Not enough railgun resources, aborting.")
			result.hit = false
			result.damage = 0
			return result
		else:
			_consume_railgun_resources(weapon, magazine, inventory)
			print("Railgun resources consumed.")

	print("Force duplex: ", weapon.force_duplex)
	var duplex_multiplier: float = 1.0
	if weapon.force_duplex:
		print("Processing duplex shot...")
		duplex_multiplier = _process_duplex_shot(magazine)
		print("Duplex multiplier: ", duplex_multiplier)
		if duplex_multiplier == 0.0:
			print("Duplex failed, aborting.")
			result.hit = false
			result.damage = 0
			return result

	var crit_chance: float = attacker.crit_chance + weapon.base_crit_chance
	if ammo.is_tracer:
		crit_chance += 2.0
	print("Crit chance: ", crit_chance)
	var crit_roll: float = randf() * 100.0
	var is_crit: bool = crit_roll <= crit_chance
	var crit_level: int = 0
	if is_crit:
		crit_level = Formulas.get_crit_level(crit_chance)
		result.crit = true
		result.crit_level = crit_level
		print("CRIT! Level: ", crit_level)

	print("Calling calculate_damage...")
	var damage: int = calculate_damage(weapon, ammo, target, body_part, is_crit, crit_level)
	print("Damage before duplex: ", damage)
	damage = int(damage * duplex_multiplier)
	print("Damage after duplex: ", damage)
	result.damage = damage
	print("=== perform_ranged_attack END ===\n")
	return result

func _check_railgun_resources(weapon: WeaponData, magazine: MagazineData, inventory: Array) -> bool:
	if not magazine or magazine.current_energy < weapon.energy_per_shot:
		return false
	for ammo_id in weapon.compatible_ammo_types:
		for item in inventory:
			if item is AmmoData and item.item_id == ammo_id:
				return true
	return false

func _consume_railgun_resources(weapon: WeaponData, magazine: MagazineData, inventory: Array) -> void:
	magazine.current_energy -= weapon.energy_per_shot
	for ammo_id in weapon.compatible_ammo_types:
		for i in range(inventory.size()):
			var item = inventory[i]
			if item is AmmoData and item.item_id == ammo_id:
				inventory.remove_at(i)
				return

func _process_duplex_shot(magazine: MagazineData) -> float:
	if magazine == null:
		return 1.0
	# Безопасно смотрим реальное число патронов
	var ammo_count: int = magazine.ammo_stack.size()
	if ammo_count >= 2:
		return 2.0
	elif ammo_count == 1:
		return 1.0
	return 0.0

func player_attack_enemy(weapon: WeaponData, ammo: AmmoData, enemy_node: Node, body_part: String) -> Dictionary:
	var attacker = PlayerManager.get_my_state()
	if not attacker:
		return {"hit": false}
	var result = perform_ranged_attack(attacker, weapon, ammo, enemy_node, body_part, 1)
	if result.hit:
		if enemy_node.has_method("take_damage"):
			enemy_node.take_damage(result.damage)
		if enemy_node.has_method("is_dead") and enemy_node.is_dead():
			enemy_node.queue_free()
	return result
