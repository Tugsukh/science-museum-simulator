extends Node3D
# Tiny animation driver for exhibits. mode: "spin" (rotate about axis), "swing" (pendulum about axis),
# "bob" (move up and down), "pulse" (scale).
var mode := "spin"
var axis := Vector3.UP
var speed := 1.0
var amp := 0.5
var phase := 0.0
var _t := 0.0
var _base: Transform3D

func _ready() -> void:
	_base = transform

func _process(dt: float) -> void:
	_t += dt
	match mode:
		"spin":
			rotate(axis, speed * dt)
		"swing":
			transform = _base * Transform3D(Basis(axis, amp * sin(_t * speed + phase)), Vector3.ZERO)
		"swing_half":
			transform = _base * Transform3D(Basis(axis, amp * maxf(0.0, sin(_t * speed + phase))), Vector3.ZERO)
		"bob":
			transform = _base.translated(axis * amp * sin(_t * speed + phase))
		"pulse":
			transform = _base.scaled_local(Vector3.ONE * (1.0 + amp * sin(_t * speed + phase)))
