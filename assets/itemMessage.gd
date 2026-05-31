extends Label


func _on_item_data_picked_up(item: ItemData) -> void:
	self.text = item.message
