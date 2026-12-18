extends Node

var clips := {}

func _ready() -> void:
	if AudioServer.get_bus_index("SFX") < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count-1,"SFX")
	# Fundamental, decay seconds, noise fraction, number of strikes.
	for entry in [["tool",630,0.04,0.4,1],["turn",990,0.025,0.6,4],
		["tray",1740,0.12,0.08,2],["lift",180,0.13,0.38,1],
		["slip",260,0.08,0.85,2],["done",520,0.16,0.02,3],
		["coin",1310,0.10,0.03,2],["lock",420,0.05,0.38,1]]:
		clips[entry[0]] = synth(entry[1],entry[2],entry[3],entry[4])
	ambience()

func synth(hz: float, decay: float, noise: float, count: int) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var data := PackedByteArray()
	data.resize(2*int((decay*5+(count-1)*0.12)*wav.mix_rate))
	for i in range(data.size()/2):
		var t := float(i)/wav.mix_rate
		var hit := mini(int(t/0.12),count-1)
		t -= hit*0.12
		var phase := TAU*t*hz*pow(1.24,hit)
		var tone := 0.68*sin(phase)+0.32*sin(phase*2.74)
		var value := lerpf(tone,randf_range(-1,1),noise)*exp(-t/decay)
		data.encode_s16(i*2,int(value*9000))
	wav.data = data
	return wav

func play(key: String) -> void:
	var player := AudioStreamPlayer.new()
	add_child(player)
	player.bus = &"SFX"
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
	player.stream = fan
	if DisplayServer.get_name() != "headless":
		player.play()
