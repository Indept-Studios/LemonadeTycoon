extends SceneTree

const MIX_RATE: int = 44100
const PEAK: float = 0.4
const OUTPUT_DIRECTORY: String = "res://assets/audio"
const SOUNDS: Dictionary[String, Array] = {
	"serve": [[520.0, 780.0, 0.07]],
	"buy": [[660.0, 660.0, 0.07], [990.0, 990.0, 0.16]],
	"day": [[784.0, 784.0, 0.12], [659.0, 659.0, 0.22]],
	"finish": [[523.0, 523.0, 0.14], [659.0, 659.0, 0.14], [784.0, 784.0, 0.14], [1047.0, 1047.0, 0.45]],
}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT_DIRECTORY)
	var exit_code := 0
	for sound_name in SOUNDS:
		var stream := AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = MIX_RATE
		stream.data = _create_samples(SOUNDS[sound_name])
		var error := stream.save_to_wav(OUTPUT_DIRECTORY.path_join(sound_name + ".wav"))
		if error != OK:
			push_error("Sound could not be saved: %s" % error_string(error))
			exit_code = 1
	quit(exit_code)


func _create_samples(notes: Array) -> PackedByteArray:
	var bytes := PackedByteArray()
	for note: Array in notes:
		var sample_count := int(MIX_RATE * float(note[2]))
		var offset := bytes.size()
		bytes.resize(offset + sample_count * 2)
		var phase := 0.0
		for index in sample_count:
			var progress := float(index) / sample_count
			phase += TAU * lerpf(note[0], note[1], progress) / MIX_RATE
			var attack := minf(progress * 20.0, 1.0)
			var wave := sin(phase) + 0.25 * sin(phase * 2.0)
			var sample := wave * 0.8 * attack * pow(1.0 - progress, 2.0) * PEAK
			bytes.encode_s16(offset + index * 2, int(sample * 32767.0))
	return bytes
