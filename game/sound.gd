extends Node

var clips := {}

func _ready() -> void:
	if AudioServer.get_bus_index("SFX") < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count-1,"SFX")
	# Fundamental, decay seconds, noise fraction, number of strikes.
	for entry in [["tool",450,0.065,0.16,1],["turn",540,0.04,0.24,1],
		["tray",1050,0.135,0.04,2],["lift",175,0.13,0.19,1],
		["slip",240,0.09,0.33,2],["done",520,0.16,0.02,3],
		["coin",860,0.10,0.03,2],["lock",330,0.07,0.2,1],
		["seat", 760, 0.032, 0.55, 1], ["snap", 310, 0.066, 0.30, 1],
		["dry", 195, 0.036, 0.45, 2], ["shutter",760,0.032,0.42,2],["vent",145,0.18,0.68,1]]:
		clips[entry[0]] = synth(entry[1],entry[2],entry[3],entry[4])
	synthesize_alarm()
	ambience()

func synth(hz: float, decay: float, noise: float, count: int) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var data := PackedByteArray()
	data.resize(2*int((decay*5+(count-1)*0.12)*wav.mix_rate))
	var smooth := 0.0
	for i in range(data.size()/2):
		var time := float(i)/wav.mix_rate
		var sample := 0.0
		for hit in range(count):
			var t := time-hit*0.12
			if t < 0:
				break
			var phase := TAU*t*hz*pow(1.24,hit)
			var tone := 0.84*sin(phase)+0.16*sin(phase*2.12)
			var envelope := smoothstep(0,0.009,t)*exp(-t/decay)
			sample += lerpf(tone,randf_range(-1,1),noise)*envelope
		smooth = lerpf(smooth,sample,0.31)
		var fade := smoothstep(0,180,data.size()/2-i)
		data.encode_s16(i*2,int(clampf(smooth,-1,1)*fade*4800))
	wav.data = data
	return wav

# Two slightly detuned bells, each with an inharmonic overtone.
func synthesize_alarm() -> void:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var data := PackedByteArray()
	data.resize(2 * int(1.65 * wav.mix_rate))
	for i in range(data.size() / 2):
		var t := float(i) / wav.mix_rate - 0.047
		var sample := 0.0
		for hit in range(10):
			var age := t - hit * 0.117
			if age < 0:
				break
			var phase := TAU * age * (1070 if hit % 2 else 860)
			sample += (sin(phase) + 0.37 * sin(phase * 2.71)) * smoothstep(0, 0.002, age) * exp(-age * 10.5)
		data.encode_s16(i * 2, int(sample * 3800))
	wav.data = data
	clips["alarm"] = wav

func play(key: String, pitch := 1.0) -> void:
	var player := AudioStreamPlayer.new()
	add_child(player)
	player.bus = &"SFX"
	player.volume_db = -5 if key == "turn" else -2
	player.pitch_scale = pitch
	player.stream = clips[key]
	player.finished.connect(player.queue_free)
	player.play()

func ambience() -> void:
	# Low fan hum with filtered airflow. Integer frequencies meet at loop boundaries.
	var fan := AudioStreamWAV.new()
	fan.format = AudioStreamWAV.FORMAT_16_BITS
	fan.mix_rate = 22050
	var noise := 0.0
	var data := PackedByteArray()
	data.resize(fan.mix_rate*2)
	for i in range(fan.mix_rate):
		var t := TAU*i/fan.mix_rate
		noise = lerpf(noise,randf_range(-1,1),0.06)
		data.encode_s16(2*i,int(165*sin(94*t)+65*sin(188*t)+540*noise))
	fan.data = data
	fan.loop_mode = AudioStreamWAV.LOOP_FORWARD
	fan.loop_end = fan.mix_rate
	var player := AudioStreamPlayer.new()
	player.name = "Kipas"
	add_child(player)
	player.bus = &"SFX"
	player.volume_db = -6
	player.stream = fan
	if DisplayServer.get_name() != "headless":
		player.play()
