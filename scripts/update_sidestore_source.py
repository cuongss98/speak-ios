#!/usr/bin/env python3
"""Update SideStore / AltStore source JSON (apps.json) with a newly built IPA release."""

import argparse
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path


def compute_sha256(file_path: Path) -> str:
    digest = hashlib.sha256()
    with file_path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Update SideStore source JSON")
    parser.add_argument("--source", required=True, help="Path to apps.json")
    parser.add_argument("--ipa", required=True, help="Path to built .ipa file")
    parser.add_argument("--tag", required=True, help="Git release tag (e.g. v1.0.0)")
    parser.add_argument("--version", required=True, help="CFBundleShortVersionString")
    parser.add_argument("--build-version", required=True, help="CFBundleVersion")
    parser.add_argument("--min-os", default="16.0", help="MinimumOSVersion")
    parser.add_argument("--repo", required=True, help="GitHub owner/repo")
    parser.add_argument("--notes", default="", help="Release notes")
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    source_path = Path(args.source)
    ipa_path = Path(args.ipa)

    if not source_path.is_file():
        raise FileNotFoundError(f"Source JSON not found: {source_path}")
    if not ipa_path.is_file():
        raise FileNotFoundError(f"IPA file not found: {ipa_path}")

    size = ipa_path.stat().st_size
    sha256 = compute_sha256(ipa_path)
    release_date = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    download_url = f"https://github.com/{args.repo}/releases/download/{args.tag}/{ipa_path.name}"
    notes = args.notes.strip() or f"Phát hành SpeakFlow {args.version} (build {args.build_version})."

    with source_path.open("r", encoding="utf-8") as f:
        data = json.load(f)

    apps = data.get("apps")
    if not isinstance(apps, list) or not apps:
        raise ValueError("apps.json must contain a non-empty 'apps' list")

    app = apps[0]
    app["version"] = args.version
    app["versionDate"] = release_date
    app["versionDescription"] = notes
    app["downloadURL"] = download_url
    app["size"] = size

    existing_versions = [
        entry
        for entry in app.get("versions", [])
        if not (
            (entry.get("version") == args.version and str(entry.get("buildVersion")) == str(args.build_version))
            or entry.get("downloadURL") == download_url
        )
    ]

    new_version_entry = {
        "version": args.version,
        "buildVersion": str(args.build_version),
        "date": release_date,
        "localizedDescription": notes,
        "downloadURL": download_url,
        "size": size,
        "sha256": sha256,
        "minOSVersion": args.min_os,
    }

    app["versions"] = [new_version_entry] + existing_versions

    with source_path.open("w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")

    print(
        f"Updated {source_path}: tag={args.tag}, version={args.version} ({args.build_version}), "
        f"size={size}, sha256={sha256}"
    )


if __name__ == "__main__":
    main()
