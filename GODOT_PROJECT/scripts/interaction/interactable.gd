class_name Interactable
extends Area3D
## Objek yang dapat diperiksa pemain (FR-04).
## HUD mencari Interactable terdekat dari pemain, menampilkan prompt,
## dan tombol PERIKSA / tombol E memicu interact().

signal interacted(interactable: Interactable)

@export var prompt_text := "Periksa"
@export var message := ""
@export var interaction_radius := 2.8
@export var evidence_id := ""
@export var evidence_title := ""
@export var item_id := ""
@export var item_name := ""
@export var dialogue_path := ""


func _ready() -> void:
	add_to_group("interactables")
	monitoring = false
	monitorable = false


func interact() -> void:
	interacted.emit(self)
