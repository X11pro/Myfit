"""Build the Killogram Chrome Web Store ZIP using public client configuration."""

import argparse
import base64
import binascii
import json
from pathlib import Path
import re
import tempfile
from urllib.parse import urlsplit
from zipfile import ZIP_DEFLATED, ZipFile


ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "extensions/myfit-routine-builder"
EXTENSION_FILES = (
    "popup.html", "popup.js", "exercise-catalog.js", "styles.css",
)


def public_connection(config_path):
    local = json.loads(config_path.read_text(encoding="utf-8"))
    url = local["SUPABASE_URL"].strip().rstrip("/")
    parsed = urlsplit(url)
    if not re.fullmatch(r"https://[a-z0-9-]+\.supabase\.co", url):
        raise ValueError("SUPABASE_URL must be a hosted HTTPS Supabase project URL.")
    key = local["SUPABASE_ANON_KEY"].strip()
    if not re.fullmatch(r"sb_publishable_[A-Za-z0-9_-]+", key):
        # Legacy Supabase clients may still use an anon JWT. Inspect only its
        # public claims to avoid accidentally packaging a privileged key.
        try:
            _, payload, _ = key.split(".")
            claims = json.loads(base64.urlsafe_b64decode(payload + "=" * (-len(payload) % 4)))
        except (ValueError, binascii.Error) as error:
            raise ValueError("Use a Supabase publishable key or legacy anon key.") from error
        project = parsed.hostname.split(".")[0]
        if not isinstance(claims, dict) or claims.get("role") != "anon" or claims.get("ref") != project:
            raise ValueError("The legacy key must have the anon role for this project.")
    return {"supabaseUrl": url, "supabaseAnonKey": key}


def write_zip(destination, connection):
    manifest = json.loads((SOURCE / "manifest.json").read_text(encoding="utf-8"))
    manifest["host_permissions"] = [f'{connection["supabaseUrl"]}/*']
    assets = [
        file for directory in ("fonts", "icons")
        for file in sorted((SOURCE / directory).iterdir()) if file.is_file()
    ]
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=destination.parent) as temp:
        staged = Path(temp) / destination.name
        with ZipFile(staged, "w", ZIP_DEFLATED) as archive:
            archive.writestr("manifest.json", json.dumps(manifest, indent=2) + "\n")
            archive.writestr("connection.json", json.dumps(connection) + "\n")
            for filename in EXTENSION_FILES:
                archive.write(SOURCE / filename, filename)
            for asset in assets:
                archive.write(asset, asset.relative_to(SOURCE))
        staged.replace(destination)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", type=Path, default=ROOT / "mobile/fitness_app/dart_defines.local.json")
    parser.add_argument("--configure-source", action="store_true", help="Prepare the unpacked source for local Chrome testing.")
    parser.add_argument("--zip", type=Path, help="Write the Chrome Web Store upload ZIP.")
    args = parser.parse_args()
    if not args.configure_source and not args.zip:
        parser.error("choose --zip, --configure-source, or both")
    try:
        connection = public_connection(args.config)
        if args.zip:
            write_zip(args.zip, connection)
        if args.configure_source:
            (SOURCE / "connection.json").write_text(json.dumps(connection) + "\n", encoding="utf-8")
    except (OSError, ValueError, KeyError, AttributeError, TypeError) as error:
        parser.exit(1, f"Could not build the extension: {error}\n")
    if args.zip:
        print(args.zip)


if __name__ == "__main__":
    main()
