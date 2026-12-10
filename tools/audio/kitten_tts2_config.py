"""Environment configuration for the Kitten TTS 2 German decoder benchmark."""

SUPPORTED_VOICES = {
    "German",
    "GermanKneipe",
    "GermanProfessor",
    "GermanTrainAnnouncement",
}
SUPPORTED_DECODERS = {"default", "student_w4", "student_w8"}
SUPPORTED_PRESETS = {"stable", "expressive"}


def benchmark_settings(environ):
    """Return validated voice, thread, decoder and preset settings."""
    voice = (environ.get("KITTEN_VOICE") or "German").strip() or "German"
    raw_threads = (environ.get("KITTEN_THREADS") or "4").strip() or "4"
    decoder = (environ.get("KITTEN_DECODER") or "default").strip() or "default"
    preset = (environ.get("KITTEN_PRESET") or "expressive").strip() or "expressive"

    try:
        threads = int(raw_threads)
    except ValueError as exc:
        raise ValueError(f"KITTEN_THREADS must be an integer, got {raw_threads!r}") from exc
    if threads < 1:
        raise ValueError("KITTEN_THREADS must be at least 1")
    if voice not in SUPPORTED_VOICES:
        raise ValueError(f"Unsupported German voice: {voice}")
    if decoder not in SUPPORTED_DECODERS:
        raise ValueError(f"Unsupported decoder: {decoder}")
    if preset not in SUPPORTED_PRESETS:
        raise ValueError(f"Unsupported preset: {preset}")
    return voice, threads, decoder, preset
