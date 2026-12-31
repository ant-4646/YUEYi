"""Offline Cantonese ASR using faster-whisper (Python 3.11)."""
import json
import os
import sys

sys.path.insert(0, os.environ.get("WHISPER_DEPS", r"C:\Temp\fw-deps"))
os.environ.setdefault("HF_ENDPOINT", "https://hf-mirror.com")

from faster_whisper import WhisperModel  # noqa: E402


def main() -> None:
    audio_path = sys.argv[1]
    language = sys.argv[2] if len(sys.argv) > 2 else "yue"
    model = WhisperModel(
        os.environ.get("WHISPER_MODEL", "small"),
        device="cpu",
        compute_type="int8",
        download_root=os.environ.get("WHISPER_MODEL_ROOT", r"C:\Temp\fw-models"),
    )
    # Whisper has no separate `yue` code; Cantonese is transcribed under zh.
    # An initial prompt in Cantonese pulls the decoder toward Cantonese wording.
    prompt = None
    whisper_language = language
    if language in ("yue", "yue-Hans", "zh-HK", "cantonese"):
        whisper_language = "zh"
        prompt = "以下係廣東話對話，用粵語轉寫：打開地圖、睇下購物車、我想學廣繡、帶我去工坊。"
    segments, info = model.transcribe(
        audio_path,
        language=whisper_language,
        beam_size=5,
        vad_filter=True,
        initial_prompt=prompt,
    )
    text = "".join(segment.text for segment in segments).strip()
    print(json.dumps({"text": text, "language": info.language}, ensure_ascii=False))


if __name__ == "__main__":
    main()
