"""Long-running offline Cantonese ASR service (sherpa-onnx).

The model is loaded once at startup. HTTP contract is unchanged from the
previous Whisper service:

    POST /transcribe  {"wav": "<base64 wav>", "language": "yue"}
    -> {"text": "..."}

Run:
    python asr_server.py [port]
"""
import base64
import io
import json
import os
import re
import sys
import wave
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

sys.path.insert(0, os.environ.get("SHERPA_DEPS", r"C:\Temp\sherpa-deps"))

import numpy as np  # noqa: E402
import sherpa_onnx  # noqa: E402

MODEL_DIR = os.environ.get(
    "SHERPA_MODEL_DIR",
    r"C:\Temp\sherpa\sherpa-onnx-wenetspeech-yue-u2pp-conformer-ctc-zh-en-cantonese-int8-2025-09-10",
)

# wenet = 原来的粤语 CTC 模型；sensevoice = 粤语微调的 SenseVoice（ASLP-lab WSYue-ASR）
MODEL_KIND = os.environ.get("ASR_MODEL_KIND", "wenet").strip().lower()
SENSEVOICE_LANGUAGE = os.environ.get("SENSEVOICE_LANGUAGE", "yue")

RECOGNIZER = None


def get_recognizer():
    global RECOGNIZER
    if RECOGNIZER is None:
        model = os.path.join(MODEL_DIR, "model.int8.onnx")
        tokens = os.path.join(MODEL_DIR, "tokens.txt")
        if MODEL_KIND == "sensevoice":
            RECOGNIZER = sherpa_onnx.OfflineRecognizer.from_sense_voice(
                model=model,
                tokens=tokens,
                num_threads=2,
                use_itn=True,
                language=SENSEVOICE_LANGUAGE,
            )
        elif MODEL_KIND == "dolphin":
            # 22 种中文方言的 CTC 模型；实测粤语不如 SenseVoice，仅作对照保留
            RECOGNIZER = sherpa_onnx.OfflineRecognizer.from_dolphin_ctc(
                model=model,
                tokens=tokens,
                num_threads=2,
                sample_rate=16000,
                feature_dim=80,
            )
        elif MODEL_KIND == "paraformer":
            # 中/粤/英 三语 Paraformer；实测粤语不如 SenseVoice，仅作对照保留
            RECOGNIZER = sherpa_onnx.OfflineRecognizer.from_paraformer(
                paraformer=model,
                tokens=tokens,
                num_threads=2,
                sample_rate=16000,
                feature_dim=80,
            )
        else:
            RECOGNIZER = sherpa_onnx.OfflineRecognizer.from_wenet_ctc(
                model=model,
                tokens=tokens,
                num_threads=2,
                sample_rate=16000,
                feature_dim=80,
            )
    return RECOGNIZER


def wav_to_samples(data: bytes) -> np.ndarray:
    with wave.open(io.BytesIO(data), "rb") as handle:
        channels = handle.getnchannels()
        width = handle.getsampwidth()
        rate = handle.getframerate()
        frames = handle.readframes(handle.getnframes())
    if width != 2:
        raise ValueError("only 16-bit PCM is supported")
    samples = np.frombuffer(frames, dtype=np.int16).astype(np.float32) / 32768.0
    if channels > 1:
        samples = samples.reshape(-1, channels).mean(axis=1)
    if rate != 16000:
        # Simple linear resample; the App always sends 16 kHz so this is a guard.
        duration = len(samples) / rate
        target = int(duration * 16000)
        samples = np.interp(
            np.linspace(0, len(samples) - 1, target, dtype=np.float32),
            np.arange(len(samples), dtype=np.float32),
            samples,
        ).astype(np.float32)
    return samples


def transcribe(wav_bytes: bytes) -> str:
    samples = wav_to_samples(wav_bytes)
    if len(samples) < 1600:
        return ""
    recognizer = get_recognizer()
    stream = recognizer.create_stream()
    stream.accept_waveform(16000, samples)
    recognizer.decode_stream(stream)
    text = stream.result.text.strip()
    if MODEL_KIND == "sensevoice":
        # SenseVoice 会输出 <|yue|><|NEUTRAL|><|Speech|> 这类标签，去掉只留正文
        text = re.sub(r"<\|[^|]*\|>", "", text).strip()
    return text


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def do_GET(self):
        if self.path == "/health":
            self._send(200, {
                "status": "ok",
                "engine": "sherpa-onnx",
                "model": "sensevoice-yue" if MODEL_KIND == "sensevoice" else "wenetspeech-yue",
                "kind": MODEL_KIND,
            })
        else:
            self._send(404, {"detail": "not found"})

    def do_POST(self):
        if self.path != "/transcribe":
            self._send(404, {"detail": "not found"})
            return
        try:
            length = int(self.headers.get("Content-Length", "0"))
            payload = json.loads(self.rfile.read(length) or b"{}")
            wav = base64.b64decode(payload.get("wav", ""))
            if not wav:
                self._send(400, {"detail": "empty audio"})
                return
            self._send(200, {"text": transcribe(wav), "language": "yue"})
        except Exception as exc:  # noqa: BLE001
            self._send(500, {"detail": str(exc)})

    def _send(self, code: int, body: dict):
        data = json.dumps(body, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8010
    get_recognizer()
    ThreadingHTTPServer(("127.0.0.1", port), Handler).serve_forever()
