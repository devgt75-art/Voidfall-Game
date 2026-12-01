extends Node

const SAMPLE_RATE := 22050
var enabled := true

func _ready() -> void:
    enabled = Profile.sound_enabled

func set_enabled(value: bool) -> void:
    enabled = value

func play_shoot() -> void:
    _play_tone(920.0,0.045,-25.0)

func play_hit() -> void:
    _play_tone(145.0,0.10,-17.0)

func play_kill() -> void:
    _play_tone(540.0,0.075,-21.0)

func play_level_up() -> void:
    _play_tone(660.0,0.16,-17.0)
    _play_tone(880.0,0.20,-19.0)
    _play_tone(1100.0,0.24,-21.0)

func _play_tone(frequency: float, duration: float, volume_db: float) -> void:
    if not enabled:
        return
    var sample_count := maxi(1,int(SAMPLE_RATE * duration))
    var bytes := PackedByteArray()
    bytes.resize(sample_count * 2)
    for i in range(sample_count):
        var progress := float(i) / float(sample_count)
        var envelope := pow(1.0 - progress,2.0)
        var sample := sin(TAU * frequency * float(i) / float(SAMPLE_RATE)) * envelope * 0.34
        bytes.encode_s16(i * 2,int(clampf(sample,-1.0,1.0) * 32767.0))
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = SAMPLE_RATE
    stream.stereo = false
    stream.data = bytes
    var source := AudioStreamPlayer.new()
    source.stream = stream
    source.volume_db = volume_db
    add_child(source)
    source.finished.connect(source.queue_free)
    source.play()
