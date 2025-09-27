extends CharacterBody3D

var Health = 10 # Player Health (Only used for enemies to check)
const SPEED = 5.0 # Player Speed
const JUMP_VELOCITY = 5 # Player Jump velocity

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _input(event): # Checks for input
	if event is InputEventMouseMotion: # Checks if the input is the mouse moving
		rotate(Vector3.UP, -event.relative.x * 0.001) # Rotates the player horizontally with the mouse

func _physics_process(delta):
	Health = Globals.Health # Updates health to actual player health
	
	# Add the gravity.
	if not is_on_floor(): # Checks if the player is off the ground
		velocity.y -= gravity * delta # Applies gravity
	
	# Handles jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor(): # Checks if the player is on the ground
		velocity.y += JUMP_VELOCITY # Applies jump velocity
	
	# Get the input direction and handle the movement/deceleration.
	var input_dir = Input.get_vector("Left", "Right", "Forward", "Backward")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	# Applies the player speed in direction of input
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	move_and_slide() # Uses velocity to move the player

func TakeDamage(DamageTaken): # Handles damage from enemies
	Globals.Health -= DamageTaken # Subtracts damage from health
	$BloodParticles.restart() # Activates blood particles
	if Globals.Health <= 0: # Checks if the health is 0 or less
		await get_tree().create_timer(1).timeout # Gives 1 second for particles to finish
		print("GameOver") # Prints "GameOver" to console to signify player should be dead
		# Player death is currently not implemented
		# This could be implemented with a menu under the canvas layer that only is visible at death while everything else is paused
		# Alternatively, the player could be sent to separate game over scene
