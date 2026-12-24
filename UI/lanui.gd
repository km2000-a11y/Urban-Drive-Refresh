extends CanvasLayer

const Kit = preload("res://UI/menu_kit.gd")
const HudStyle = preload("res://UI/hud_style.gd")

var ip_field: LineEdit
var status_label: Label

func _ready():
	hide()
	var root := Kit.screen(self, Kit.tr_key("multi_device_play"), _on_back_pressed)
	var host := Kit.card(24)
	root.add_child(host)
	HudStyle.place(host, 0.0, 0.0, 580, 250, Kit.MARGIN, 130)
	var host_box := Kit.vbox(16)
	host.add_child(host_box)
	host_box.add_child(Kit.label(Kit.tr_key("host_lan"), 30, HudStyle.TEXT, true))
	var host_button := Kit.button(Kit.tr_key("host_lan"), _on_host_pressed, 24, true)
	host_button.name = "HostButton"
	host_button.custom_minimum_size.y = 60
	host_box.add_child(host_button)

	var join := Kit.card(24)
	root.add_child(join)
	HudStyle.place(join, 0.0, 0.0, 580, 250, 652, 130)
	var join_box := Kit.vbox(16)
	join.add_child(join_box)
	join_box.add_child(Kit.label(Kit.tr_key("join_lan"), 30, HudStyle.TEXT, true))
	ip_field = LineEdit.new()
	ip_field.placeholder_text = Kit.tr_key("enter_ip_of_host_to_join_game")
	ip_field.custom_minimum_size.y = 54
	ip_field.add_theme_font_size_override("font_size", 20)
	ip_field.add_theme_stylebox_override("normal", Kit.box(Kit.BG, Kit.BORDER))
	ip_field.add_theme_stylebox_override("focus", Kit.box(Kit.BG, HudStyle.ACCENT))
	join_box.add_child(ip_field)
	var join_button := Kit.button(Kit.tr_key("join_lan"), _on_join_pressed, 24, true)
	join_button.name = "JoinButton"
	join_button.custom_minimum_size.y = 60
	join_box.add_child(join_button)

	status_label = Kit.label("", 22, HudStyle.WARNING)
	root.add_child(status_label)
	HudStyle.place(status_label, 0.0, 0.0, 1184, 40, Kit.MARGIN, 410)
	if LanManager.has_signal("status_changed"):
		LanManager.status_changed.connect(_on_status_changed)

func _on_host_pressed():
	status_label.text = "Hosting game..."
	LanManager.start_host()

func _on_join_pressed():
	var ip :String= ip_field.text.strip_edges()
	if ip == "":
		status_label.text = "Enter host IP"
		return

	status_label.text = "Joining %s..." % ip
	LanManager.join_host(ip)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://UI/main_menu.tscn")

func _on_status_changed(msg: String):
	status_label.text = msg
