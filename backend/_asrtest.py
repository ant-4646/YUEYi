import base64, io, json, wave, urllib.request
buf = io.BytesIO()
with wave.open(buf, "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(16000)
    w.writeframes(b"\x00\x00" * 16000)
payload = json.dumps({"wav": base64.b64encode(buf.getvalue()).decode(), "language": "yue"}).encode()
req = urllib.request.Request("http://127.0.0.1:8010/transcribe", data=payload, headers={"Content-Type": "application/json"})
print("ASR:", urllib.request.urlopen(req, timeout=30).read().decode())
