# 3arab TTS Small — Arabic Audiobook Reader

**An Arabic Text-to-Speech Model Built on Kyutai Pocket TTS**

3arab TTS Small is an Arabic Text-to-Speech (TTS) project built on the open-source architecture of [Kyutai Pocket TTS](https://huggingface.co/kyutai/pocket-tts).

It adapts the original architecture for Arabic speech generation using dedicated Arabic model weights, an Arabic-specific tokenizer, custom configuration, and approximately **400 hours of Arabic speech training data**.

The project is designed for efficient CPU inference, streaming audio generation, voice cloning, and eventually becoming a complete Arabic audiobook reader.

It is an independently developed Arabic edition, not simply a renamed copy of the original Pocket TTS project.

---
## Model and Voice Assets

The pretrained Arabic model weights and assets are available on Hugging Face:

- **Hugging Face Model:** [3arab-TTS-Small-v1](https://huggingface.co/sherif1313/3arab-TTS-Small-v1)


## Table of Contents

- [Features](#features)
- [Relationship to Kyutai Pocket TTS](#relationship-to-kyutai-pocket-tts)
- [Technical Architecture](#technical-architecture)
- [Differences Between the Models](#differences-between-the-models)
- [Installation](#installation)
- [Model and Voice Assets](#model-and-voice-assets)
- [Running the Server](#running-the-server)
- [Command-Line Audio Generation](#command-line-audio-generation)
- [Voice Cloning](#voice-cloning)
- [Streaming Architecture](#streaming-architecture)
- [Arabic Language Processing](#arabic-language-processing)
- [Training](#training)
- [Performance and Resource Usage](#performance-and-resource-usage)
- [Arabic Audiobook Reader](#arabic-audiobook-reader)
- [Roadmap](#roadmap)
- [Known Limitations](#known-limitations)
- [For Developers and Researchers](#for-developers-and-researchers)
- [Acknowledgements](#acknowledgements)
---

## Features

### Speech Generation

- Approximately 100 million parameters.
- Designed to run on CPU without requiring a GPU.
- Streaming audio generation.
- Designed for long text input.
- Relatively low resource consumption.
- Arabic-specific model weights and tokenizer.
- Voice cloning using reference recordings.
- More than 20 reference voices, with support for adding additional voices.
- Python API.
- Command-Line Interface (CLI).
- Local HTTP API powered by FastAPI.

### Performance

- Approximately 200 ms time to first audio chunk under the tested configuration.
- Approximately 6× real-time generation on an Apple MacBook Air M4 under the tested conditions.
- Designed to operate using approximately two CPU cores.

Performance varies depending on hardware, configuration, text length, and inference settings. These figures are benchmarks, not guaranteed results on every system.

---

## Relationship to Kyutai Pocket TTS

3arab TTS Small is built on the open-source Kyutai Pocket TTS project.

It reuses the original project's core technical architecture and adapts it for Arabic speech generation.

However, the Arabic edition introduces its own model assets and language-specific components:

- Independently trained Arabic model weights.
- Arabic-specific tokenizer and vocabulary.
- Arabic inference configuration.
- Arabic speech training data.
- Arabic-oriented text processing.
- Project-specific streaming and audiobook development.

The original Kyutai model and the Arabic model are separate model configurations with different weights and tokenization systems.

**Users do not need to install the original Kyutai Pocket TTS project separately to run 3arab TTS Small.**

---

## Technical Architecture

The project inherits the following core concepts from Kyutai Pocket TTS:

### 1. Flow Language Model

The Flow Language Model is responsible for generating speech representations from text and voice conditioning.

3arab TTS Small uses Arabic-trained model weights with its dedicated tokenizer and configuration.

### 2. Mimi Neural Audio Codec

The Mimi neural audio codec provides the audio representation and reconstruction components used by the underlying architecture.

### 3. Voice Conditioning

Reference recordings can be used to condition speech generation and reproduce a target voice identity.

### 4. CPU Inference

The underlying architecture is designed for efficient CPU execution without requiring dedicated GPU hardware.

### 5. Streaming Generation

The project includes a project-owned streaming pipeline designed to emit audio incrementally rather than waiting for an entire recording to be generated.

---

## Differences Between the Models

| Property | Kyutai Pocket TTS | 3arab TTS Small |
|---|---|---|
| Developer | Kyutai | Independent Arabic adaptation |
| Primary goal | Multilingual speech generation | Arabic speech generation |
| Language focus | Original supported languages | Arabic |
| Training data | Original Kyutai training data | Approximately 400 hours of Arabic speech |
| Model weights | Original Kyutai weights | Arabic-trained weights |
| Tokenizer | Original tokenizer | Arabic-specific tokenizer |
| Vocabulary | Original vocabulary | Arabic-specific vocabulary |
| Configuration | Original model configuration | Arabic-specific configuration |
| Text processing | Original language handling | Arabic-oriented processing |
| Voice cloning | Supported | Supported |
| Reference voices | Original voice assets | Arabic project voice assets |
| Streaming | Supported | Supported |
| CPU inference | Supported | Supported |
| Python API | Available | Available |
| CLI | Available | Available |
| HTTP API | Available | Available |

### Model and Weight Differences

The most important distinction is that 3arab TTS Small does not simply feed Arabic text into the original Kyutai weights.

It uses dedicated Arabic-trained weights, an Arabic-specific tokenizer, and a corresponding inference configuration.

Consequently, the original model's weights and tokenizer should not be mixed with the Arabic model's assets.

---

## Installation

### Requirements

- Python 3.10–3.14 (Python 3.12 is recommended for the documented setup).
- [uv](https://docs.astral.sh/uv/) package manager.
- Linux, macOS, or Windows with a suitable Python environment.
- Sufficient disk space for model weights, tokenizer assets, and reference voices.
- Approximately 9 GB of storage for the model assets, depending on the release and included files.

A GPU is not required for CPU inference.

### 1. Clone the repository

```bash
git clone https://github.com/sherif1313/3arab-TTS-Small.git
cd 3arab-TTS-Small
```
## For inference only (recommended — skips development dependencies):

```bash

uv sync --frozen --no-dev --extra audio

```
## And note if user wants full dev env for training

```bash

uv sync --frozen

```


The project uses its own `.venv` directory to isolate its Python dependencies from other projects and system-wide packages.

This helps prevent dependency conflicts involving Python, PyTorch, and other libraries.

### 5. Verify the Installation

```bash
uv run python -m arab_tts_small --help
```

---

## Model and Voice Assets

The project requires its Arabic model assets and tokenizer.

The expected project structure is:

```text
3arab-TTS-Small/
│
├── arab_tts_small/
│   ├── __init__.py
│   ├── main.py
│   ├── models/
│   ├── pipelines/
│   └── static/
│
├── configs/
│   └── inference_arabic.yaml
│
├── models/
│   └── arabic/
│       └── model.safetensors
│
├── ara-toks/
│   └── tokenizer.json
│
├── voices/
│   └── default.wav
│
├── voice_samples/
│   └── ...
│
├── pyproject.toml
├── uv.lock
└── README.md
```

The exact model and voice files depend on the published release.

**Important:** The Arabic model weights, tokenizer, configuration, and any required voice-state files must be compatible with each other.

Do not replace Arabic model assets with original Kyutai assets unless the corresponding configuration explicitly supports them.

---
### Command-Line Audio Generation

You can generate Arabic speech using either CPU or GPU with `uv run`.

**CPU Inference:**
```bash
uv run python -m arab_tts_small.main generate \
  --config configs/inference_arabic.yaml \
  --text "السلام عليكم هذا اختبار للنموذج العربي." \
  --device cpu \
  --output-path test_cpu.wav
```

**GPU Inference (CUDA):**
```bash
uv run python -m arab_tts_small.main generate \
  --config configs/inference_arabic.yaml \
  --text "السلام عليكم هذا اختبار للنموذج العربي." \
  --device cuda \
  --output-path test_cuda.wav
```

**Notes:**
- CPU inference does not require an NVIDIA GPU.
- GPU inference requires a compatible NVIDIA GPU and CUDA-enabled PyTorch.
- `uv run` automatically runs the command using the project's environment.

## Running the Server

Start the local HTTP server:

```bash
uv run python -m arab_tts_small.main serve \
  --config configs/inference_arabic.yaml \
  --default-voice voices/default.wav \
  --host 127.0.0.1 \
  --port 8000
```

Open the web interface:

```text
http://127.0.0.1:8000
```

The local server provides:

- Browser-based text input.
- Voice selection.
- Reference voice input.
- Audio generation.
- Streaming audio playback.

### API Endpoints

| Endpoint | Method | Purpose |
|---|---|---|
| `/` | GET | Web interface |
| `/health` | GET | Health check |
| `/voices` | GET | List available voice states |
| `/tts` | POST | Generate speech |

The `/tts` endpoint accepts multipart form data, including text and optional voice-conditioning inputs.

For the exact request schema, inspect:

```text
http://127.0.0.1:8000/openapi.json
```

---

## Voice Cloning

3arab TTS Small supports voice cloning through reference recordings.

The system supports two approaches depending on whether the recording has an aligned text transcript.

### 1. Text-Aligned Recordings

When a recording has a matching text transcript:

1. The recording and transcript are treated as an aligned pair.
2. A suitable cut point is selected at a word boundary.
3. The audio segment before that cut point is used as the voice reference.
4. The remaining speech can be used for subsequent processing or generation.

Word-boundary selection helps avoid cutting through spoken words.

### 2. Recordings Without Text Alignment

When no matching transcript is available:

1. A suitable audio window is selected from the recording.
2. The selected segment is used as the voice reference.
3. The model uses that reference to condition speech generation.

### Adding More Voices

Users can add additional reference voices without being limited to the initially bundled voice collection.

The project supports extending its voice collection with additional reference recordings and compatible voice-state assets.

---

## Streaming Architecture

Streaming is an important part of the 3arab TTS Small development.

The project includes a standalone, project-owned streaming pipeline with its own control flow.

It is designed to operate independently of the batch-generation path.

### Incremental Audio Output

Instead of waiting for the complete audio to be generated, the streaming pipeline emits audio chunks as they become available.

This reduces the time before playback begins.

### Voice Identity Continuity

The reference voice is maintained across streamed chunks to help preserve consistent voice identity.

### Long-Text Compatibility

The streaming pipeline is designed to cooperate with long-text segmentation so that large inputs can be processed incrementally.

### Integration

The streaming architecture is intended to be reusable through:

- Python API.
- Local HTTP API.
- CLI.
- Embedded application integrations.

---

## Arabic Language Processing

Arabic introduces language-specific challenges that require dedicated handling.

The project is designed around Arabic text and its characteristics.

### Arabic Letters and Writing

- Arabic characters and Unicode representation.
- Arabic-specific vocabulary.
- Diacritics and vowel marks.
- Arabic punctuation.

### Text Normalization

The project aims to support:

- Text cleaning.
- Punctuation normalization.
- Arabic number normalization.
- Handling of diacritics when needed.
- Long sentences and paragraphs.

### Number Handling

Number reading remains a known limitation.

Numbers should be normalized into appropriate Arabic words before generation when accurate pronunciation is important.

Examples include:

- Cardinal numbers.
- Ordinal numbers.
- Dates.
- Currency.
- Decimal values.

---

## Training

3arab TTS Small uses Arabic speech data for model adaptation and training.

### Training Data

- Approximately 400 hours of Arabic speech.
- Arabic-specific text and audio data.
- Dedicated Arabic tokenizer.
- Arabic-trained model weights.

### Training Objectives

The training process adapts the underlying speech-generation architecture to Arabic speech and its linguistic characteristics.

The objective is to improve Arabic pronunciation, text-to-speech alignment, and natural speech generation.

### Model Checkpoints

Training checkpoints and intermediate artifacts are development assets.

They are not necessarily required for normal inference.

The published inference release should include the compatible model weights and configuration needed to run the model.

---

## Performance and Resource Usage

The architecture is designed for efficient CPU inference.

| Metric | Reported Value |
|---|---|
| Model size | Approximately 100M parameters |
| Inference hardware | CPU |
| GPU requirement | Not required |
| Time to first audio | Approximately 200 ms |
| Generation speed | Approximately 6× real-time on MacBook Air M4 |
| CPU usage target | Approximately 2 cores |
| Arabic training data | Approximately 400 hours |

These are project-reported measurements under specific test conditions. Actual results depend on hardware, operating system, text length, and inference settings.

---

## Arabic Audiobook Reader

The long-term goal of 3arab TTS Small is to become a complete Arabic audiobook reader.

The planned application will support:

### Book Formats

- TXT files.
- EPUB files.

### Smart Text Segmentation

The reader is intended to organize text hierarchically:

```text
Book
 └── Chapter
      └── Paragraph
           └── Sentence
                └── Audio Segment
```

The segmentation system should preserve the original order of chapters and paragraphs.

### Continuous Audio Generation

- Generate speech in manageable chunks.
- Maintain voice identity between chunks.
- Minimize unwanted pauses.
- Save generated audio incrementally.
- Merge audio segments into a complete audiobook.

### Audiobook Player

Planned playback features include:

- Resume reading from the last saved position.
- Save reading progress.
- Navigate between chapters.
- Skip forward and backward.
- Export generated audiobooks.

### Arabic Text Preparation

Before speech generation, the reader will support:

- Text cleaning.
- Number normalization.
- Punctuation handling.
- Diacritics processing when necessary.

---

## Roadmap

The following roadmap distinguishes the core inference system from future audiobook development.

### Core TTS

- [x] Arabic model and inference configuration.
- [x] CPU inference.
- [x] Local HTTP server using FastAPI.
- [x] Python package and CLI.
- [x] Voice cloning support.
- [x] Reference voice assets.
- [x] Arabic-specific tokenizer and weights.
- [x] Streaming generation pipeline.

### Arabic Language Processing

- [ ] Advanced Arabic text cleaning.
- [ ] Comprehensive Arabic number normalization.
- [ ] Improved punctuation handling.
- [ ] Optional automatic diacritization.

### Audiobook Reader

- [ ] TXT file support.
- [ ] EPUB file support.
- [ ] Smart text segmentation.
- [ ] Chapter and paragraph preservation.
- [ ] Continuous multi-chunk audio generation.
- [ ] Chunk saving and audio merging.
- [ ] Audiobook player.
- [ ] Reading-position persistence.
- [ ] Chapter navigation.
- [ ] Audiobook export.

### Additional Development

- [ ] Client-side browser execution.
- [ ] Improved streaming controls.
- [ ] Expanded reference voice collection.
- [ ] Further Arabic pronunciation improvements.

**Roadmap note:** Items not marked as completed are development goals. Their inclusion here does not imply that they are already available in the current release.

---

## Known Limitations

### Arabic Number Reading

The model is not yet fully reliable when reading every numeric expression in Arabic.

Cardinal numbers, ordinal numbers, currency, decimals, and dates may require preprocessing.

Until comprehensive number normalization is implemented, converting numbers into correctly written Arabic words is recommended.

### Pronunciation and Diacritics

Arabic pronunciation can depend heavily on context and diacritics.

Some ambiguous words may require manual vocalization or preprocessing.

### Hardware-Dependent Performance

Reported generation speed and latency depend on the CPU, operating system, and inference configuration.

---

## For Developers and Researchers

3arab TTS Small is intended to support further Arabic speech-generation research and development.

The project provides a foundation for:

- Arabic TTS experimentation.
- Arabic speech-model fine-tuning.
- Voice cloning research.
- Streaming speech applications.
- Arabic audiobook development.
- Arabic text normalization.
- CPU-based speech-generation systems.

### Development Environment

The project uses an isolated Python environment:

```bash
uv python install 3.12
uv venv --python 3.12 .venv
uv sync --locked
```

### Inspect CLI Commands

```bash
uv run python -m arab_tts_small --help
```

### Inspect the Server API

After starting the server:

```text
http://127.0.0.1:8000/openapi.json
```

### Important Compatibility Considerations

The Arabic model uses its own model weights, tokenizer, and inference configuration.

When modifying the model or experimenting with new checkpoints, ensure that:

1. The model architecture matches the checkpoint.
2. The tokenizer matches the embedding vocabulary.
3. The configuration uses the correct vocabulary size.
4. The reference voice assets are compatible.
5. The model weights are not accidentally mixed with original Kyutai weights.

---

## Acknowledgements

We sincerely thank the **Kyutai team** for developing and open-sourcing Pocket TTS.

Their work provides the technical foundation and architectural inspiration for 3arab TTS Small.

- [Kyutai Organization](https://kyutai.org/)
- [Kyutai Pocket TTS on Hugging Face](https://huggingface.co/kyutai/pocket-tts)

We also acknowledge the contributors and researchers whose work in speech synthesis, neural audio codecs, and open-source machine learning makes projects like this possible.

---

## Project

**3arab TTS Small — Arabic Audiobook Reader**

GitHub: https://github.com/sherif1313/3arab-TTS-Small

An independent Arabic speech-generation project built on Kyutai Pocket TTS, with dedicated Arabic model weights, tokenizer, training, and development goals.

---

## License and Attribution

This project builds on the open-source Kyutai Pocket TTS architecture.

Please refer to the original project's license and preserve all required copyright and attribution notices.

The license governing the independently trained Arabic model weights, datasets, and bundled voice assets should be specified separately in the release documentation.

