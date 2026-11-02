class_name CozyMeshes
extends RefCounted

static var materials: Dictionary = {}

static func material(hex: String, roughness: float = 0.85) -> StandardMaterial3D:
	var key := hex+str(roughness)
	if materials.has(key):
		return materials[key]
	var result := StandardMaterial3D.new()
	result.albedo_color = Color(hex)
	result.roughness = roughness
	materials[key] = result
	return result

static func part(parent: Node3D, mesh: Mesh, at: Vector3, mat: Material, node_name: String = "Part") -> MeshInstance3D:
	var result := MeshInstance3D.new()
	result.name = node_name
	result.mesh = mesh
	result.material_override = mat
	result.position = at
	parent.add_child(result)
	return result

static func box(parent: Node3D, at: Vector3, size: Vector3, mat: Material, node_name: String = "Box") -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return part(parent,mesh,at,mat,node_name)

static func sphere(parent: Node3D, at: Vector3, radii: Vector3, mat: Material, node_name: String = "SoftShape") -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 1
	mesh.height = 2
	mesh.radial_segments = 24
	mesh.rings = 12
	var result := part(parent,mesh,at,mat,node_name)
	result.scale = radii
	return result

static func cylinder(parent: Node3D, at: Vector3, radius: float, height: float, mat: Material, node_name: String = "Cylinder") -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 32
	return part(parent,mesh,at,mat,node_name)

static func rod(parent: Node3D, start: Vector3, end: Vector3, radius: float, mat: Material) -> MeshInstance3D:
	var result := cylinder(parent,(start+end)*0.5,radius,start.distance_to(end),mat)
	result.quaternion = Quaternion(Vector3.UP,(end-start).normalized())
	return result

static func triangle(parent: Node3D, points: PackedVector3Array, mat: Material) -> MeshInstance3D:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for point in points:
		surface.add_vertex(point)
	surface.generate_normals()
	return part(parent,surface.commit(),Vector3.ZERO,mat,"Triangle")
