extends AudioStreamPlayer
class_name Music

var current_song: MusicEnum = MusicEnum.None

func _ready() -> void:
	play_song(MusicEnum.Spawn)
	Global.music = self

enum MusicEnum {None,Spawn,Chase,Stone,Core}
func play_song(song: MusicEnum) -> void:
	if current_song == song:
		return
	current_song = song
	match song:
		MusicEnum.None:
			stream = null
		MusicEnum.Spawn:
			stream = load("res://Music/onehorsetown.ogg")
		MusicEnum.Chase:
			stream = load("res://Music/8-bit_danger_strong_boss.ogg")
		MusicEnum.Stone:
			stream = load("res://Music/dungeon2.ogg")
		MusicEnum.Core:
			stream = load("res://Music/Exploring a cave.ogg")
	playing = true
