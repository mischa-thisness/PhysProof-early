#!/usr/bin/env python3
"""Build multipart Worker metadata from validated, read-only API responses.

No API calls are made here. The CLI writes a mode-0600 file and never prints
metadata or secrets. The deployed migration tag comes from service metadata,
not /settings (whose documented schema does not include that tag).

API contract: https://developers.cloudflare.com/api/resources/workers/subresources/scripts/methods/update/
Settings: https://developers.cloudflare.com/api/resources/workers/subresources/scripts/subresources/script_and_version_settings/methods/get/
The service response shape follows the pinned Wrangler getMigrationsToUpload
implementation (workers-sdk/src/durable.ts).
"""

import argparse
import datetime
import json
import os
import re
import sys
from pathlib import Path

EVENT_CLASS = "PhysProofEventStore"
EVENT_BINDING = "LIVE_EVENTS"
MIGRATION_TAG = "live-events-v1"


class MetadataError(ValueError):
    """An invalid or unexpected deployment input; messages contain no values."""


def api_result(response):
    if (not isinstance(response, dict) or response.get("success") is not True
            or response.get("errors", []) != [] or not isinstance(response.get("result"), dict)):
        raise MetadataError("Cloudflare response is not a successful object envelope")
    return response["result"]


def migration_tag(service_response, worker_name):
    service = api_result(service_response)
    environment = service.get("default_environment")
    if service.get("id") != worker_name or not isinstance(environment, dict):
        raise MetadataError("Worker service identity or default environment is missing")
    script = environment.get("script")
    if not isinstance(script, dict) or not script:
        raise MetadataError("Worker service script metadata is missing")
    if script.get("id") != worker_name:
        raise MetadataError("Worker script identity does not match the deployment target")
    tag = script.get("migration_tag")
    if tag is not None and (not isinstance(tag, str) or not tag.strip()):
        raise MetadataError("Worker migration tag has an invalid type or value")
    return tag


def build_metadata(*, worker_name, primary_worker, kv_namespace_id,
                   compatibility_date, settings_response, service_response,
                   analytics_token=""):
    """Return JSON-ready metadata, without mutating inputs or making API calls."""
    if any(not isinstance(name, str) or not re.fullmatch(r"[a-zA-Z0-9_-]+", name)
           for name in (worker_name, primary_worker)):
        raise MetadataError("Invalid Worker name")
    if not isinstance(kv_namespace_id, str) or not re.fullmatch(r"[a-fA-F0-9]{32}", kv_namespace_id):
        raise MetadataError("Invalid KV namespace identifier")
    try:
        datetime.date.fromisoformat(compatibility_date)
    except (ValueError, TypeError):
        raise MetadataError("Invalid compatibility date") from None
    if not isinstance(analytics_token, str):
        raise MetadataError("Analytics token must be a string")

    settings = api_result(settings_response)
    bindings = settings.get("bindings")
    if not isinstance(bindings, list):
        raise MetadataError("Worker settings bindings are missing or malformed")
    tag = migration_tag(service_response, worker_name)
    primary = worker_name == primary_worker
    if (primary and tag not in (None, MIGRATION_TAG)) or (not primary and tag is not None):
        raise MetadataError("Unexpected migration tag; refusing to create, reset, or transfer a namespace")

    inherited = []
    seen = set()
    for binding in bindings:
        if (not isinstance(binding, dict) or not isinstance(binding.get("name"), str)
                or not binding["name"] or not isinstance(binding.get("type"), str)
                or not binding["type"] or binding["name"] in seen):
            raise MetadataError("Worker settings contain an invalid or duplicate binding")
        name = binding["name"]
        seen.add(name)
        if name == EVENT_BINDING:
            if (binding["type"] != "durable_object_namespace"
                    or binding.get("class_name") != EVENT_CLASS
                    or binding.get("script_name", primary_worker if primary else None) != primary_worker
                    or (primary and tag is None)):
                raise MetadataError("Existing live-event binding conflicts with the shared primary namespace")
        elif name != "PHYSPROOF" and not (name == "CF_ANALYTICS_TOKEN" and analytics_token):
            # Inherit by name: secret values are neither fetched nor reserialized.
            inherited.append({"name": name, "type": "inherit"})

    event_binding = {"name": EVENT_BINDING, "type": "durable_object_namespace", "class_name": EVENT_CLASS}
    if not primary:
        event_binding["script_name"] = primary_worker
    metadata = {
        "main_module": "index.js",
        "bindings": [{"name": "PHYSPROOF", "type": "kv_namespace", "namespace_id": kv_namespace_id},
                     event_binding, *inherited],
        "compatibility_date": compatibility_date,
        "keep_bindings": ["secret_text", "secret_key"],
    }
    flags = settings.get("compatibility_flags", [])
    if not isinstance(flags, list) or any(not isinstance(flag, str) for flag in flags):
        raise MetadataError("Worker compatibility flags are malformed")
    if flags:
        metadata["compatibility_flags"] = list(flags)
    if analytics_token:
        metadata["bindings"].append({"name": "CF_ANALYTICS_TOKEN", "type": "secret_text", "text": analytics_token})
    if primary and tag is None:
        metadata["migrations"] = {"new_tag": MIGRATION_TAG, "steps": [{"new_sqlite_classes": [EVENT_CLASS]}]}
    return metadata


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--worker", required=True)
    parser.add_argument("--primary", required=True)
    parser.add_argument("--kv-namespace", required=True)
    parser.add_argument("--compatibility-date", required=True)
    parser.add_argument("--settings", type=Path, required=True)
    parser.add_argument("--service", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    try:
        metadata = build_metadata(worker_name=args.worker, primary_worker=args.primary,
                                  kv_namespace_id=args.kv_namespace, compatibility_date=args.compatibility_date,
                                  settings_response=json.loads(args.settings.read_text()),
                                  service_response=json.loads(args.service.read_text()),
                                  analytics_token=os.environ.get("CF_ANALYTICS_TOKEN", ""))
        fd = os.open(args.output, os.O_WRONLY | os.O_CREAT | os.O_TRUNC | os.O_NOFOLLOW, 0o600)
        with os.fdopen(fd, "w") as stream:
            os.fchmod(stream.fileno(), 0o600)
            json.dump(metadata, stream)
            stream.write("\n")
    except (MetadataError, OSError, ValueError, TypeError):
        # API responses can contain binding values. Do not echo response bodies,
        # parser excerpts, exception details, environment variables, or metadata.
        print("Worker metadata validation failed; inspect the response shape and migration state securely.", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
