extends Label


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	text = ("Ammo:\n" + str(Globals.ammo) + "/10") # Updates to display current health
	if Globals.ammo == 0:
		text = ("Ammo:\n" + "Press R to Reload")
