extends CharacterBody3D

signal enemy_died(spawn_position) # New signal to notify a spawner

var HostilesFound = [] # Array to contain nodes of hostiles to attack within range
var Health = 2 # Health of the enemy
var Damage = 1 # Damage of the enemy
var Firerate = 0.6 # How long the enemy has to wait between shots
var Ready2Fire = 1 # 1 means the enemy is ready to fire, 0 means the enemy needs to wait to fire
const SPEED = 0.5 # Speed of the enemy
const JUMP_VELOCITY = 4.5 # Jump velocity of the enemy (Currently not used)
const MAX_SHOOT_RANGE = 2.0 # <--- NEW: Max distance to stop and shoot. MUST be <= RayCast length.
# If jumping is implemented, it may require a raycast to see if the enemy is blocked and needs to jump
var Movement = "Random" # Current movement type
# Random - enemy moves around randomly
# Targeted - enemy goes after a particular enemy
# Shooting - enemy is stationary to shoot
var Target = position # position enemy is moving to
var rng = RandomNumberGenerator.new() # random number generator

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var animation_player = $Zombie/AnimationPlayer

func _ready():
	Health = 2 # Starting health, can be modified or randomized
	Damage = 1 # Starting damage, can be modified or randomized
	Target = position + Vector3(rng.randi_range(-10,10),position.y,rng.randi_range(-10,10))
	# Sets the target to random position near the enemy

func _physics_process(delta):
	if Health > 0: # Only lets the enemy move or shoot if alive
		if len(HostilesFound) > 0 and Movement != "Targeted": # Checks that the enemy has found hostiles and is not currently targeting anyone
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
				# --- CHANGED LINE ---
				if sqrt(pow(position.x - Target.position.x,2) + pow(position.z - Target.position.z,2)) < MAX_SHOOT_RANGE:
					# Checks if the enemy is within the defined shooting range
					Movement = "Shooting" # Changes movement type to shooting
					velocity.x = 0 # Halts x-axis movement
					velocity.z = 0 # Halts z-axis movement
		if len(HostilesFound) == 0: # Checks if there are no hostiles in range
			if Movement == "Random": # Checks if the enemy is already moving randomly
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
			# Checks if the enemy is not on the ground
			velocity.y -= gravity * delta
			# Applies gravity
		
		if Movement == "Targeted": # Checks if enemy is targeting a hostile
			look_at(Vector3(Target.position.x,position.y,Target.position.z)) # Looks at target
			$GunMesh.look_at(Target.position) # Gun looks at target separately
			
			# The following if statements change the velocity to bring the enemy closer to it's target
			# This logic is what causes the 'dancing' movement around the target due to the +5/-5 offset.
			if Target.position.x > (position.x + 5):
				velocity.x = SPEED
			if Target.position.x < (position.x - 5):
				velocity.x = -SPEED
			if Target.position.z > (position.z + 5):
				velocity.z = SPEED
			if Target.position.z < (position.z - 5):
				velocity.z = -SPEED
		if Movement == "Random": # Checks if enemy is moving randomly
			look_at(Vector3(Target.x,position.y,Target.z)) # Looks at target
			$GunMesh.look_at(Vector3(Target.x,position.y,Target.z)) # Gun looks at target separately 
			
			# The following if statements change the velocity to bring the enemy closer to it's target position
			if Target.x > position.x:
				velocity.x = SPEED
			if Target.x < position.x:
				velocity.x = -SPEED
			if Target.z > position.z:
				velocity.z = SPEED
			if Target.z < position.z:
				velocity.z = -SPEED
			
		if Movement == "Shooting": # Checks if enemy is trying to shoot at target
			look_at(Vector3(Target.position.x,position.y,Target.position.z)) # Looks at target
			$GunMesh.look_at(Target.position) # Gun looks at target separately
			animation_player.play("Armature|Attack")
			if Ready2Fire == 1: # Checks if gun is ready to fire
				$GunMesh/GunFire.emitting = true # Particles are activated
				PrepNextFire() # Gun is prepared to fire again
				if $GunMesh/GunRayCast.is_colliding(): # Checks if the raycast from the gun hits an object
					if $GunMesh/GunRayCast.get_collider().is_in_group("Allies") or $GunMesh/GunRayCast.get_collider().is_in_group("Player"): # Checks if the object is an ally or the player
						if $GunMesh/GunRayCast.get_collider() == Target and Target.Health <= Damage: # Checks if enemy is the target and would die from the damage
							HostilesFound.remove_at(HostilesFound.find(Target,0)) # Removes target from hostile list
							if len(HostilesFound) > 0: # Checks if there are other hostiles in range
								Target = HostilesFound[rng.randi_range(0,len(HostilesFound) - 1)] # Sets new target
							else: # Activated if there are no hostiles in range
								Target = position + Vector3(rng.randi_range(-10,10),rng.randi_range(-10,10),rng.randi_range(-10,10)) # Sets new target position
								Movement = "Random" # Sets movement type to random
						$GunMesh/GunRayCast.get_collider().TakeDamage(Damage) # Tells impacted hostile to take damage
		
		move_and_slide() # Handles movement based on velocity
		
		if Movement != 'Shooting':
			animation_player.play("Armature|Walk")

func PrepNextFire(): # Prepares to fire after last shot
	Ready2Fire = 0 # Prevents gun from firing
	await get_tree().create_timer(Firerate).timeout # Waits out firerate
	Ready2Fire = 1 # Allows gun to fire again


func TakeDamage(DamageTaken): # Handles damage from the player or allies
	Health -= DamageTaken # Subtracts damage from health
	$BloodParticles.restart() # Activates blood particles
	if Health <= 0: # Checks if the health is 0 or less
		var spawn_pos = position # Store the current position before deletion
		emit_signal("enemy_died", spawn_pos) # Signal the death and pass the respawn location
		await get_tree().create_timer(1).timeout # Gives 1 second for particles to finish
		queue_free() # Deletes enemy


func _on_detection_area_body_entered(body): # Activates when an object enters the detection area
	if body.is_in_group("Player") or body.is_in_group("Allies"): # Checks if object is an ally or the player
		HostilesFound.append(body) # Adds ally or player to hostile list


func _on_detection_area_body_exited(body): # Activates when an object leaves the detection area
	if body.is_in_group("Player") or body.is_in_group("Allies"): # Checks if object is an ally or the player
		if HostilesFound.find(body,0) != -1: # Checks that it was not removed already
			HostilesFound.remove_at(HostilesFound.find(body,0)) # Removes enemy from hostile list
