extends CanvasLayer


func _on_health_updated(health):
	$Health.text = str(health) + "%"


func _on_weapon_slot_changed(slot: int, grenade_count: int):
	var slot1 = $WeaponSelector/Slot1
	var slot2 = $WeaponSelector/Slot2

	if slot == 1:
		slot1.modulate = Color(1, 1, 1, 1)
		slot2.modulate = Color(0.6, 0.6, 0.6, 1)
	else:
		slot1.modulate = Color(0.6, 0.6, 0.6, 1)
		slot2.modulate = Color(1, 1, 1, 1)

	$WeaponSelector/Slot2/GrenadeCount.text = "x" + str(grenade_count)
