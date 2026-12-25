extends StaticBody3D

@export var block_color: Color = Color(0.35, 0.3, 0.38)

func _ready() -> void:
    var material := StandardMaterial3D.new()
    material.albedo_color = block_color
    material.roughness = 1.0
    $MeshInstance3D.material_override = material
