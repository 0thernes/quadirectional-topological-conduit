#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue.
"""RFC 3161 (DigiCert TSA) & 3-Calendar Bitcoin OpenTimestamps (.ots) stamper and verifier
for data/MANIFEST.sha256 and MANIFEST.sha256 (Playbook v1.3 Gold Standard provenance)."""
from __future__ import annotations

import argparse
import hashlib
import os
import shutil
import ssl
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TARGETS = [
    (ROOT / "data" / "MANIFEST.sha256", ROOT / "data" / "MANIFEST.sha256.tsr", ROOT / "data" / "MANIFEST.sha256.ots"),
    (ROOT / "MANIFEST.sha256", ROOT / "dist" / "MANIFEST.sha256.tsr", ROOT / "dist" / "MANIFEST.sha256.ots"),
]

DIGICERT_TSA_URL = "http://timestamp.digicert.com"
OTS_MAGIC = b"\x00OpenTimestamps\x00\x00Proof\x00\xbf\x89\xe2\xe8\x84\xe8\x92\x94"
OTS_CALENDARS = (
    "https://alice.btc.calendar.opentimestamps.org/digest",
    "https://bob.btc.calendar.opentimestamps.org/digest",
    "https://finney.calendar.eternitywall.com/digest",
)
SHA256_OID_DER = bytes.fromhex("0609608648016503040201")


def _ssl_ctx() -> ssl.SSLContext:
    cafile = os.environ.get("SSL_CERT_FILE")
    return ssl.create_default_context(cafile=cafile) if cafile else ssl.create_default_context()


def find_openssl() -> str | None:
    exe = shutil.which("openssl")
    if exe:
        return exe
    pf = os.environ.get("ProgramFiles")
    if pf:
        git_openssl = Path(pf) / "Git" / "usr" / "bin" / "openssl.exe"
        if git_openssl.exists():
            return str(git_openssl)
    return None


def sha256_bytes(path: Path) -> bytes:
    return hashlib.sha256(path.read_bytes()).digest()


def stamp_rfc3161(target: Path, out_tsr: Path) -> None:
    openssl = find_openssl()
    if not openssl:
        raise RuntimeError("openssl binary not found (needed for RFC 3161 stamping)")
    out_tsr.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as td:
        tmp_in = Path(td) / "target.bin"
        tmp_tsq = Path(td) / "req.tsq"
        tmp_in.write_bytes(target.read_bytes())
        subprocess.run(
            [openssl, "ts", "-query", "-data", str(tmp_in), "-sha256", "-cert", "-no_nonce", "-out", str(tmp_tsq)],
            check=True,
            capture_output=True,
        )
        req = urllib.request.Request(
            DIGICERT_TSA_URL,
            data=tmp_tsq.read_bytes(),
            headers={
                "Content-Type": "application/timestamp-query",
                "User-Agent": "quadirectional-topological-conduit/1.0.0",
            },
            method="POST",
        )
        with urllib.request.urlopen(req, timeout=25) as resp:
            tsr_bytes = resp.read()
            if resp.status != 200 or len(tsr_bytes) < 128:
                raise RuntimeError(f"DigiCert TSA returned HTTP {resp.status} ({len(tsr_bytes)} bytes)")
        out_tsr.write_bytes(tsr_bytes)
        print(f"Stamped RFC 3161 DigiCert TSA -> {out_tsr.relative_to(ROOT).as_posix()} ({len(tsr_bytes)} bytes)")


def stamp_ots(target: Path, out_ots: Path) -> None:
    digest = sha256_bytes(target)
    ctx = _ssl_ctx()
    out_ots.parent.mkdir(parents=True, exist_ok=True)
    branches: list[bytes] = []
    for url in OTS_CALENDARS:
        req = urllib.request.Request(
            url,
            data=digest,
            headers={
                "Accept": "application/vnd.opentimestamps.v1",
                "Content-Type": "application/x-www-form-urlencoded",
                "User-Agent": "quadirectional-topological-conduit/1.0.0",
            },
            method="POST",
        )
        try:
            with urllib.request.urlopen(req, context=ctx, timeout=20) as resp:
                body = resp.read()
                if resp.status == 200 and len(body) >= 16:
                    branches.append(body)
                    print(f"  OTS calendar OK: {url} ({len(body)} bytes)")
        except urllib.error.URLError as exc:
            print(f"  OTS calendar WARN ({url}): {exc}", file=sys.stderr)
    if len(branches) < 2:
        raise RuntimeError(f"Expected >= 2 OpenTimestamps calendar responses, got {len(branches)}")
    buf = bytearray()
    buf.extend(OTS_MAGIC)
    buf.append(0x01)
    buf.append(0x08)
    buf.extend(digest)
    for idx, br in enumerate(branches):
        if idx + 1 < len(branches):
            buf.append(0xFF)
        buf.extend(br)
    out_ots.write_bytes(bytes(buf))
    print(f"Stamped Bitcoin OTS -> {out_ots.relative_to(ROOT).as_posix()} ({len(buf)} bytes, {len(branches)} calendars)")


def verify_tsr(target: Path, tsr_path: Path) -> tuple[bool, str]:
    if not tsr_path.exists():
        return False, f"missing {tsr_path}"
    digest = sha256_bytes(target)
    raw = tsr_path.read_bytes()
    if not raw.startswith(b"\x30"):
        return False, "TSR is not an ASN.1 DER SEQUENCE"
    if SHA256_OID_DER not in raw:
        return False, "TSR missing SHA-256 algorithm OID"
    if (b"\x04\x20" + digest) not in raw:
        return False, f"TSR digest mismatch (expected SHA-256 {digest.hex()})"
    openssl = find_openssl()
    if openssl:
        with tempfile.TemporaryDirectory() as td:
            tmp_tsr = Path(td) / "check.tsr"
            tmp_tsr.write_bytes(raw)
            proc = subprocess.run(
                [openssl, "ts", "-reply", "-in", str(tmp_tsr), "-text"],
                capture_output=True,
                text=True,
                check=False,
            )
            if proc.returncode != 0:
                return False, f"openssl ts -reply failed: {proc.stderr.strip()}"
            if "Status: Granted" not in proc.stdout:
                return False, "TSR status is not Granted"
    return True, f"TSR OK ({target.relative_to(ROOT).as_posix()} sha256={digest.hex()[:16]}..., {len(raw)} bytes)"


def verify_ots(target: Path, ots_path: Path) -> tuple[bool, str]:
    if not ots_path.exists():
        return False, f"missing {ots_path}"
    digest = sha256_bytes(target)
    raw = ots_path.read_bytes()
    header_len = len(OTS_MAGIC) + 2 + 32
    if len(raw) <= header_len or not raw.startswith(OTS_MAGIC):
        return False, "OTS invalid or truncated header"
    if raw[len(OTS_MAGIC)] != 0x01 or raw[len(OTS_MAGIC) + 1] != 0x08:
        return False, "OTS unsupported version/hash op"
    embedded = raw[len(OTS_MAGIC) + 2 : header_len]
    if embedded != digest:
        return False, f"OTS digest mismatch (got {embedded.hex()[:16]}..., expected {digest.hex()[:16]}...)"
    cal_count = raw.count(bytes.fromhex("83dfe30d2ef90c8e"))
    if cal_count < 2:
        return False, f"OTS expected >= 2 pending calendar attestations, found {cal_count}"
    return True, f"OTS OK ({target.relative_to(ROOT).as_posix()} sha256={digest.hex()[:16]}..., {cal_count} calendars, {len(raw)} bytes)"


def main() -> int:
    parser = argparse.ArgumentParser(description="Stamp or verify RFC 3161 (.tsr) and Bitcoin OTS (.ots) proofs.")
    parser.add_argument("--stamp", action="store_true", help="Stamp manifests live against DigiCert & OTS.")
    parser.add_argument("--verify", action="store_true", help="Verify existing .tsr and .ots proofs.")
    parser.add_argument("--negative-test", action="store_true", help="Assert 1-byte tamper fails both checks.")
    args = parser.parse_args()

    if not args.stamp and not args.verify and not args.negative_test:
        args.verify = True

    if args.stamp:
        for target, tsr, ots in TARGETS:
            stamp_rfc3161(target, tsr)
            stamp_ots(target, ots)

    if args.verify:
        for target, tsr, ots in TARGETS:
            ok_t, msg_t = verify_tsr(target, tsr)
            ok_o, msg_o = verify_ots(target, ots)
            print(msg_t)
            print(msg_o)
            if not (ok_t and ok_o):
                return 1

    if args.negative_test:
        target, tsr, ots = TARGETS[0]
        with tempfile.TemporaryDirectory() as td:
            tampered = Path(td) / "tampered.sha256"
            raw = bytearray(target.read_bytes())
            raw[0] ^= 0x01
            tampered.write_bytes(bytes(raw))
            ok_t, _ = verify_tsr(tampered, tsr)
            ok_o, _ = verify_ots(tampered, ots)
            if ok_t or ok_o:
                print("FAIL: 1-byte tamper was not rejected!", file=sys.stderr)
                return 1
            print("NEGATIVE_TAMPER_PASS: 1-byte tamper rejected by both RFC 3161 (.tsr) and Bitcoin OTS (.ots).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
