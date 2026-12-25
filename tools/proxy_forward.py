#!/usr/bin/env python3
"""Proxy lokal tanpa auth -> proxy egress terautentikasi dari env https_proxy.

Gradle/Java gagal CONNECT lewat proxy terautentikasi VM ini (connection
reset). Script ini mendengarkan 127.0.0.1:18080 dan meneruskan dengan
Proxy-Authorization dari env. Kredensial tidak dicetak/disimpan.
"""
import base64
import os
import select
import socket
import sys
import threading
import urllib.parse

UP = urllib.parse.urlparse(os.environ["https_proxy"])
AUTH = ""
if UP.username:
    raw = f"{urllib.parse.unquote(UP.username)}:{urllib.parse.unquote(UP.password or '')}"
    AUTH = base64.b64encode(raw.encode()).decode()
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 18080


def relay(a, b):
    try:
        while True:
            r, _, _ = select.select([a, b], [], [], 60)
            if not r:
                break
            for s in r:
                data = s.recv(65536)
                if not data:
                    return
                (b if s is a else a).sendall(data)
    except OSError:
        pass
    finally:
        for s in (a, b):
            try:
                s.close()
            except OSError:
                pass


def handle(client):
    try:
        req = b""
        while b"\r\n\r\n" not in req and len(req) < 65536:
            chunk = client.recv(4096)
            if not chunk:
                client.close()
                return
            req += chunk
        head, _, rest = req.partition(b"\r\n\r\n")
        lines = head.split(b"\r\n")
        method, target = lines[0].split(b" ")[:2]
        print("REQ", method.decode(), target.decode(), flush=True)
        upstream = socket.create_connection((UP.hostname, UP.port), timeout=30)
        if method == b"CONNECT":
            upstream.sendall(
                b"CONNECT " + target + b" HTTP/1.1\r\nHost: " + target +
                b"\r\nProxy-Authorization: Basic " + AUTH.encode() +
                b"\r\nProxy-Connection: keep-alive\r\n\r\n")
            resp = b""
            while b"\r\n\r\n" not in resp:
                chunk = upstream.recv(4096)
                if not chunk:
                    break
                resp += chunk
            print("UPSTREAM", resp.split(b"\r\n")[0].decode(errors="replace"), flush=True)
            if b" 200" not in resp.split(b"\r\n")[0]:
                client.sendall(b"HTTP/1.1 502 Bad Gateway\r\n\r\n")
                upstream.close()
                client.close()
                return
            client.sendall(b"HTTP/1.1 200 Connection Established\r\n\r\n")
            if rest:
                upstream.sendall(rest)
        else:
            # HTTP biasa: teruskan apa adanya + header auth
            lines.insert(1, b"Proxy-Authorization: Basic " + AUTH.encode())
            upstream.sendall(b"\r\n".join(lines) + b"\r\n\r\n" + rest)
        relay(client, upstream)
    except OSError:
        try:
            client.close()
        except OSError:
            pass


def main():
    srv = socket.socket()
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("127.0.0.1", PORT))
    srv.listen(64)
    print(f"proxy_forward 127.0.0.1:{PORT} -> upstream proxy", flush=True)
    while True:
        client, addr = srv.accept()
        print("ACCEPT", addr, flush=True)
        threading.Thread(target=handle, args=(client,), daemon=True).start()


if __name__ == "__main__":
    main()
