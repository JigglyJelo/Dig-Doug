extends Node

func start_spawn_music(node: Node2D) -> void:
	if node is Player and Global.music.current_song != Music.MusicEnum.Chase:
		Global.music.play_song(Music.MusicEnum.Spawn)

func start_two_music(node: Node2D) -> void:
	if node is Player and Global.music.current_song != Music.MusicEnum.Chase:
		Global.music.play_song(Music.MusicEnum.Stone)
	
func start_core_music(node: Node2D) -> void:
	if node is Player and Global.music.current_song != Music.MusicEnum.Chase:
		Global.music.play_song(Music.MusicEnum.Core)

func start_final_music(node: Node2D) -> void:
	if node is Player and Global.music.current_song != Music.MusicEnum.Chase:
		Global.music.play_song(Music.MusicEnum.None)
