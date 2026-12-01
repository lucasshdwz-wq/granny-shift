## Plays sounds from res://sounds. Autoloaded as "Sfx".
extends Node

var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var music: AudioStreamPlayer
var muted := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in ["poof", "unpoof", "bonk", "coin", "ruby", "step", "ring", "caught", "huh", "door", "tick", "ding", "tv", "spin", "lullaby", "hiss", "meow", "smash", "click", "snore", "wobble", "whoosh", "sparkle"]:
		_streams[n] = load("res://sounds/%s.wav" % n)
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	music = AudioStreamPlayer.new()
	var m: AudioStreamWAV = load("res://sounds/music.wav")
	m.loop_mode = AudioStreamWAV.LOOP_FORWARD
	m.loop_begin = 0
	m.loop_end = int(m.get_length() * m.mix_rate)
	music.stream = m
	music.volume_db = -9.0
	add_child(music)

func play(n: String, db := 0.0, pitch := 1.0) -> AudioStreamPlayer:
	if not _streams.has(n): return null
	for p in _pool:
		if not p.playing:
			p.stream = _streams[n]; p.volume_db = db; p.pitch_scale = pitch
			p.play()
			return p
	return null

func start_music() -> void:
	if not music.playing: music.play()

## Faster, higher music while Granny is chasing you.
func chase(on: bool) -> void:
	music.pitch_scale = 1.22 if on else 1.0

func toggle_mute() -> void:
	muted = not muted
	AudioServer.set_bus_mute(0, muted)
