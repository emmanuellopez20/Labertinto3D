extends Node
class_name AudioManager

# Audio Manager
# Manages background music and sound effects

var music_player: AudioStreamPlayer
var sfx_players: Array = []  # Array of AudioStreamPlayer nodes
var max_sfx_players: int = 5  # Maximum number of simultaneous sound effects

# Music tracks
var main_menu_music: AudioStream
var game_music: AudioStream

# Sound effects
var collect_sound: AudioStream
var damage_sound: AudioStream
var victory_sound: AudioStream
var game_over_sound: AudioStream

func _ready():
	# Create music player
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.volume_db = 0.0  # Ajusta el volumen si es necesario
	music_player.autoplay = false  # IMPORTANT: Disable autoplay
	music_player.stream = null  # No stream assigned initially
	music_player.process_mode = Node.PROCESS_MODE_ALWAYS  # Play even when game is paused
	add_child(music_player)
	
	# Create multiple SFX players for simultaneous sound effects
	for i in range(max_sfx_players):
		var sfx_player = AudioStreamPlayer.new()
		sfx_player.name = "SFXPlayer_" + str(i)
		sfx_player.volume_db = 0.0  # Ajusta el volumen si es necesario
		sfx_player.autoplay = false  # IMPORTANT: Disable autoplay
		sfx_player.stream = null  # No stream assigned initially
		sfx_player.process_mode = Node.PROCESS_MODE_ALWAYS  # Play even when game is paused
		sfx_player.finished.connect(_on_sfx_finished.bind(sfx_player))
		add_child(sfx_player)
		sfx_players.append(sfx_player)
	
	# Load audio resources (but don't play them automatically)
	load_audio_resources()
	
	# Verify no SFX players are playing
	for i in range(sfx_players.size()):
		var player = sfx_players[i]
		if player.playing:
			print("WARNING [AudioManager]: SFX player ", i, " is playing on startup! Stopping...")
			player.stop()
			player.stream = null
	
	# Verify music player is not playing
	if music_player.playing:
		print("WARNING [AudioManager]: Music player is playing on startup! Stopping...")
		music_player.stop()
		music_player.stream = null
	
	print("DEBUG [AudioManager]: AudioManager initialized with ", max_sfx_players, " SFX players")
	print("DEBUG [AudioManager]: All players verified as stopped - no autoplay detected")

func load_audio_resources() -> void:
	# Load music (only load, don't play)
	print("DEBUG [AudioManager]: Loading audio resources...")
	
	# Load music
	if ResourceLoader.exists("res://assets/audio/music/main_menu_music.ogg"):
		main_menu_music = load("res://assets/audio/music/main_menu_music.ogg")
		# Ensure music can loop
		if main_menu_music is AudioStreamOggVorbis:
			main_menu_music.loop = true
		elif main_menu_music is AudioStreamMP3:
			main_menu_music.loop = true
		print("DEBUG [AudioManager]: Main menu music loaded: .ogg")
	elif ResourceLoader.exists("res://assets/audio/music/main_menu_music.mp3"):
		main_menu_music = load("res://assets/audio/music/main_menu_music.mp3")
		if main_menu_music is AudioStreamMP3:
			main_menu_music.loop = true
		print("DEBUG [AudioManager]: Main menu music loaded: .mp3")
	else:
		print("WARNING [AudioManager]: Main menu music not found")
	
	if ResourceLoader.exists("res://assets/audio/music/game_music.ogg"):
		game_music = load("res://assets/audio/music/game_music.ogg")
		# Ensure music can loop
		if game_music is AudioStreamOggVorbis:
			game_music.loop = true
		elif game_music is AudioStreamMP3:
			game_music.loop = true
		print("DEBUG [AudioManager]: Game music loaded: .ogg")
	elif ResourceLoader.exists("res://assets/audio/music/game_music.mp3"):
		game_music = load("res://assets/audio/music/game_music.mp3")
		if game_music is AudioStreamMP3:
			game_music.loop = true
		print("DEBUG [AudioManager]: Game music loaded: .mp3")
	else:
		print("WARNING [AudioManager]: Game music not found")
	
	# Load SFX (only load, don't play - and ensure NO loop)
	# Use duplicate() to create a copy and modify loop settings without affecting the original resource
	if ResourceLoader.exists("res://assets/audio/sfx/collect_sound.ogg"):
		var loaded = load("res://assets/audio/sfx/collect_sound.ogg")
		if loaded is AudioStreamOggVorbis:
			collect_sound = loaded.duplicate()
			collect_sound.loop = false
		else:
			collect_sound = loaded
		print("DEBUG [AudioManager]: Collect sound loaded: .ogg (loop disabled)")
	elif ResourceLoader.exists("res://assets/audio/sfx/collect_sound.wav"):
		var loaded = load("res://assets/audio/sfx/collect_sound.wav")
		if loaded is AudioStreamWAV:
			collect_sound = loaded.duplicate()
			collect_sound.loop_mode = AudioStreamWAV.LOOP_DISABLED
			# Also try to disable loop_start if it exists
			if collect_sound.has_method("set_loop_start"):
				collect_sound.set_loop_start(0)
		else:
			collect_sound = loaded
		print("DEBUG [AudioManager]: Collect sound loaded: .wav (loop disabled)")
	else:
		print("WARNING [AudioManager]: Collect sound not found")
	
	if ResourceLoader.exists("res://assets/audio/sfx/damage_sound.ogg"):
		var loaded = load("res://assets/audio/sfx/damage_sound.ogg")
		if loaded is AudioStreamOggVorbis:
			damage_sound = loaded.duplicate()
			damage_sound.loop = false
		else:
			damage_sound = loaded
		print("DEBUG [AudioManager]: Damage sound loaded: .ogg (loop disabled)")
	elif ResourceLoader.exists("res://assets/audio/sfx/damage_sound.wav"):
		var loaded = load("res://assets/audio/sfx/damage_sound.wav")
		if loaded is AudioStreamWAV:
			damage_sound = loaded.duplicate()
			damage_sound.loop_mode = AudioStreamWAV.LOOP_DISABLED
			if damage_sound.has_method("set_loop_start"):
				damage_sound.set_loop_start(0)
		else:
			damage_sound = loaded
		print("DEBUG [AudioManager]: Damage sound loaded: .wav (loop disabled)")
	else:
		print("WARNING [AudioManager]: Damage sound not found")
	
	if ResourceLoader.exists("res://assets/audio/sfx/victory_sound.ogg"):
		var loaded = load("res://assets/audio/sfx/victory_sound.ogg")
		if loaded is AudioStreamOggVorbis:
			victory_sound = loaded.duplicate()
			victory_sound.loop = false
		else:
			victory_sound = loaded
		print("DEBUG [AudioManager]: Victory sound loaded: .ogg (loop disabled)")
	elif ResourceLoader.exists("res://assets/audio/sfx/victory_sound.wav"):
		var loaded = load("res://assets/audio/sfx/victory_sound.wav")
		if loaded is AudioStreamWAV:
			victory_sound = loaded.duplicate()
			victory_sound.loop_mode = AudioStreamWAV.LOOP_DISABLED
			if victory_sound.has_method("set_loop_start"):
				victory_sound.set_loop_start(0)
		else:
			victory_sound = loaded
		print("DEBUG [AudioManager]: Victory sound loaded: .wav (loop disabled)")
	else:
		print("WARNING [AudioManager]: Victory sound not found")
	
	if ResourceLoader.exists("res://assets/audio/sfx/game_over_sound.ogg"):
		var loaded = load("res://assets/audio/sfx/game_over_sound.ogg")
		if loaded is AudioStreamOggVorbis:
			game_over_sound = loaded.duplicate()
			game_over_sound.loop = false
		else:
			game_over_sound = loaded
		print("DEBUG [AudioManager]: Game over sound loaded: .ogg (loop disabled)")
	elif ResourceLoader.exists("res://assets/audio/sfx/game_over_sound.wav"):
		var loaded = load("res://assets/audio/sfx/game_over_sound.wav")
		if loaded is AudioStreamWAV:
			game_over_sound = loaded.duplicate()
			game_over_sound.loop_mode = AudioStreamWAV.LOOP_DISABLED
			if game_over_sound.has_method("set_loop_start"):
				game_over_sound.set_loop_start(0)
		else:
			game_over_sound = loaded
		print("DEBUG [AudioManager]: Game over sound loaded: .wav (loop disabled)")
	else:
		print("WARNING [AudioManager]: Game over sound not found")
	
	print("DEBUG [AudioManager]: Audio resources loading complete (SFX loop disabled, Music loop enabled)")

func play_music(track: AudioStream, loop: bool = true) -> void:
	if not music_player:
		print("WARNING [AudioManager]: Cannot play music - music_player is null")
		return
	
	if not track:
		print("WARNING [AudioManager]: Cannot play music - track is null")
		return
	
	print("DEBUG [AudioManager]: play_music() called with track: ", track.resource_path if track.resource_path else "unknown")
	
	# Stop current music before playing new one
	if music_player.playing:
		print("DEBUG [AudioManager]: Stopping current music")
		music_player.stop()
	
	# Set stream and configure loop
	music_player.stream = track
	if track is AudioStreamOggVorbis:
		track.loop = loop
		print("DEBUG [AudioManager]: Set OGG loop to: ", loop)
	elif track is AudioStreamMP3:
		track.loop = loop
		print("DEBUG [AudioManager]: Set MP3 loop to: ", loop)
	
	# Play the music
	music_player.play()
	print("DEBUG [AudioManager]: Music player started. Playing: ", music_player.playing)
	print("DEBUG [AudioManager]: Music stream: ", music_player.stream.resource_path if music_player.stream and music_player.stream.resource_path else "no path")

func stop_music() -> void:
	if music_player and music_player.playing:
		music_player.stop()
		print("DEBUG [AudioManager]: Music stopped")

func play_sfx(sound: AudioStream) -> void:
	if not sound:
		print("WARNING [AudioManager]: Cannot play SFX - sound is null")
		return
	
	# IMPORTANT: Create a duplicate and disable loop for sound effects
	# Sound effects should never loop - use duplicate to avoid modifying the original
	var sound_to_play: AudioStream = sound
	if sound is AudioStreamOggVorbis:
		sound_to_play = sound.duplicate()
		sound_to_play.loop = false
	elif sound is AudioStreamMP3:
		sound_to_play = sound.duplicate()
		sound_to_play.loop = false
	elif sound is AudioStreamWAV:
		sound_to_play = sound.duplicate()
		sound_to_play.loop_mode = AudioStreamWAV.LOOP_DISABLED
		# Force disable any loop points
		if sound_to_play.has_method("set_loop_start"):
			sound_to_play.set_loop_start(0)
	
	# Find an available SFX player
	var available_player: AudioStreamPlayer = null
	for player in sfx_players:
		if not player.playing:
			available_player = player
			break
	
	# If all players are busy, use the first one (will interrupt)
	if not available_player:
		available_player = sfx_players[0]
		# Stop any current playback
		if available_player.playing:
			available_player.stop()
	
	# Ensure player is stopped before assigning new stream
	if available_player.playing:
		available_player.stop()
	
	# Clear any existing stream to prevent conflicts
	available_player.stream = null
	
	# Play the sound (one-shot, no loop)
	available_player.stream = sound_to_play
	available_player.autoplay = false  # Ensure autoplay is disabled
	available_player.play()
	print("DEBUG [AudioManager]: Playing SFX (one-shot, no loop): ", sound.resource_path if sound.resource_path else "unknown")

func _on_sfx_finished(_player: AudioStreamPlayer) -> void:
	# Called when an SFX player finishes playing
	# This is useful for cleanup if needed
	# Player is prefixed with underscore because it's not used
	pass

# Convenience methods
func play_main_menu_music() -> void:
	if main_menu_music:
		play_music(main_menu_music)
	else:
		print("WARNING [AudioManager]: Main menu music not loaded")

func play_game_music() -> void:
	print("DEBUG [AudioManager]: play_game_music() called")
	if game_music:
		print("DEBUG [AudioManager]: Game music is loaded, calling play_music()")
		play_music(game_music)
	else:
		print("WARNING [AudioManager]: Game music not loaded - cannot play")

func play_collect_sound() -> void:
	print("DEBUG [AudioManager]: play_collect_sound() called")
	if collect_sound:
		play_sfx(collect_sound)
	else:
		print("WARNING [AudioManager]: Collect sound not loaded")

func play_damage_sound() -> void:
	print("DEBUG [AudioManager]: play_damage_sound() called")
	if damage_sound:
		play_sfx(damage_sound)
	else:
		print("WARNING [AudioManager]: Damage sound not loaded")

func play_victory_sound() -> void:
	print("DEBUG [AudioManager]: play_victory_sound() called")
	if victory_sound:
		play_sfx(victory_sound)
	else:
		print("WARNING [AudioManager]: Victory sound not loaded")

func play_game_over_sound() -> void:
	print("DEBUG [AudioManager]: play_game_over_sound() called")
	if game_over_sound:
		play_sfx(game_over_sound)
	else:
		print("WARNING [AudioManager]: Game over sound not loaded")

