extends CharacterBody3D
# This node is only meant to take damage

var Health = 2 # Health of the enemy
var Damage = 1 # Damage of the enemy
const SPEED = 5.0 # Speed of the enemy (Not Used)
const JUMP_VELOCITY = 4.5 # Jump velocity of the enemy (Not Used)

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	Health = 2 # Starting health, can be modified or randomized
	Damage = 1 # Starting damage, can be modified or randomized

func _physics_process(delta):
	if not is_on_floor(): # Checks if the enemy is not on the ground
		velocity.y -= gravity * delta # Applies gravity

	move_and_slide() # Handles movement based on velocity

func TakeDamage(DamageTaken):  # Handles damage from enemies
	Health -= DamageTaken # Subtracts damage from health
	$BloodParticles.restart() # Activates blood particles
	if Health <= 0: # Checks if the health is 0 or less
		await get_tree().create_timer(1).timeout # Gives 1 second for particles to finis
		queue_free() # Deletes enemy
