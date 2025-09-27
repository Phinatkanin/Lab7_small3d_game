extends Sprite3D
@onready var Particles := preload("res://HealthParticles.tscn") # Preloads the health particles to create later

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_health_pickup_area_body_entered(body): # Activates when object nears pickup
	if body.is_in_group("Player"): # Checks if the object is the player
		Globals.Health = 10 # Increases player health to 10
		var NewParticles = Particles.instantiate() # Instantiates the health particles
		NewParticles.position = position # Sets health particles to pickup position
		get_parent().add_child(NewParticles) # Adds the health particles as a child to the scene root
		queue_free() # Deletes the pickup, particles will emit in it's place
