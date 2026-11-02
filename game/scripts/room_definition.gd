class_name HouseRoom
extends Resource
## Coordinates are metres: Y is height, X/Z describe the floor plan.
@export var title: String = "The living room"
@export var size: Vector2 = Vector2(10, 9)
@export var cat_starts: PackedVector3Array = PackedVector3Array([Vector3(-0.57,0.05,1.8),Vector3(0.57,0.05,1.8)])
@export var switches: PackedVector3Array = PackedVector3Array([Vector3(-2,0.03,0.8),Vector3(2,0.03,0.8)])
@export var key_position: Vector3 = Vector3(0,0.22,-3)
@export var door_position: Vector3 = Vector3(3.4,0,-3.65)
@export var furniture: Array[AABB] = [AABB(Vector3(-4.5,0,-2.8),Vector3(2.5,1,1.4)),AABB(Vector3(-0.85,0,-1.1),Vector3(1.7,0.6,1.1)),AABB(Vector3(-1.1,0,-4.3),Vector3(2.2,1,0.7)),AABB(Vector3(-4.25,0,2.6),Vector3(1.3,0.28,0.95)),AABB(Vector3(2.7,0,2.8),Vector3(1.6,0.6,0.6)),AABB(Vector3(4.35,0,-2.9),Vector3(0.55,2,1.6))]
