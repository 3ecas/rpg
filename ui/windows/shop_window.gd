class_name ShopWindow
extends StationWindow
## Buy on the left, sell what is in the bag on the right.

var _buy_list: VBoxContainer
var _sell_list: VBoxContainer


func _build() -> void:
	_buy_list = _add_list("Buy", 360)
	_sell_list = _add_list("Sell", 360)


func _fill() -> void:
	var state := _player.state
	_clear(_buy_list)
	for item in _station.shop.stock:
		_buy_list.add_child(ItemRow.create(item, item.display_name, item.description,
				"Buy %d" % item.price, state.coins >= item.price and state.has_room(item),
				state.buy.bind(item)))

	_clear(_sell_list)
	var listed: Array[ItemData] = []
	for stack in state.bag:
		if stack != null and stack.item not in listed:
			listed.append(stack.item)
			_sell_list.add_child(ItemRow.create(stack.item, "%s  x%d" % [stack.item.display_name,
					state.bag_count(stack.item)], "", "Sell %d" % stack.item.sell_price(), true,
					state.sell.bind(stack.item)))
