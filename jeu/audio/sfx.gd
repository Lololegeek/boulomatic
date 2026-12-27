extends Node
# Joue bruitages et musiques. Les fichiers sont fabriqués par tools/make_audio.
var pool: Array[AudioStreamPlayer3D] = []
var cache := {}
var next := 0
var music: AudioStreamPlayer

func _ready() -> void:
	for i in 20:
		var p := AudioStreamPlayer3D.new()
		p.unit_size = 2.5
		p.max_distance = 20.0
		p.attenuation_filter_cutoff_hz = 20500
		add_child(p)
		pool.append(p)
	music = AudioStreamPlayer.new()
	music.volume_db = -17.0
	add_child(music)

func stream(name_: String) -> AudioStream:
	if not cache.has(name_):
		var path := "res://audio/sons/%s.ogg" % name_
		cache[name_] = load(path) if ResourceLoader.exists(path) else null
		if cache[name_] == null:
			push_warning("Son manquant : " + name_)
	return cache[name_]

func play(name_: String, pos: Vector3, volume := 1.0, pitch := 1.0) -> void:
	var s := stream(name_)
	if s == null:
		return
	var p := pool[next]
	next = (next + 1) % pool.size()
	p.stream = s
	p.global_position = pos
	p.volume_db = linear_to_db(clampf(volume, 0.01, 1.5)) - 2.0
	p.pitch_scale = pitch
	p.play()

# Boucle attachée à une machine (friture, moteur...).
func loop(name_: String, parent: Node3D) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	var s := stream(name_)
	if s is AudioStreamOggVorbis:
		s.loop = true
	p.stream = s
	p.unit_size = 1.5
	p.volume_db = -6.0
	parent.add_child(p)
	return p

func play_music(name_: String) -> void:
	var path := "res://audio/musiques/%s.ogg" % name_
	if not ResourceLoader.exists(path):
		return
	var s: AudioStreamOggVorbis = load(path)
	s.loop = true
	if music.stream == s and music.playing:
		return
	music.stream = s
	music.play()
