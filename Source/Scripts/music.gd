extends AudioStreamPlayer
class_name Music

var current_song: MusicEnum = MusicEnum.None
const SONG_LIST: Array[AudioStream] = [
	null,
	preload("res://Assets/Music//onehorsetown.ogg"),
	preload("res://Assets/Music//8-bit_danger_strong_boss.ogg"),
	preload("res://Assets/Music//dungeon2.ogg"),
	preload("res://Assets/Music//Exploring a cave.ogg")
]

func _ready() -> void:
	play_song(MusicEnum.Spawn)
	Global.music = self

enum MusicEnum {None,Spawn,Chase,Stone,Core}
func play_song(song: MusicEnum) -> void:
	if current_song == song:
		return
	current_song = song
	stream = SONG_LIST[song]
	playing = true
