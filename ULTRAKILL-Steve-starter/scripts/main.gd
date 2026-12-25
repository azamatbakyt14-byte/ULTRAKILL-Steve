extends Node3D

const BLOCK_SCENE := preload("res://scenes/VoxelBlock.tscn")

func _ready() -> void:
    _build_test_arena()

func _build_test_arena() -> void:
    # Small original test arena. This does not copy any ULTRAKILL level assets.
    for x in range(-8, 9):
        for z in range(-8, 9):
            _add_block(Vector3(x, -0.5, z), Color(0.28, 0.25, 0.32))
    for x in range(-5, 6):
        _add_block(Vector3(x, 0.5, -8), Color(0.35, 0.30, 0.38))
        _add_block(Vector3(x, 1.5, -8), Color(0.35, 0.30, 0.38))
    for y in range(0, 3):
        _add_block(Vector3(-5, y + 0.5, -3), Color(0.42, 0.28, 0.22))
        _add_block(Vector3(5, y + 0.5, -3), Color(0.42, 0.28, 0.22))

func _add_block(pos: Vector3, tint: Color) -> void:
    var block := BLOCK_SCENE.instantiate()
    block.position = pos
    block.set("block_color", tint)
    add_child(block)
