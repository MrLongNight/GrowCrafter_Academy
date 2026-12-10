"""Configuration for the German Kitten TTS 2 quality benchmark."""

SUPPORTED_GERMAN_VOICES = {
    "German",
    "GermanKneipe",
    "GermanProfessor",
    "GermanTrainAnnouncement",
}


def benchmark_settings(environ):
    """Return a validated German voice and CPU thread count."""
    voice = (environ.get("KITTEN_VOICE") or "German").strip() or "German"
    raw_threads = (environ.get("KITTEN_THREADS") or "4").strip() or "4"
    try:
        threads = int(raw_threads)
    except ValueError as exc:
        raise ValueError(f"KITTEN_THREADS must be an integer, got {raw_threads!r}") from exc
    if threads < 1:
        raise ValueError("KITTEN_THREADS must be at least 1")
    if voice not in SUPPORTED_GERMAN_VOICES:
        raise ValueError(f"Unsupported German voice: {voice}")
    return voice, threads
