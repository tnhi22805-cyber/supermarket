extends Node
## Tạo âm thanh hiệu ứng đơn giản bằng code (không cần file âm thanh ngoài)

var _sample_rate: int = 22050

func play_tone(freq: float, duration: float = 0.12, volume_db: float = -12.0) -> void:
	var player := AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	gen.buffer_length = duration + 0.05
	player.stream = gen
	player.volume_db = volume_db
	add_child(player)
	player.play()
	var playback: AudioStreamGeneratorPlayback = player.get_stream_playback()
	var frames := int(_sample_rate * duration)
	var phase := 0.0
	var increment := freq / float(_sample_rate)
	for i in range(frames):
		var env := 1.0 - (float(i) / float(frames))
		var sample := sin(phase * TAU) * env * 0.45
		playback.push_frame(Vector2(sample, sample))
		phase = fmod(phase + increment, 1.0)
	var timer := get_tree().create_timer(duration + 0.08)
	timer.timeout.connect(func(): player.queue_free())

func play_pickup() -> void:
	play_tone(660.0, 0.09, -12.0)

func play_error() -> void:
	play_tone(210.0, 0.2, -10.0)

func play_click() -> void:
	play_tone(520.0, 0.05, -16.0)

func play_success() -> void:
	play_tone(523.25, 0.1, -11.0)
	await get_tree().create_timer(0.1).timeout
	play_tone(659.25, 0.1, -11.0)
	await get_tree().create_timer(0.1).timeout
	play_tone(783.99, 0.18, -10.0)
