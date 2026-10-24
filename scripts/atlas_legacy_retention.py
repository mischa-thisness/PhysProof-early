#!/usr/bin/env python3
"""Pin the complete existing v1 Atlas bundle before publishing a v2 manifest.

Integrator-only deployment helper. Reads the existing v1 manifest, verifies all
referenced bytes, logical PATL CRCs and the bundle hash, then re-puts those exact
blob/shard bytes without expiration. It never writes either manifest. The
get/put callbacks make failure and ordering tests entirely offline.
"""
from __future__ import annotations

import argparse
import importlib.util
import json
from pathlib import Path
import re
import sys
import urllib.error
import urllib.parse
import urllib.request
import zlib

import atlas_format as AF

spec = importlib.util.spec_from_file_location(
    "atlas_publication_validation", Path(__file__).with_name("check-atlas-publication.py"))
check = importlib.util.module_from_spec(spec)
spec.loader.exec_module(check)


def retain_legacy(get, put, key_metadata):
    """Callbacks: get bytes, put without expiration, and read exact-key listing metadata."""
    raw_manifest = get("atlas:manifest", check.MAX_MANIFEST)
    if raw_manifest is None:
        return {"status": "absent", "preserved": [], "manifest_written": False}
    manifest = check.strict_json(raw_manifest)
    h = check.manifest_contract(manifest)
    check.require(manifest["version"] == 1, "legacy endpoint must remain v1")
    total = len(raw_manifest)
    assets = []

    def read(key, limit):
        nonlocal total
        data = get(key, limit)
        check.require(data is not None, "missing legacy asset " + key)
        check.require(len(data) <= limit, "oversized legacy asset " + key)
        total += len(data)
        check.require(total <= check.MAX_TOTAL, "legacy bundle exceeds total byte limit")
        assets.append((key, data))
        return data

    packed = read("atlas:bin:" + h, check.MAX_ASSET)
    decoder = zlib.decompressobj(16 + zlib.MAX_WBITS)
    blob = decoder.decompress(packed, manifest["bin"]["bytes"] + 1)
    check.require(len(blob) == manifest["bin"]["bytes"] and not decoder.unconsumed_tail
                  and decoder.eof and not decoder.unused_data,
                  "invalid/truncated/oversized or concatenated legacy gzip")
    if "gzBytes" in manifest["bin"]:
        check.require(len(packed) == manifest["bin"]["gzBytes"], "legacy gzip byte count mismatch")
    version, _sections, _meta = AF.parse_atlas_bin(blob)
    check.require(version == 1, "legacy binary must remain v1")
    shards = [check.shard_contract(read("atlas:detail:" + h + ":" + d["shard"],
                                       check.MAX_ASSET), d, h) for d in manifest["detail"]]
    check.require(check.bundle_hasher()(blob, shards) == h, "legacy bundle hash mismatch")
    # All reads/validation finish before the first PUT. Concurrent publication
    # is still an integrator ownership violation; detect a changed pointer.
    check.require(get("atlas:manifest", check.MAX_MANIFEST) == raw_manifest,
                  "legacy manifest changed before preservation")
    for key, data in assets:
        put(key, data)  # Deliberately no TTL/expiration: same key and exact bytes.
        metadata = key_metadata(key)
        check.require(isinstance(metadata, dict) and metadata.get("name") == key
                      and "expiration" not in metadata,
                      "legacy expiration removal not verified " + key)
        check.require(get(key, check.MAX_ASSET) == data, "legacy retention readback mismatch " + key)
    check.require(get("atlas:manifest", check.MAX_MANIFEST) == raw_manifest,
                  "legacy manifest changed during preservation")
    return {"status": "preserved", "hash": h, "manifest_written": False,
            "manifest_sha256": check.sha(raw_manifest),
            "preserved": [{"key": key, "bytes": len(data), "sha256": check.sha(data),
                           "expiration": None, "expiration_verified": True,
                           "expiration_evidence": "exact-key KV listing"} for key, data in assets]}


class CloudflareKV:
    """Bounded direct KV API access; credentials are read from an existing private file."""
    def __init__(self, account, namespace, headers_file):
        if not all(re.fullmatch(r"[0-9a-f]{32}", s) for s in (account, namespace)):
            raise ValueError("invalid Cloudflare account/namespace ID")
        self.base = ("https://api.cloudflare.com/client/v4/accounts/" + account
                     + "/storage/kv/namespaces/" + namespace + "/values/")
        self.headers = {"Accept-Encoding": "identity"}
        for line in Path(headers_file).read_text().splitlines():
            key, sep, value = line.partition(":")
            if not sep or key not in ("Authorization", "X-Auth-Email", "X-Auth-Key"):
                raise ValueError("invalid credential header file")
            self.headers[key] = value.strip()
        self.opener = urllib.request.build_opener(check.NoRedirect())

    def request(self, key, limit, data=None):
        url = self.base + urllib.parse.quote(key, safe="")
        return self.request_url(url, limit, data)

    def request_url(self, url, limit, data=None):
        headers = self.headers | {"Content-Type": "application/octet-stream"}
        request = urllib.request.Request(url, data=data, headers=headers,
                                         method="GET" if data is None else "PUT")
        try:
            with self.opener.open(request, timeout=60) as response:
                check.require(response.status == 200, "unexpected KV API status")
                check.require(response.headers.get("Content-Encoding", "identity") == "identity",
                              "unexpected KV API transport encoding")
                body = response.read(limit + 1)
                check.require(len(body) <= limit, "KV API response exceeds byte limit")
                length = response.headers.get("Content-Length")
                check.require(length is None or (length.isdigit() and len(body) == int(length)),
                              "truncated KV API response")
                return body
        except urllib.error.HTTPError as exc:
            exc.close()
            if exc.code == 404 and data is None:
                return None
            raise ValueError("KV API HTTP " + str(exc.code)) from None

    def get(self, key, limit):
        return self.request(key, limit)

    def put(self, key, data):
        # Cloudflare replaces the previous expiration. Omitting both expiration
        # parameters makes the replacement durable; no query string is sent.
        result = check.strict_json(self.request(key, check.MAX_MANIFEST, data))
        check.require(isinstance(result, dict) and result.get("success") is True,
                      "KV preservation PUT failed")

    def key_metadata(self, key):
        # KV value metadata is user-authored; expiration lives in the keys list.
        # One bounded prefix page suffices or fails closed. Never infer absence
        # from a missing key, another key, or a truncated/ambiguous response.
        url = self.base.rsplit("/values/", 1)[0] + "/keys?" + urllib.parse.urlencode(
            {"prefix": key, "limit": 1000})
        body = self.request_url(url, check.MAX_MANIFEST)
        check.require(body is not None, "KV key listing unavailable (HTTP 404)")
        result = check.strict_json(body)
        check.require(isinstance(result, dict) and result.get("success") is True
                      and isinstance(result.get("result"), list), "KV key listing failed")
        matches = [item for item in result["result"] if isinstance(item, dict) and item.get("name") == key]
        check.require(len(matches) == 1, "exact legacy key missing or ambiguous in listing")
        return matches[0]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--account-id", required=True)
    parser.add_argument("--namespace-id", required=True)
    parser.add_argument("--headers-file", required=True, type=Path)
    args = parser.parse_args()
    try:
        kv = CloudflareKV(args.account_id, args.namespace_id, args.headers_file)
        receipt = retain_legacy(kv.get, kv.put, kv.key_metadata)
    except (check.Failure, ValueError, OSError, zlib.error) as exc:
        # Do not expose response bodies or credential headers in diagnostics.
        receipt = {"status": "failed", "error": type(exc).__name__, "manifest_written": False}
        if isinstance(exc, check.Failure):
            receipt["reason"] = str(exc)[:300]
        print(json.dumps(receipt))
        return 1
    print(json.dumps(receipt, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
