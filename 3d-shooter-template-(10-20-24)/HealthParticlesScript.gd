extends GPUParticles3D


# Called when the node enters the scene tree for the first time.
func _ready():
	emitting = true # Starts particles when created
	await get_tree().create_timer(1).timeout # Waits 1 second for particles to finish
	queue_free() # Deletes node


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
