extends Node3D
## Scene utama: suasana malam Wanasetra — audio lingkungan loop
## (angin, jangkrik, burung malam) hasil sintesis prosedural.


func _ready() -> void:
	var ambience := AudioStreamPlayer.new()
	var stream := load("res://audio/ambience_malam.wav") as AudioStreamWAV
	if stream:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)
		ambience.stream = stream
		ambience.volume_db = -14.0
		add_child(ambience)
		ambience.play()
