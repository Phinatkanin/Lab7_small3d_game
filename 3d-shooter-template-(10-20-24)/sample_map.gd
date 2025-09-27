# EnemySpawner.gd or MainLevel.gd
extends Node

@export var EnemyScene: PackedScene # Reference to your enemy scene
const RESPAWN_TIME = 10.0

# Function to connect the signal when an enemy is added to the scene
func add_enemy(enemy_instance):
	add_child(enemy_instance)
	# Connect the signal from the newly created enemy
	enemy_instance.enemy_died.connect(_on_enemy_died)

# Function that receives the signal and handles the timer
func _on_enemy_died(spawn_position: Vector3):
	print("Enemy died. Starting respawn timer...")
	
	# Create a OneShot timer node
	var timer = Timer.new()
	add_child(timer)
	timer.one_shot = true
	timer.wait_time = RESPAWN_TIME
	
	# Connect the timer's timeout signal to the respawn function
	timer.timeout.connect(func(): _respawn_enemy(spawn_position, timer))
	
	timer.start()

# Function to respawn the enemy
func _respawn_enemy(spawn_position: Vector3, timer: Timer):
	if EnemyScene:
		var new_enemy = EnemyScene.instantiate()
		new_enemy.global_transform.origin = spawn_position
		add_enemy(new_enemy) # Use the helper function to add and connect the signal
		print("Enemy respawned at position: " + str(spawn_position))
	
	timer.queue_free() # Delete the timer node after respawning
