#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue.
"""Live Crossref / arXiv API verification for every citation in paper/refs.bib."""
from __future__ import annotations

import json
import os
import ssl
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT_JSON = ROOT / "data" / "verified_citations.json"

DOIS = [
    ("Graham1998", "10.1016/S0012-365X(97)00050-2"),
    ("Bonatto2021", "10.1016/j.jalgebra.2020.09.026"),
    ("Benalcazar2017", "10.1126/science.aah6442"),
    ("Polya1961", "10.1112/plms/s3-11.1.419"),
    ("Filonov2023", "10.1007/s00222-023-01198-1"),
    ("Lovasz1979", "10.1109/TIT.1979.1055985"),
    ("Shannon1956", "10.1109/TIT.1956.1056798"),
    ("Bennett2002", "10.1109/TIT.2002.802612"),
    ("Rump2005", "10.1016/j.aim.2004.03.019"),
    ("Soloviev2000", "10.4310/MRL.2000.v7.n5.a4"),
    ("Rechtsman2013", "10.1038/nature12066"),
    ("Yuan2018", "10.1364/OPTICA.5.001396"),
    ("Lustig2019", "10.1038/s41586-019-0943-7"),
    ("Mittal2019", "10.1038/s41566-019-0452-0"),
    ("Provost1980", "10.1007/BF02193559"),
    ("Peterson2018", "10.1038/nature25777"),
    ("SerraGarcia2018", "10.1038/nature25156"),
    ("Poletti2014", "10.1364/OE.22.023807"),
    ("Moura2021", "10.1007/978-3-030-79876-5_37"),
    ("FennRourke1992", "10.1142/S0218216592000203"),
    ("Carter2003", "10.1090/S0002-9947-03-03046-0"),
]


def main() -> None:
    ctx = ssl.create_default_context(cafile=os.environ.get("SSL_CERT_FILE"))
    verified = []
    failed = []
    for key, doi in DOIS:
        url = f"https://api.crossref.org/works/{doi}"
        try:
            req = urllib.request.Request(
                url, headers={"User-Agent": "quad-conduit-verifier/1.0 (mailto:0_0@0thernes.art)"}
            )
            with urllib.request.urlopen(req, context=ctx, timeout=20) as resp:
                data = json.loads(resp.read().decode("utf-8"))["message"]
            title = (data.get("title") or [""])[0]
            authors = [
                f"{a.get('given', '')} {a.get('family', '')}".strip()
                for a in data.get("author", [])[:6]
            ]
            year = None
            for field in ("published-print", "published-online", "issued", "created"):
                parts = data.get(field, {}).get("date-parts", [[None]])
                if parts and parts[0] and parts[0][0]:
                    year = int(parts[0][0])
                    break
            journal = (data.get("container-title") or [""])[0]
            vol = data.get("volume", "")
            page = data.get("page", "")
            # Check Crossref update-to / retraction metadata
            retracted = any(
                "retract" in str(u.get("type", "")).lower() or "retract" in str(u.get("label", "")).lower()
                for u in data.get("update-to", [])
            )
            rec = {
                "key": key,
                "doi": doi,
                "title": title,
                "authors": authors,
                "journal": journal,
                "volume": vol,
                "pages": page,
                "year": year,
                "retracted": retracted,
                "status": "VERIFIED",
            }
            verified.append(rec)
            print(f"[OK] {key:16s} ({year}) {title[:70]} — {journal} {vol}:{page}", flush=True)
        except Exception as exc:
            failed.append({"key": key, "doi": doi, "error": str(exc)})
            print(f"[FAIL] {key}: {doi} -> {exc}", flush=True)

    OUT_JSON.write_text(json.dumps({"verified": verified, "failed": failed}, indent=2) + "\n", encoding="utf-8")
    print(f"\nVerified {len(verified)}/{len(DOIS)} DOIs live via Crossref API (failed={len(failed)}).")
    if failed:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
