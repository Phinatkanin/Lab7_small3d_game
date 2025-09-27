extends Camera3D
var Ready2Fire = 1 # 1 means the player is ready to fire, 0 means the player needs to wait to fire

# Called when the node enters the scene tree for the first time.
func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED # Hides and keeps the mouse centered

func _input(event): # Checks for input
	if event is InputEventMouseMotion: # Checks if the input is the mouse moving
		rotate(Vector3.LEFT, event.relative.y * 0.001) # Rotates the player vertically with the mouse
	if event.is_action_pressed("Shoot") and Ready2Fire == 1: # Checks if input is for shooting and the player is ready to shoot
		$GunFire.emitting = true # Particles are activated
		PrepNextFire() # Gun is prepared to fire again
		if $GunRayCast.is_colliding(): # Checks if the raycast from the gun hits an object
			if $GunRayCast.get_collider().is_in_group("Enemies"): # Checks if the object is an enemy
				$GunRayCast.get_collider().TakeDamage(Globals.Damage) # Tells impacted enemy to take damage

func PrepNextFire(): # Prepares to fire after last shot
	Ready2Fire = 0 # Prevents gun from firing
	await get_tree().create_timer(Globals.Firerate).timeout # Waits out firerate
	Ready2Fire = 1 # Allows gun to fire again

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
