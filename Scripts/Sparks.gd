extends GPUParticles2D
class_name Sparks

var is_finished_emitted : bool = false

func _on_finished() -> void:
	is_finished_emitted = true
	return
