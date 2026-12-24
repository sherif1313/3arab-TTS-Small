# 3arab-TTS-Small

Arabic TTS inference environment (code, configs, tokenizer).

## Model Weights

The Arabic model weights (~9 GB) are **not** included in this repository.
Download them separately to:

    models/arabic/model.safetensors

## Quick start

    "$ENV/bin/python" -m arab_tts_small.main generate \
      --config configs/inference_arabic.yaml \
      --text "السلام عليكم" \
      --device cuda \
      --output-path out.wav
