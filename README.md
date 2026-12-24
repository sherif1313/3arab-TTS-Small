# 3arab-TTS-Small

Arabic TTS inference environment (code, configs, tokenizer).

## Model Weights




The Arabic model weights (~9 GB) are **not** included in this repository.
Download them separately to:
## Quick start

git clone https://github.com/sherif1313/3arab-TTS-Small.git
cd 3arab-TTS-Small

# 2) تثبيت بـ uv
uv sync
VENV=$PWD/.venv


## Quick start

    "$ENV/bin/python" -m arab_tts_small.main generate \
      --config configs/inference_arabic.yaml \
      --text "السلام عليكم" \
      --device cuda \
      --output-path out.wav
