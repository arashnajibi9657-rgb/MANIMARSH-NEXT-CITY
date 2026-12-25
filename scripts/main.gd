extends Node3D

const CityScript = preload("res://scripts/city.gd")
const PlayerScript = preload("res://scripts/player.gd")
const OnlineScript = preload("res://scripts/online.gd")

func _ready():
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#a9b9d0")
	env.ambient_light_energy = 0.7
	environment.environment = env
	add_child(environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -30, 0)
	sun.light_energy = 1.3
	add_child(sun)

	var city := Node3D.new()
	city.name = "OpenWorldCity"
	city.set_script(CityScript)
	add_child(city)

	var player := CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 2, 45)
	player.set_script(PlayerScript)
	add_child(player)

	var online := Node.new()
	online.name = "OnlineManager"
	online.set_script(OnlineScript)
	add_child(online)
	online.setup(player)
