import json
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit


def response_for(path: str) -> tuple[int, dict[str, str]]:
    if path == "/":
        return 200, {
            "service": os.environ.get("SERVICE_NAME", "${{ values.name }}"),
            "status": "running",
        }
    if path in {"/healthz", "/readyz"}:
        return 200, {"status": "ok"}
    return 404, {"error": "not found"}


class RequestHandler(BaseHTTPRequestHandler):
    def do_GET(self) -> None:
        status, payload = response_for(urlsplit(self.path).path)
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


def main() -> None:
    port = int(os.environ.get("PORT", "8080"))
    server = ThreadingHTTPServer(("0.0.0.0", port), RequestHandler)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
