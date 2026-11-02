class_name HouseRoom
extends Resource
## Puzzle spots in game units: real house metres × House3D.S. Y is height above the ground floor.
@export var title: String = "Our house"
@export var cat_starts: PackedVector3Array = PackedVector3Array([Vector3(2.6,0.05,5.2),Vector3(3.9,0.05,5.2)])
## One paw switch in the kitchen, one upstairs in the office.
@export var switches: PackedVector3Array = PackedVector3Array([Vector3(2.0,0.03,-7.6),Vector3(-0.4,5.43,-1.2)])
## The treats wait on the bed; breakfast is at the automatic feeder in the living room.
@export var treats_position: Vector3 = Vector3(-1.8,6.5,4.8)
@export var feeder_position: Vector3 = Vector3(-4.4,0,5.9)
