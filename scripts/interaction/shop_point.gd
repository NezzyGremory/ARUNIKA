extends Interactable
## A seller with one thing on offer. The first line is the offer, the second hands the
## goods over; the player's bag (inventory_ui.gd) does the paying.

## File name in resources/items/, without .tres.
@export var item: String = ""
@export var price: int = 0
## Said in place of the sale when the player cannot pay.
@export var refusal: String = "Wah, duite kurang, Mas."
