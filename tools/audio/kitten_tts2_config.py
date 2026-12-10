"""Environment configuration for the Kitten TTS CPU benchmark."""


def benchmark_settings(environ):
    """Return validated voice and thread settings, including empty CI inputs."""
    voice = (environ.get("KITTEN_VOICE") or "Bella").strip() or "Bella"
    raw_threads = (environ.get("KITTEN_THREADS") or "4").strip() or "4"
    try:
        threads = int(raw_threads)
    except ValueError as exc:
        raise ValueError(f"KITTEN_THREADS must be an integer, got {raw_threads!r}") from exc
    if threads < 1:
        raise ValueError("KITTEN_THREADS must be at least 1")
    if voice not in {"Bella", "Bruno"}:
        raise ValueError(f"Unsupported KITTEN_VOICE: {voice}")
    return voice, threads
