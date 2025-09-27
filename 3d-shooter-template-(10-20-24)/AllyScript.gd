extends CharacterBody3D

var HostilesFound = [] # Array to contain nodes of hostiles to attack within range
var Health = 2 # Health of the ally
var Damage = 1 # Damage of the ally
var Firerate = 0.6 # How long the ally has to wait between shots
var Ready2Fire = 1 # 1 means the ally is ready to fire, 0 means the ally needs to wait to fire
const SPEED = 5 # Speed of the ally
const JUMP_VELOCITY = 4.5 # Jump velocity of the ally (Currently not used)
# If jumping is implemented, it may require a raycast to see if the ally is blocked and needs to jump
var Movement = "Random" # Current movement type
# Random - ally moves around randomly
# Targeted - ally goes after a particular enemy
# Shooting - ally is stationary to shoot
var Target = position # position ally is moving to
var rng = RandomNumberGenerator.new() # random number generator

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	Health = 2 # Starting health, can be modified or randomized
	Damage = 1 # Starting damage, can be modified or randomized
	Target = position + Vector3(rng.randi_range(-10,10),position.y,rng.randi_range(-10,10))
	# Sets the target to random position near the ally

func _physics_process(delta):
	if Health > 0: # Only lets the ally move or shoot if alive
		if len(HostilesFound) > 0 and Movement != "Targeted": # Checks that the ally has found hostiles and is not currently targeting anyone
			Movement = "Targeted" # Changes movement type to targeted
			Target = HostilesFound[rng.randi_range(0,len(HostilesFound) - 1)] # Picks target at random from hostile array
		if Movement == "Targeted": # Checks if already targeting someone
			if Target.is_queued_for_deletion(): # Checks if current target is being deleted
				HostilesFound.remove_at(HostilesFound.find(Target,0)) # Removes deleted target from hostiles found
				if len(HostilesFound) > 0: # Checks if there are other hostiles to target
					Movement = "Targeted" # Changes movement type to targeted
					Target = HostilesFound[rng.randi_range(0,len(HostilesFound) - 1)] # Sets new target
				else:
					Movement = "Random" # Changes movement type to random
					Target = position + Vector3(rng.randi_range(-20,20),position.y,rng.randi_range(-20,20))
					# Sets a new target position
			else:
				if sqrt(pow(position.x - Target.position.x,2) + pow(position.z - Target.position.z,2)) < 15:
					# Checks if the ally is within a certain distance of their target
					Movement = "Shooting" # Changes movement type to shooting
					velocity.x = 0 # Halts x-axis movement
					velocity.z = 0 # Halts z-axis movement
		if len(HostilesFound) == 0: # Checks if there are no hostiles in range
			if Movement == "Random": # Checks if the ally is already moving randomly
				if $GunMesh/GunRayCast.is_colliding(): # Checks if raycast is colliding with something
					if !($GunMesh/GunRayCast.get_collider().is_in_group("Allies") or $GunMesh/GunRayCast.get_collider().is_in_group("Enemies")) and position.distance_to($GunMesh/GunRayCast.get_collision_point()) < 2:
						# Checks if the raycast is hitting something that is not an enemy or allie and, if so, checks if the distance is less than 2
						Target = position + Vector3($GunMesh/GunRayCast.get_collision_normal().x,0,$GunMesh/GunRayCast.get_collision_normal().z)*30
						# Sets a new target position in opposite direction
				if sqrt(pow(position.x - Target.x,2) + pow(position.z - Target.z,2)) < 12:
					# Checks if the enemy has already reached their target
					
					Target = position + Vector3(rng.randi_range(-20,20),position.y,rng.randi_range(-20,20))
					# Sets a new target position
			else:
				Target = position + Vector3(rng.randi_range(-20,20),position.y,rng.randi_range(-20,20))
				# Sets a new target position
			Movement = "Random"
			# Sets movement type to random if it was not already
		if not is_on_floor():
			# Checks if the ally is not on the ground
			velocity.y -= gravity * delta
			# Applies gravity
		
		if Movement == "Targeted": # Checks if ally is targeting a hostile
			look_at(Vector3(Target.position.x,position.y,Target.position.z)) # Looks at target
			$GunMesh.look_at(Target.position) # Gun looks at target separately
			
			# The following if statements change the velocity to bring the ally closer to it's target
			if Target.position.x > (position.x + 5):
				velocity.x = SPEED
			if Target.position.x < (position.x - 5):
				velocity.x = -SPEED
			if Target.position.z > (position.z + 5):
				velocity.z = SPEED
			if Target.position.z < (position.z - 5):
				velocity.z = -SPEED
		if Movement == "Random": # Checks if ally is moving randomly
			look_at(Vector3(Target.x,position.y,Target.z)) # Looks at target
			$GunMesh.look_at(Target) # Gun looks at target separately
			
			# The following if statements change the velocity to bring the ally closer to it's target position
			if Target.x > position.x:
				velocity.x = SPEED
			if Target.x < position.x:
				velocity.x = -SPEED
			if Target.z > position.z:
				velocity.z = SPEED
			if Target.z < position.z:
				velocity.z = -SPEED
		if Movement == "Shooting": # Checks if ally is trying to shoot at target
			look_at(Vector3(Target.position.x,position.y,Target.position.z)) # Looks at target
			$GunMesh.look_at(Target.position) # Gun looks at target separately
			if Ready2Fire == 1: # Checks if gun is ready to fire
				$GunMesh/GunFire.emitting = true # Particles are activated
				PrepNextFire() # Gun is prepared to fire again
				if $GunMesh/GunRayCast.is_colliding(): # Checks if the raycast from the gun hits an object
					if $GunMesh/GunRayCast.get_collider().is_in_group("Enemies"): # Checks if the object is an enemy
						if $GunMesh/GunRayCast.get_collider() == Target and $GunMesh/GunRayCast.get_collider().Health <= Damage: # Checks if enemy is the target and would die from the damage
							HostilesFound.remove_at(HostilesFound.find(Target,0)) # Removes target from hostile list
							if len(HostilesFound) > 0: # Checks if there are other hostiles in range
								Target = HostilesFound[rng.randi_range(0,len(HostilesFound) - 1)] # Sets new target
							else: # Activated if there are no hostiles in range
								Target = position + Vector3(rng.randi_range(-10,10),rng.randi_range(-10,10),rng.randi_range(-10,10)) # Sets new target position
								Movement = "Random" # Sets movement type to random
						$GunMesh/GunRayCast.get_collider().TakeDamage(Damage) # Tells impacted enemy to take damage
		
		move_and_slide() # Handles movement based on velocity

func PrepNextFire(): # Prepares to fire after last shot
	Ready2Fire = 0 # Prevents gun from firing
	await get_tree().create_timer(Firerate).timeout # Waits out firerate
	Ready2Fire = 1 # Allows gun to fire again


func TakeDamage(DamageTaken): # Handles damage from enemies
	Health -= DamageTaken # Subtracts damage from health
	$BloodParticles.restart() # Activates blood particles
	if Health <= 0: # Checks if the health is 0 or less
		await get_tree().create_timer(1).timeout # Gives 1 second for particles to finish
		queue_free() # Deletes ally


func _on_detection_area_body_entered(body): # Activates when an object enters the detection area
	if body.is_in_group("Enemies"): # Checks if object is an enemy
		HostilesFound.append(body) # Adds enemy to hostile list


func _on_detection_area_body_exited(body): # Activates when an object leaves the detection area
	if body.is_in_group("Enemies"): # Checks if object is an enemy
		if HostilesFound.find(body,0) != -1: # Checks that it was not removed already
			HostilesFound.remove_at(HostilesFound.find(body,0)) # Removes enemy from hostile list
