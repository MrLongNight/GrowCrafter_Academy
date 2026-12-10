# Kitten TTS 2 – English emotion audition

## Purpose
Focused listening comparison of the larger 1.7B Kitten TTS 2 model. Four English voices are compared at the model's standard/default speaking speed. Bella and Bruno are the legacy KittenTTS 0.8 baseline voices; Maeve and Marcus are additional built-in Kitten TTS 2 character voices. No speed variants are generated.

## Model configuration
- Model: `KittenML/kitten-tts-2`
- Language-model weights: `emb4` (469 MB download variant)
- Decoder: `default` (quality decoder)
- Expression preset: `expressive` (sampling preset for expression controls, not a speed setting)
- Speed: default; no `speed` argument is passed.
- Sample rate: model native 24 kHz; WAV audition files are converted to mono OGG Vorbis at 44.1 kHz.

The emb4 variant is the 1.7B model with a quantized embedding. It is not the Mini model. The default decoder is downloaded separately, so the complete model footprint is larger than 469 MB.

## Coverage
- Baseline voices: Bella (female) and Bruno (male).
- Additional Kitten TTS 2 character voices: Maeve (female, cozy storyteller) and Marcus (male, smooth radio-DJ profile).
- 10 emotion tags per voice: mundane (neutral reference), joyful, excited, sad, angry, contemplative, tender, nervous, stern and surprised.
- 4 inline vocal event examples per voice: laugh, gasp, sigh and scoff.
- 1 emphasis example per voice using triple-parenthesis markup (`(((word)))`).
- Total: 60 samples (15 per voice).
- Identical base text for emotion comparisons across all four voices.
- Output OGG files are temporary audition assets and must be deleted from the repository after approval.

## Important
Emotion steering is early beta. The documented ten emotion tags automatically enable emotion conditioning; tags guide delivery but do not guarantee a fixed performance. The four selected vocal events are valid inline controls. Triple parentheses are the documented emphasis syntax. Effects vary by voice and sentence. Samples are not approved runtime assets and must not be registered in `pubspec.yaml`.
