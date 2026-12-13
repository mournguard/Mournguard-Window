@tool
@abstract class_name GameWindow extends Control

const OFFSET_MAX: int = 42

signal opened
signal closed

@onready var content := %Content

var is_opened: bool
var is_closing: bool
var transition_speed_scale: float = 1.0

@abstract func is_temp_window() -> bool
@abstract func select() -> void
@abstract func deselect() -> void

func _process(_delta: float) -> void:
	if not %AnimationPlayer.is_playing(): return

	# I don't see a case where UI animations should care about time_scale
	%AnimationPlayer.speed_scale = TimeManagement.unscale(1) * transition_speed_scale

func bring_to_front() -> void:
	if !is_inside_tree(): return
	get_parent().move_child(self, -1)

func open() -> void:
	if is_opened or is_closing: return

	%Mask.material.set('shader_parameter/noise_offset', Vector2(randf() * OFFSET_MAX, randf() * OFFSET_MAX))

	%AnimationPlayer.play("Open")

	#select()

	is_opened = true
	opened.emit()

func close() -> void:
	if not is_opened or is_closing: return

	UI.select_next_window.emit()

	%Mask.material.set('shader_parameter/noise_offset', Vector2(randf() * OFFSET_MAX, randf() * OFFSET_MAX))

	%AnimationPlayer.play_backwards("Open")

	is_closing = true
	await %AnimationPlayer.animation_finished
	is_closing = false

	is_opened = false
	closed.emit()
