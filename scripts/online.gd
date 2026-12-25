extends Node

const SERVER_URL = "ws://172.25.186.117:3000"

var socket := WebSocketPeer.new()
var player: Node3D
var my_id := ""
var remote_players := {}
var send_timer := 0.0

func setup(local_player: Node3D):
	player = local_player
	var error = socket.connect_to_url(SERVER_URL)
	if error != OK:
		print("ONLINE CONNECTION ERROR: ", error)
	else:
		print("CONNECTING TO MANIMARSH SERVER: ", SERVER_URL)

func _process(delta):
	socket.poll()

	var state = socket.get_ready_state()

	if state == WebSocketPeer.STATE_OPEN:
		while socket.get_available_packet_count() > 0:
			var packet = socket.get_packet().get_string_from_utf8()
			var data = JSON.parse_string(packet)
			if data is Dictionary:
				handle_message(data)

		if player:
			send_timer += delta
			if send_timer >= 0.05:
				send_timer = 0.0
				var p = player.global_position
				socket.send_text(JSON.stringify({
					"type":"state",
					"x":p.x,
					"y":p.y,
					"z":p.z,
					"rotation":player.rotation.y
				}))

func handle_message(data: Dictionary):
	match data.get("type",""):
		"welcome":
			my_id = data.get("id","")
			for p in data.get("players",[]):
				add_remote(p)
			socket.send_text(JSON.stringify({
				"type":"join",
				"name":"MANIMARSH Player"
			}))
			print("ONLINE CONNECTED. ID: ",my_id)

		"player_joined":
			add_remote(data.get("player",{}))

		"state":
			update_remote(data.get("player",{}))

		"player_left":
			remove_remote(data.get("id",""))

func add_remote(data: Dictionary):
	var id = str(data.get("id",""))
	if id == "" or id == my_id or remote_players.has(id):
		return

	var avatar := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.45
	mesh.height = 1.8
	avatar.mesh = mesh

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#e6a32d")
	avatar.material_override = mat

	get_tree().current_scene.add_child(avatar)
	remote_players[id] = avatar
	update_remote(data)

func update_remote(data: Dictionary):
	var id = str(data.get("id",""))
	if not remote_players.has(id):
		add_remote(data)
		return

	var avatar: Node3D = remote_players[id]
	avatar.global_position = Vector3(
		float(data.get("x",0)),
		float(data.get("y",2)),
		float(data.get("z",0))
	)
	avatar.rotation.y = float(data.get("rotation",0))

func remove_remote(id: String):
	if remote_players.has(id):
		remote_players[id].queue_free()
		remote_players.erase(id)

func _exit_tree():
	socket.close()
