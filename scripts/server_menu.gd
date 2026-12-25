extends CanvasLayer

const SERVER_URL = "ws://127.0.0.1:3000"
const ROOM_COUNT = 200

var socket := WebSocketPeer.new()
var connected := false
var selected_room := 0
var room_data: Dictionary = {}
var buttons: Array[Button] = []

var status_label: Label
var grid: GridContainer
var title_label: Label

func _ready():
    layer = 100
    build_menu()
    var err = socket.connect_to_url(SERVER_URL)
    if err != OK:
        status_label.text = "Connection failed: " + str(err)

func build_menu():
    var bg = ColorRect.new()
    bg.color = Color(0.025, 0.045, 0.075, 0.97)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var margin = MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 24)
    margin.add_theme_constant_override("margin_right", 24)
    margin.add_theme_constant_override("margin_top", 20)
    margin.add_theme_constant_override("margin_bottom", 20)
    add_child(margin)

    var layout = VBoxContainer.new()
    layout.add_theme_constant_override("separation", 12)
    margin.add_child(layout)

    title_label = Label.new()
    title_label.text = "MANIMARSH NEXT CITY - SERVER SELECT"
    title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_label.add_theme_font_size_override("font_size", 25)
    layout.add_child(title_label)

    status_label = Label.new()
    status_label.text = "Connecting to MANIMARSH..."
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(status_label)

    var scroll = ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    layout.add_child(scroll)

    grid = GridContainer.new()
    grid.columns = 2
    grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation", 8)
    grid.add_theme_constant_override("v_separation", 8)
    scroll.add_child(grid)

    for i in range(1, ROOM_COUNT + 1):
        var button = Button.new()
        button.custom_minimum_size = Vector2(0, 66)
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.text = "CITY %03d\n0 / 200" % i
        button.pressed.connect(_select_room.bind(i))
        grid.add_child(button)
        buttons.append(button)

func _process(_delta):
    socket.poll()

    var state = socket.get_ready_state()

    if state == WebSocketPeer.STATE_OPEN:
        if not connected:
            connected = true
            status_label.text = "Connected - 200 servers available"
            socket.send_text(JSON.stringify({"type": "list_rooms"}))

        while socket.get_available_packet_count() > 0:
            var raw = socket.get_packet().get_string_from_utf8()
            var parsed = JSON.parse_string(raw)
            if parsed is Dictionary:
                _handle_message(parsed)

    elif state == WebSocketPeer.STATE_CONNECTING:
        status_label.text = "Connecting..."

    elif state == WebSocketPeer.STATE_CLOSED:
        connected = false
        status_label.text = "Disconnected - waiting for server"

func _handle_message(msg: Dictionary):
    match msg.get("type", ""):
        "room_list":
            for item in msg.get("rooms", []):
                var id = int(item.get("id", 0))
                if id >= 1 and id <= ROOM_COUNT:
                    room_data[id] = item
                    _update_button(id)

        "room_joined":
            selected_room = int(msg.get("room", 0))
            status_label.text = "Joined CITY %03d - %d / 200" % [
                selected_room,
                int(msg.get("players", 0))
            ]

        "error":
            status_label.text = "Server error: " + str(msg.get("message", ""))

        "player_joined", "player_left":
            socket.send_text(JSON.stringify({"type": "list_rooms"}))

func _update_button(id: int):
    var item = room_data.get(id, {})
    var count = int(item.get("players", 0))
    var capacity = int(item.get("capacity", 200))
    buttons[id - 1].text = "CITY %03d\n%d / %d players" % [
        id, count, capacity
    ]
    buttons[id - 1].disabled = count >= capacity

func _select_room(id: int):
    if not connected:
        status_label.text = "Server connection is not ready"
        return

    selected_room = id
    socket.send_text(JSON.stringify({
        "type": "join_room",
        "room": id,
        "name": "MANIMARSH PLAYER"
    }))

func _exit_tree():
    socket.close()
