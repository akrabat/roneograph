#!/usr/bin/env python3
"""Builds the color profile of the gray pages of a PDF: gray with the sRGB tone curve.

It renders exactly like Core Graphics' "Generic Gray Gamma 2.2" profile, whose curve is the sRGB one,
but every PDF embeds its gray profile, and that one carries 2 KB of names in many languages and a 1024-point curve.
256 points give the same result for the 8-bit values a page is made of.

Usage: python3 tools/gray-profile.py
Writes Gray.icc into ScannerKit/Sources/ScannerKit/Resources.
"""
import pathlib
import struct

OUTPUT = pathlib.Path(__file__).resolve().parent.parent / "ScannerKit/Sources/ScannerKit/Resources/Gray.icc"
D50 = (0.9642, 1.0, 0.8249)
POINTS = 256


def fixed(value):
    return struct.pack(">i", round(value * 65536))


def padded(data):
    return data + b"\0" * (-len(data) % 4)


def srgb(value):
    return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4


def main():
    name = b"Gray with the sRGB curve\0"
    tags = [
        (b"desc", b"desc" + b"\0" * 4 + struct.pack(">I", len(name)) + name + b"\0" * 78),
        (b"cprt", b"text" + b"\0" * 4 + b"No copyright, use freely\0"),
        (b"wtpt", b"XYZ " + b"\0" * 4 + b"".join(fixed(v) for v in D50)),
        (b"kTRC", b"curv" + b"\0" * 4 + struct.pack(f">I{POINTS}H", POINTS, *(round(65535 * srgb(i / (POINTS - 1))) for i in range(POINTS)))),
    ]
    offset = 128 + 4 + 12 * len(tags)
    table, body = struct.pack(">I", len(tags)), b""
    for signature, data in tags:
        table += signature + struct.pack(">II", offset + len(body), len(data))
        body += padded(data)
    header = struct.pack(">I", offset + len(body)) + b"\0" * 4 + struct.pack(">I", 0x02100000) + b"mntrGRAYXYZ "
    header += struct.pack(">6H", 2026, 1, 1, 0, 0, 0) + b"acsp" + b"\0" * 28 + b"".join(fixed(v) for v in D50)
    OUTPUT.write_bytes(header.ljust(128, b"\0") + table + body)
    print(f"{OUTPUT.stat().st_size} bytes")


if __name__ == "__main__":
    main()
