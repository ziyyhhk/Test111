#!/usr/bin/env python3
"""Send one HMP command to the QEMU monitor and print the reply."""
import os
import socket
import sys
import time

HOST = "127.0.0.1"
PORT = int(os.environ.get("MON_PORT", "4556"))


def main():
    cmd = sys.argv[1]
    s = socket.create_connection((HOST, PORT), timeout=5)
    s.settimeout(0.3)
    time.sleep(0.3)
    try:
        while s.recv(65536):
            pass
    except socket.timeout:
        pass
    s.sendall((cmd + "\n").encode())
    out = b""
    start = time.time()
    while time.time() - start < 3:
        try:
            chunk = s.recv(65536)
            if not chunk:
                break
            out += chunk
        except socket.timeout:
            pass
    s.close()
    sys.stdout.write(out.decode("utf-8", "replace"))


if __name__ == "__main__":
    main()
