extends RefCounted
class_name InventoryState

var items: Array[ItemData] = []

func add_item(item: ItemData) -> void:
	items.append(item)

func remove_item_by_instance_id(instance_id: String) -> ItemData:
	for i in range(items.size()):
		if items[i] is ItemData and items[i].instance_id == instance_id:
			var item = items[i]
			items.remove_at(i)
			return item
	return null

func has_item_with_id(item_id: String) -> bool:
	for item in items:
		if item.item_id == item_id:
			return true
	return false
