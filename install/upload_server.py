#!/usr/bin/env python3
"""Tiny HTTP upload receiver for files the guest VM sends back."""
import http.server
import os
import socketserver


class Handler(http.server.BaseHTTPRequestHandler):
    def _save(self):
        name = os.path.basename(self.path) or "upload.bin"
        size = int(self.headers.get("Content-Length", 0))
        with open(name, "wb") as f:
            left = size
            while left > 0:
                chunk = self.rfile.read(min(left, 1 << 20))
                if not chunk:
                    break
                f.write(chunk)
                left -= len(chunk)
        self.send_response(201)
        self.end_headers()
        self.wfile.write(b"saved %d bytes as %s\n" % (size - left, name.encode()))

    do_PUT = _save
    do_POST = _save

    def log_message(self, fmt, *args):
        pass


class Server(socketserver.TCPServer):
    allow_reuse_address = True


if __name__ == "__main__":
    Server(("0.0.0.0", 8090), Handler).serve_forever()
