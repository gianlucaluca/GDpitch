extends CharacterBody3D

signal contact_made(enemy)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

func _on_body_entered(body: Node) -> void:
	#if body.is_in_group("player"):
	print("should've worked")
	$EnemyData.contact_made.emit($EnemyData)
	
