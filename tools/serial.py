#!/usr/bin/env python3
"""Drive the QEMU serial console over TCP (exec-over-serial).

usage:
  python serial.py send "<line>"     send a line, print output until idle
  python serial.py raw <hex>         send raw bytes
  python serial.py read [seconds]    just drain and print
"""
import os
import socket
import sys
import time

HOST = "127.0.0.1"
PORT = int(os.environ.get("SERIAL_PORT", "4555"))


def drain(sock, idle=1.0, total=120.0, until=None):
    out = b""
    sock.settimeout(0.2)
    start = time.time()
    last = time.time()
    while time.time() - start < total:
        try:
            chunk = sock.recv(65536)
            if chunk:
                out += chunk
                last = time.time()
                if until and any(l.strip() == until.encode() for l in out.splitlines()):
                    break
        except socket.timeout:
            if out and time.time() - last > idle:
                break
            if not out and time.time() - start > idle:
                break
    return out


def write_stdout(data):
    sys.stdout.buffer.write(data)
    sys.stdout.buffer.flush()


def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else "read"
    sock = socket.create_connection((HOST, PORT), timeout=5)
    drain(sock, idle=0.5, total=2.0)  # discard pending
    if cmd == "run":
        # shell command with an end marker; read until the marker comes back
        line = sys.argv[2] if len(sys.argv) > 2 else ""
        total = float(sys.argv[3]) if len(sys.argv) > 3 else 300.0
        marker = "__FLOW_END_%d__" % int(time.time())
        sock.sendall(("%s; echo %s\n" % (line, marker)).encode())
        out = drain(sock, idle=30.0, total=total, until=marker)
        write_stdout(out)
        return
    if cmd == "send":
        line = sys.argv[2] if len(sys.argv) > 2 else ""
        total = float(sys.argv[3]) if len(sys.argv) > 3 else 180.0
        sock.sendall(line.encode() + b"\n")
        out = drain(sock, idle=4.0, total=total)
    elif cmd == "raw":
        sock.sendall(bytes.fromhex(sys.argv[2]))
        out = drain(sock, idle=1.0, total=10.0)
    else:
        secs = float(sys.argv[2]) if len(sys.argv) > 2 else 5.0
        out = drain(sock, idle=secs, total=secs + 1)
    sock.close()
    write_stdout(out)
    write_stdout(b"\n")


if __name__ == "__main__":
    main()
