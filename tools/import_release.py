#!/usr/bin/env python3
"""Import a new fb_tools release into this reconstruction.

Detection does not look at URLs: home.mengelke.de/fb_tools_<NN>.php.gz answers
HTTP 200 even for unpublished versions and can serve an older build. This
mirror uses the following manifest to detect release candidates,

    https://home.mengelke.de/fb_tools.md5

    # md5_summer 30.11.2026 16:23:28 (fb_tools 0.50)
    <md5> *fb_tools.php
    ...

which gives version, publication time and the md5 of every artifact. The
project page on www.mengelke.de carries the same block but answers GitHub-hosted
runner IPs with HTTP 403, so the machine-readable file on home.mengelke.de is
used instead. The files themselves come from the per-version gzip archives on
home.mengelke.de; every download is verified against that block before anything
is written.

The full package (fb_tools.7z, source of history.txt, fb_config.json, libs/ and
plugins/) sits behind a locked attachment that needs a browser session, so it is
opt-in via --package.

Exit codes: 0 imported, up to date or pending, 1 usage or download/verify error.
"""

import argparse
import gzip
import hashlib
import html
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime

MD5_URL = "https://home.mengelke.de/fb_tools.md5"
GZ_URL = "https://home.mengelke.de/fb_tools_{nn}.{ext}.gz"
USER_AGENT = "fb-tools-mirror-importer/1.0 (+https://github.com/pizkesh/fb_Tools)"
CRAWL_DELAY = 10.0  # be polite to mengelke.de between requests
AUTHOR_NAME = "Michael Engelke"
AUTHOR_EMAIL = "noreply@example.com"
PACKAGE_FILES = ("history.txt", "fb_config.json", "LICENSE")
PACKAGE_DIRS = ("libs", "plugins")

_last_request = {}


def log(msg):
    print(msg, file=sys.stderr)


def http_get(url, referer=None):
    host = urllib.parse.urlsplit(url).netloc
    wait = CRAWL_DELAY - (time.time() - _last_request.get(host, 0.0))
    if wait > 0:
        time.sleep(wait)
    headers = {"User-Agent": USER_AGENT}
    if referer:
        headers["Referer"] = referer
    req = urllib.request.Request(url, headers=headers)
    attempt = 0
    while True:
        attempt += 1
        try:
            with urllib.request.urlopen(req, timeout=120) as resp:
                _last_request[host] = time.time()
                return resp.read()
        except (urllib.error.URLError, OSError) as exc:
            if attempt == 3:
                raise SystemExit(f"download failed: {url} ({exc})") from exc
            log(f"retrying {url} after error: {exc}")
            time.sleep(15)


def md5(data):
    return hashlib.md5(data).hexdigest()


def parse_md5(page):
    text = page.decode("iso-8859-1")
    m = re.search(
        r"md5_summer\s+(\d{2})\.(\d{2})\.(\d{4})\s+(\d{2}):(\d{2}):(\d{2})"
        r"\s+\(fb_tools\s+(\d+\.\d+)\)",
        text,
    )
    if not m:
        raise SystemExit(f"release marker '# md5_summer' not found on {MD5_URL}")
    day, month, year, hour, minute, second = (int(g) for g in m.groups()[:6])
    version = m.group(7)
    release = datetime(year, month, day, hour, minute, second)
    sums = {
        name: digest
        for digest, name in re.findall(
            r"([0-9a-f]{32}) \*([A-Za-z0-9._-]+)", text[m.end() :]
        )
    }
    if "fb_tools.php" not in sums:
        names = ", ".join(sorted(sums)) or "none"
        raise SystemExit(
            f"checksum block on {MD5_URL} is incomplete (parsed {len(sums)} checksums: {names})"
        )
    return version, release, sums, text


def parse_changelog(text, version):
    pattern = re.compile(
        rf"<span class='fbtc'>V{re.escape(version)}\s+\d{{2}}\.\d{{2}}\.\d{{4}}</span>\s*</p>"
        rf"(?:\s*<ul>(.*?)</ul>)?",
        re.DOTALL,
    )
    m = pattern.search(text)
    if not m or not m.group(1):
        return []
    bullets = []
    for item in re.findall(r"<li>(.*?)</li>", m.group(1), re.DOTALL):
        line = re.sub(r"<[^>]+>", "", item)
        line = html.unescape(line).replace("\xa0", " ")
        line = re.sub(r"\s+", " ", line).strip()
        if line:
            bullets.append(line)
    return bullets


def berlin_offset(when):
    def last_sunday(year, month):
        day = datetime(year, month, 31)
        while day.weekday() != 6:
            day = day.replace(day=day.day - 1)
        return day

    dst_start = last_sunday(when.year, 3).replace(hour=2)
    dst_end = last_sunday(when.year, 10).replace(hour=3)
    return "+0200" if dst_start <= when < dst_end else "+0100"


def git(*args, **kwargs):
    env = dict(os.environ)
    env.update(kwargs.pop("env", {}))
    return subprocess.run(
        ("git",) + args, check=True, capture_output=True, text=True, env=env, **kwargs
    ).stdout.strip()


def latest_import():
    best = None
    for line in git("log", "--format=%H %s").splitlines():
        commit, _, subject = line.partition(" ")
        m = re.match(r"^V(\d+)\.(\d+)", subject)
        if m:
            version = (int(m.group(1)), int(m.group(2)))
            if best is None or version > best[0]:
                best = (version, commit)
    return best or (None, None)


def as_tuple(version):
    return tuple(int(part) for part in version.split("."))


def unpack_package(path, workdir):
    target = os.path.join(workdir, "package")
    os.makedirs(target, exist_ok=True)
    sevenzip = shutil.which("7z") or shutil.which("7za") or shutil.which("7zr")
    if sevenzip:
        cmd = [sevenzip, "x", "-y", "-o" + target, path]
    else:
        cmd = ["bsdtar", "-xf", path, "-C", target]
    subprocess.run(cmd, check=True, capture_output=True)
    for root, _dirs, files in os.walk(target):
        if "fb_tools.php" in files:
            return root
    raise SystemExit(f"no fb_tools.php inside {path}")


def apply_package(root, repo, sums):
    changed = []
    for name in PACKAGE_FILES:
        src = os.path.join(root, name)
        if os.path.isfile(src):
            with open(src, "rb") as handle:
                data = handle.read()
            if name in sums and md5(data) != sums[name]:
                raise SystemExit(f"{name} does not match the published md5")
            write(os.path.join(repo, name), data)
            changed.append(name)
    for name in PACKAGE_DIRS:
        src = os.path.join(root, name)
        if not os.path.isdir(src):
            continue
        for entry in sorted(os.listdir(src)):
            with open(os.path.join(src, entry), "rb") as handle:
                data = handle.read()
            write(os.path.join(repo, name, entry), data)
            changed.append(name + "/" + entry)
    return changed


def write(path, data):
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    with open(path, "wb") as handle:
        handle.write(data)


def add_provenance_row(repo, version, release, source):
    path = os.path.join(repo, "PROVENANCE.md")
    if not os.path.isfile(path):
        return False
    with open(path, encoding="utf-8") as handle:
        text = handle.read()
    row = f"| {version} | {release.strftime('%d.%m.%Y')} | php + bat | {source} |"
    if re.search(rf"^\| {re.escape(version)} \|", text, re.MULTILINE):
        log(f"PROVENANCE.md already lists V{version}")
        return False
    rows = list(re.finditer(r"^\| \d+\.\d+ \|.*$", text, re.MULTILINE))
    if not rows:
        log("warning: no release table found in PROVENANCE.md, not adding a row")
        return False
    last = rows[-1]
    text = text[: last.end()] + "\n" + row + text[last.end() :]
    with open(path, "w", encoding="utf-8") as handle:
        handle.write(text)
    log(f"PROVENANCE.md: added release row for V{version}")
    return True


def parse_identity(value):
    m = re.match(r"^\s*(.*?)\s*<([^>]+)>\s*$", value)
    if not m:
        raise SystemExit(f"expected 'Name <email>', got {value!r}")
    return m.group(1), m.group(2)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--repo", default=".", help="repository root (default: .)")
    parser.add_argument(
        "--package", help="fb_tools.7z/.txz to also refresh package files"
    )
    parser.add_argument(
        "--branch", help="create and switch to this branch before committing"
    )
    parser.add_argument("--committer", help="committer identity as 'Name <email>'")
    parser.add_argument("--dry-run", action="store_true", help="report, change nothing")
    parser.add_argument(
        "--no-commit", action="store_true", help="leave changes uncommitted"
    )
    parser.add_argument(
        "--md5-file",
        help="read the checksum file from this file instead of the network",
    )
    parser.add_argument(
        "--save-md5", help="write the fetched checksum file to this file (debugging)"
    )
    parser.add_argument(
        "--json", action="store_true", help="machine readable result on stdout"
    )
    args = parser.parse_args(argv)

    md5_file = os.path.abspath(args.md5_file) if args.md5_file else None
    save_md5 = os.path.abspath(args.save_md5) if args.save_md5 else None
    repo = os.path.abspath(args.repo)
    os.chdir(repo)

    if md5_file:
        with open(md5_file, "rb") as handle:
            page = handle.read()
    else:
        page = http_get(MD5_URL)
    if save_md5:
        write(save_md5, page)
    version, release, sums, page_text = parse_md5(page)
    current, previous_commit = latest_import()
    result = {
        "version": version,
        "date": release.strftime("%d.%m.%Y"),
        "time": release.strftime("%H:%M:%S"),
        "previous": f"{current[0]}.{current[1]:02d}" if current else None,
        "changed": False,
        "branch": None,
        "files": [],
        "package": bool(args.package),
    }
    if args.branch:
        result["branch"] = args.branch.format(version=version)
    if current and as_tuple(version) <= current:
        log(
            f"up to date: repository already has V{current[0]}.{current[1]:02d}, "
            f"upstream publishes V{version}"
        )
        return emit(result, args)

    major, minor = version.split(".")
    # Archives are named after the minor version: fb_tools_08.php.gz ... fb_tools_50.php.gz
    nn = f"{major}{int(minor):02d}" if major != "0" else f"{int(minor):02d}"
    log(f"upstream publishes V{version} ({result['date']}), verifying downloads")

    files = {}
    mismatches = []
    for ext in ("php", "bat"):
        url = GZ_URL.format(nn=nn, ext=ext)
        raw = http_get(url, referer=MD5_URL)
        try:
            data = gzip.decompress(raw)
        except (OSError, EOFError) as exc:
            raise SystemExit(f"{url} is not a gzip archive") from exc
        name = "fb_tools." + ext
        expected = sums.get(name)
        if not expected:
            raise SystemExit(f"no published md5 for {name}")
        actual = md5(data)
        if actual != expected:
            mismatches.append(f"{name}: md5 {actual}, expected {expected}")
        files[name] = data
        result["files"].append(
            {
                "name": name,
                "md5": actual,
                "expected_md5": expected,
                "source": url,
                "bytes": len(data),
            }
        )

    if mismatches:
        # Compare the complete pair with the release commit, even on a patched fork.
        if previous_commit and all(
            subprocess.check_output(["git", "show", f"{previous_commit}:{name}"])
            == data
            for name, data in files.items()
        ):
            result["status"] = "pending"
            log(f"V{version} pending: both downloads still match V{result['previous']}")
            return emit(result, args)
        result["status"] = "error"
        result["error"] = "; ".join(mismatches)
        if args.json:
            emit(result, args)
        raise SystemExit(result["error"])

    workdir = None
    if args.package:
        workdir = tempfile.mkdtemp(prefix="fb_tools-package-")
        root = unpack_package(os.path.abspath(args.package), workdir)
        for name, data in list(files.items()):
            packaged = os.path.join(root, name)
            if os.path.isfile(packaged):
                with open(packaged, "rb") as handle:
                    if handle.read() != data:
                        raise SystemExit(
                            f"{name} differs between package and gzip archive"
                        )

    if args.dry_run:
        log(f"dry run: would import V{version} ({result['date']})")
        result["changed"] = True
        return emit(result, args)

    for name, data in files.items():
        write(os.path.join(repo, name), data)

    if args.package:
        extra = apply_package(root, repo, sums)
        result["files"].extend({"name": name, "source": "package"} for name in extra)
        source = f"`{os.path.basename(args.package)}` + `fb_tools_{nn}.php.gz` + `fb_tools_{nn}.bat.gz`"
    else:
        source = f"`fb_tools_{nn}.php.gz` + `fb_tools_{nn}.bat.gz` (home.mengelke.de)"
    if add_provenance_row(repo, version, release, source):
        result["files"].append({"name": "PROVENANCE.md", "source": "release table"})

    if args.no_commit:
        result["changed"] = True
        return emit(result, args)

    if result["branch"]:
        known = git("branch", "--list", result["branch"])
        git(
            "checkout",
            "-q",
            *((result["branch"],) if known else ("-b", result["branch"])),
        )

    bullets = parse_changelog(page_text, version)
    if not bullets and args.package:
        history = os.path.join(repo, "history.txt")
        if os.path.isfile(history):
            bullets = changelog_from_history(history, version)
    if not bullets:
        log("warning: no release notes found upstream, commit message stays empty")

    message = [f"V{version} {result['date']}", ""]
    message += [f"- {line}" for line in bullets]
    message += ["", f"Imported-From: {MD5_URL}"]
    for entry in result["files"]:
        if entry.get("source", "").startswith("http"):
            message.append(f"Imported-From: {entry['source']}")
    if not args.package:
        message.append(
            "Package-Files: not refreshed - the fb_tools.7z attachment needs a browser session"
        )

    touched = [entry["name"] for entry in result["files"]]
    git("add", "--", *touched)
    if git("status", "--porcelain", "--", *touched):
        env = {
            "GIT_AUTHOR_NAME": AUTHOR_NAME,
            "GIT_AUTHOR_EMAIL": AUTHOR_EMAIL,
            "GIT_AUTHOR_DATE": f"{release.strftime('%Y-%m-%dT%H:%M:%S')} {berlin_offset(release)}",
        }
        if args.committer:
            name, email = parse_identity(args.committer)
            env["GIT_COMMITTER_NAME"] = name
            env["GIT_COMMITTER_EMAIL"] = email
        git("commit", "-q", "-F", "-", env=env, input="\n".join(message) + "\n")
        result["changed"] = True
    else:
        log("nothing to commit: upstream files are identical to the working tree")

    return emit(result, args)


def changelog_from_history(path, version):
    with open(path, "rb") as handle:
        text = handle.read().decode("iso-8859-1")
    m = re.search(
        rf"^V{re.escape(version)} \d\d\.\d\d\.\d{{4}}.*?$(.*?)(?=^V\d|^$)",
        text,
        re.MULTILINE | re.DOTALL,
    )
    if not m:
        return []
    return [
        line.strip(" -\t") for line in m.group(1).splitlines() if line.strip(" -\t")
    ]


def emit(result, args):
    result.setdefault("status", "changed" if result["changed"] else "up_to_date")
    if args.json:
        print(json.dumps(result, indent=2, sort_keys=True))
    elif result["status"] == "pending":
        print(f"V{result['version']} pending, no changes made")
    else:
        status = (
            f"imported V{result['version']} {result['date']}"
            if result["changed"]
            else "no change"
        )
        print(f"{status} (branch: {result['branch'] or '-'})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
