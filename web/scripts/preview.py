"""Serve the mobile preview and the same fixed weather endpoint as the web app."""
import argparse
import json
import time
import subprocess
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Lock

PUBLIC = Path(__file__).resolve().parents[1] / "public"
FORECAST_URL = "https://api.bmkg.go.id/publik/prakiraan-cuaca?adm4=31.71.03.1001"
lock = Lock()
forecast = b""
updated = 0.0


class Preview(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(PUBLIC), **kwargs)

    def do_GET(self):
        if self.path != "/api/weather/kemayoran":
            return super().do_GET()
        global forecast, updated
        try:
            with lock:
                if not forecast or time.monotonic() - updated > 600:
                    # System curl uses the native trust store on the development Mac.
                    payload = subprocess.check_output(
                        ["curl", "--fail", "--silent", "--max-time", "5", FORECAST_URL],
                        timeout=6,
                    )
                    json.loads(payload)
                    forecast, updated = payload, time.monotonic()
                body = forecast
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Cache-Control", "public, max-age=600")
            self.end_headers()
            self.wfile.write(body)
        except (OSError, ValueError, subprocess.SubprocessError):
            self.send_error(503, "Forecast temporarily unavailable")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=3000)
    args = parser.parse_args()
    ThreadingHTTPServer(("127.0.0.1", args.port), Preview).serve_forever()
