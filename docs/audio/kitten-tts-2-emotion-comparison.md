# Kitten TTS 2 – English emotion audition

## Purpose
Focused listening comparison of the larger 1.7B Kitten TTS 2 model. Four English voices use identical text at the model's standard/default speaking speed. Bella and Bruno are the legacy baseline voices; Maeve and Marcus are additional Kitten TTS 2-exclusive voices. No speed variants are generated.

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
- Additional model-exclusive voices: Maeve (female, cozy storyteller) and Marcus (male, smooth radio-DJ profile).
- 10 emotion tags per voice: mundane (neutral reference), joyful, excited, sad, angry, contemplative, tender, nervous, stern and surprised.
- 4 inline vocal event examples per voice: laugh, gasp, sigh and scoff.
- Total: 56 samples (14 per voice).
- Identical base text for emotion comparisons across all four voices.
- Output OGG files are temporary audition assets and must be deleted from the repository after approval.

## Important
Emotion steering is beta. Tags guide delivery but do not guarantee a fixed performance; effects vary by voice and sentence. Samples are not approved runtime assets and must not be registered in `pubspec.yaml`.
