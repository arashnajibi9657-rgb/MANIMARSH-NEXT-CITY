extends CanvasLayer

signal movement_changed(value: Vector2)
signal sprint_changed(value: bool)
signal jump_pressed

var joystick_active := false
var joystick_pointer := -1
var joystick_origin := Vector2.ZERO
var joystick_value := Vector2.ZERO
var sprint_button: Button

func _ready():
	create_ui()

func create_ui():
	var title := Label.new()
	title.text = "MANIMARSH NEXT CITY ULTRA"
	title.position = Vector2(20, 18)
	title.add_theme_font_size_override("font_size", 22)
	add_child(title)

	var info := Label.new()
	info.text = "OPEN WORLD"
	info.position = Vector2(22, 48)
	info.add_theme_font_size_override("font_size", 14)
	add_child(info)

	var stick := Control.new()
	stick.position = Vector2(35, 430)
	stick.size = Vector2(170, 170)
	stick.gui_input.connect(_on_joystick_input)
	add_child(stick)

	var base := ColorRect.new()
	base.color = Color(0.15, 0.18, 0.22, 0.55)
	base.size = Vector2(150, 150)
	base.position = Vector2(10, 10)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick.add_child(base)

	var knob := ColorRect.new()
	knob.name = "Knob"
	knob.color = Color(0.35, 0.65, 1.0, 0.85)
	knob.size = Vector2(58, 58)
	knob.position = Vector2(56, 56)
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick.add_child(knob)

	var jump := make_button("JUMP", Vector2(-110, -120))
	jump.pressed.connect(func(): jump_pressed.emit())

	sprint_button = make_button("RUN", Vector2(-110, -220))
	sprint_button.button_down.connect(func(): sprint_changed.emit(true))
	sprint_button.button_up.connect(func(): sprint_changed.emit(false))

func make_button(label_text: String, offset: Vector2) -> Button:
	var button := Button.new()
	button.text = label_text
	button.size = Vector2(90, 75)
	button.anchor_left = 1
	button.anchor_right = 1
	button.anchor_top = 1
	button.anchor_bottom = 1
	button.offset_left = offset.x
	button.offset_right = offset.x + 90
	button.offset_top = offset.y
	button.offset_bottom = offset.y + 75
	add_child(button)
	return button

func _on_joystick_input(event: InputEvent):
	if event is InputEventScreenTouch:
		if event.pressed:
			joystick_active = true
			joystick_pointer = event.index
			_update_joystick(event.position)
		elif event.index == joystick_pointer:
			joystick_active = false
			joystick_value = Vector2.ZERO
			movement_changed.emit(Vector2.ZERO)

	elif event is InputEventScreenDrag and joystick_active:
		if event.index == joystick_pointer:
			_update_joystick(event.position)

func _update_joystick(position: Vector2):
	var center := Vector2(85, 85)
	var value := (position - center) / 55.0
	joystick_value = value.limit_length(1.0)
	movement_changed.emit(joystick_value)
	var knob := get_child(2).get_node_or_null("Knob")
	if knob:
		knob.position = Vector2(56, 56) + joystick_value * 42.0
