class_name RoomDefinition
extends Resource
## World-space room layout. Replace this resource to create a house-photo-based level.
@export var title: String = "The living room"
@export var size: Vector2 = Vector2(700, 600)
@export var cat_starts: PackedVector2Array = PackedVector2Array([Vector2(300, 405), Vector2(370, 425)])
@export var switches: PackedVector2Array = PackedVector2Array([Vector2(165, 350), Vector2(515, 350)])
@export var key_position: Vector2 = Vector2(355, 115)
@export var door_position: Vector2 = Vector2(625, 70)
@export var furniture: Array[Rect2] = [Rect2(60, 70, 165, 120), Rect2(295, 230, 125, 100), Rect2(70, 470, 120, 65), Rect2(480, 470, 140, 65), Rect2(300, 30, 120, 60)]
