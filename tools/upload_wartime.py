#!/usr/bin/env python3
"""Upload a local tree to TylerCollison/Wartime via the GitHub Git Data API.

Why Git Data API: `git push` over https does not work through the
custom.github connector (verified 2026-10-28); the REST Git Data API
(blobs -> tree -> commit -> ref) is the proven route. Auth uses the
dynamic_credentials surrogate helper: no token ever appears in this
file, in argv, in the environment, or in logs. Requests go only to
api.github.com with redirects disabled.

Empty-repo quirk (important): GitHub's Git Data API returns
`409 Conflict: Git Repository is empty` for blob/tree/commit calls on
a repo with no commits (GitHub docs: use the Contents API to
initialize first). So when the repo is truly empty this script first
seeds it with one tiny placeholder file via
PUT /repos/{owner}/{repo}/contents/{path}, then uploads the real tree
as a parentless commit and force-updates refs/heads/main to it. The
seed commit becomes unreachable, leaving a single clean initial
commit whose tree is exactly the staged tree. If an upload dies after
seeding, re-running detects the lone seed commit and repeats the
orphan/force path, so the placeholder never survives a successful run.

For a non-empty repo the new commit's parent is the current branch
head and the ref is updated without force (fast-forward), unless
--force is given. The uploaded tree replaces the branch tree exactly
(no base_tree), so files deleted locally disappear remotely.

Limits: GitHub rejects blobs/files over ~100 MB. This script aborts
before uploading anything if any file exceeds 100 MB and warns over
50 MB.

Usage:
    # Upload (default source ~/workspace/wartime-repo, branch main)
    python3 upload_wartime.py
    python3 upload_wartime.py "Initial commit: ..."
    python3 upload_wartime.py --message "Update mockup" --source DIR

    # List what would be uploaded; no network calls
    python3 upload_wartime.py --dry-run [--source DIR]

    # Read back ref/commit/tree from GitHub and spot-check paths/sizes
    python3 upload_wartime.py --verify [--source DIR] [--full]
"""

from __future__ import annotations

import argparse
import base64
import json
import os
import hashlib
import stat
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

sys.path.insert(0, "/opt/muse/skills/custom-connector-setup/bin")
from dynamic_credentials import add_surrogate_to_request  # noqa: E402

API = "https://api.github.com"
CREDENTIAL = "custom.github"
ALLOWED_HOSTS = ["api.github.com"]
DEFAULT_SOURCE = Path.home() / "workspace" / "wartime-repo"
DEFAULT_MESSAGE = (
    "Initial commit: design docs, mockup, assets, implementation plan"
)
SEED_PATH = ".wartime-upload-seed"
SEED_MESSAGE = (
    "Initialize repository (temporary seed for Git Data API upload; "
    "replaced by the initial commit)"
)
MAX_FILE_BYTES = 100 * 1024 * 1024  # GitHub hard limit ~100 MB/file
WARN_FILE_BYTES = 50 * 1024 * 1024
TREE_BATCH = 200  # tree entries per POST, chained via base_tree


class ApiError(RuntimeError):
    def __init__(self, method: str, url: str, status: int, body: str):
        self.method = method
        self.url = url
        self.status = status
        self.body = body
        super().__init__(f"{method} {url} -> HTTP {status}: {body[:1000]}")


class _NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None  # never follow redirects on authenticated requests


class GitHub:
    """Minimal GitHub REST client over the surrogate credential."""

    def __init__(self, owner: str, repo: str):
        self.owner = owner
        self.repo = repo
        self.opener = urllib.request.build_opener(_NoRedirect)

    def request(self, method: str, path: str, payload=None,
                retries: int = 2):
        """Return (status, parsed_json_or_None, raw_body).

        Retries transient 5xx and network errors up to `retries` extra
        times with backoff. 4xx is returned/raised immediately (no
        retry), per spec. Raises ApiError for status >= 400 unless the
        caller uses request_allow().
        """
        url = API + path
        data = json.dumps(payload).encode("utf-8") if payload is not None else None
        attempt = 0
        while True:
            attempt += 1
            req = urllib.request.Request(url, data=data, method=method)
            req.add_header("Accept", "application/vnd.github+json")
            req.add_header("X-GitHub-Api-Version", "2022-11-28")
            if data is not None:
                req.add_header("Content-Type", "application/json")
            add_surrogate_to_request(req, CREDENTIAL,
                                     allowed_hosts=ALLOWED_HOSTS)
            try:
                with self.opener.open(req, timeout=120) as resp:
                    body = resp.read().decode("utf-8", "replace")
                    status = resp.status
            except urllib.error.HTTPError as e:
                body = e.read().decode("utf-8", "replace")
                status = e.code
            except (urllib.error.URLError, TimeoutError, OSError) as e:
                if attempt <= retries:
                    wait = 2 ** attempt
                    print(f"  network error ({e}); retrying in {wait}s "
                          f"(attempt {attempt}/{retries + 1})", flush=True)
                    time.sleep(wait)
                    continue
                raise
            if status >= 500 and attempt <= retries:
                wait = 2 ** attempt
                print(f"  HTTP {status} from {method} {path}; retrying "
                      f"in {wait}s (attempt {attempt}/{retries + 1})",
                      flush=True)
                time.sleep(wait)
                continue
            parsed = None
            if body.strip():
                try:
                    parsed = json.loads(body)
                except json.JSONDecodeError:
                    parsed = None
            return status, parsed, body

    def call(self, method: str, path: str, payload=None):
        """request() that raises ApiError on status >= 400."""
        status, parsed, body = self.request(method, path, payload)
        if status >= 400:
            raise ApiError(method, API + path, status, body)
        return parsed

    # -- repo-scoped paths -------------------------------------------------
    def repo_path(self, suffix: str = "") -> str:
        owner = urllib.parse.quote(self.owner, safe="")
        repo = urllib.parse.quote(self.repo, safe="")
        return f"/repos/{owner}/{repo}{suffix}"


# --------------------------------------------------------------------------
# Local tree collection
# --------------------------------------------------------------------------

def collect_files(source: Path):
    """Return (files, skipped) where files = [(rel_posix, abs_path, size,
    mode)] sorted by path. Skips .git directories anywhere in the tree
    and symlinks (reported in skipped). Empty directories are ignored
    (git cannot represent them)."""
    files = []
    skipped = []
    for root, dirs, names in os.walk(source):
        dirs[:] = sorted(d for d in dirs if d not in (".git", ".godot", "build", "__pycache__"))
        for name in sorted(names):
            path = Path(root) / name
            rel = path.relative_to(source).as_posix()
            if path.is_symlink():
                skipped.append((rel, "symlink"))
                continue
            if not path.is_file():
                skipped.append((rel, "not a regular file"))
                continue
            st = path.stat()
            mode = "100755" if (st.st_mode & stat.S_IXUSR) else "100644"
            files.append((rel, path, st.st_size, mode))
    files.sort(key=lambda f: f[0])
    return files, skipped


def check_sizes(files) -> None:
    too_big = [(r, s) for r, _p, s, _m in files if s > MAX_FILE_BYTES]
    for rel, _p, size, _m in files:
        if WARN_FILE_BYTES < size <= MAX_FILE_BYTES:
            print(f"WARNING: {rel} is {size / 1e6:.1f} MB "
                  f"(GitHub limit ~100 MB/file)")
    if too_big:
        lines = "\n".join(f"  {r}: {s / 1e6:.1f} MB" for r, s in too_big)
        raise SystemExit(
            "Aborting before any upload: file(s) exceed GitHub's "
            f"~100 MB/file limit:\n{lines}")


# --------------------------------------------------------------------------
# Remote state
# --------------------------------------------------------------------------

def get_branch_head(gh: GitHub, branch: str):
    """Return head commit SHA, or None if the branch does not exist /
    the repo is empty (404 or 409)."""
    ref = urllib.parse.quote(f"heads/{branch}", safe="/")
    status, parsed, body = gh.request(
        "GET", gh.repo_path(f"/git/ref/{ref}"))
    if status == 200:
        return parsed["object"]["sha"]
    if status in (404, 409):
        return None
    raise ApiError("GET", API + gh.repo_path(f"/git/ref/{ref}"),
                   status, body)


def repo_is_empty(gh: GitHub) -> bool:
    branches = gh.call("GET", gh.repo_path("/branches?per_page=100"))
    return len(branches) == 0


def is_seed_only_head(gh: GitHub, head_sha: str) -> bool:
    """True if head is our lone placeholder seed commit (a previous
    upload died after seeding). Such a head is safe to orphan away."""
    commit = gh.call("GET", gh.repo_path(f"/git/commits/{head_sha}"))
    if commit.get("message") != SEED_MESSAGE or commit.get("parents"):
        return False
    tree_sha = commit["tree"]["sha"]
    tree = gh.call("GET", gh.repo_path(f"/git/trees/{tree_sha}"))
    paths = [e["path"] for e in tree.get("tree", [])]
    return paths == [SEED_PATH]


def seed_empty_repo(gh: GitHub, branch: str) -> str:
    """Initialize an empty repo via the Contents API so the Git Data
    API stops returning 409. Returns the seed commit SHA."""
    print("Repo is empty: seeding via Contents API first (Git Data API "
          "returns 409 on empty repos); the seed commit will be "
          "orphaned away by a force-update to the real initial commit.")
    content = base64.b64encode(
        b"Temporary seed so the Git Data API can initialize this "
        b"repository. Replaced by the initial commit.\n").decode()
    path = urllib.parse.quote(SEED_PATH, safe="")
    result = gh.call("PUT", gh.repo_path(f"/contents/{path}"), {
        "message": SEED_MESSAGE,
        "content": content,
        "branch": branch,
    })
    return result["commit"]["sha"]


# --------------------------------------------------------------------------
# Upload
# --------------------------------------------------------------------------

def upload(gh: GitHub, branch: str, files, message: str,
           force: bool) -> dict:
    head_sha = get_branch_head(gh, branch)
    orphan = False        # create parentless commit + force/create ref
    create_ref = False    # ref does not exist yet

    if head_sha is None:
        if repo_is_empty(gh):
            seed_empty_repo(gh, branch)
            orphan = True  # ref now exists (seed); force-update it
        else:
            # Other branches exist but this one doesn't: Git Data API
            # works, just create the ref after committing.
            orphan = True
            create_ref = True
    elif is_seed_only_head(gh, head_sha):
        print("Existing head is the lone upload seed from a previous "
              "interrupted run; it will be orphaned away.")
        orphan = True

    expected_base = os.environ.get("EXPECT_BASE", "")
    if expected_base and head_sha != expected_base:
        raise SystemExit(f"Base moved: expected {expected_base}, head is {head_sha}; reconcile first")
    remote_blobs = {}
    if head_sha and not orphan:
        commit = gh.call("GET", gh.repo_path(f"/git/commits/{head_sha}"))
        tree = gh.call("GET", gh.repo_path(f"/git/trees/{commit['tree']['sha']}?recursive=1"))
        remote_blobs = {e["path"]: e["sha"] for e in tree.get("tree", []) if e["type"] == "blob"}
    total_bytes = sum(s for _r, _p, s, _m in files)
    print(f"Uploading {len(files)} files ({total_bytes} bytes) to "
          f"{gh.owner}/{gh.repo} branch {branch} ...")

    entries = []
    reused = 0
    for i, (rel, path, size, mode) in enumerate(files, 1):
        data = path.read_bytes()
        local_sha = hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()
        if remote_blobs.get(rel) == local_sha:
            entries.append({"path": rel, "mode": mode, "type": "blob", "sha": local_sha})
            reused += 1
            continue
        content = base64.b64encode(data).decode("ascii")
        blob = gh.call("POST", gh.repo_path("/git/blobs"), {
            "content": content,
            "encoding": "base64",
        })
        entries.append({"path": rel, "mode": mode, "type": "blob",
                        "sha": blob["sha"]})
        print(f"  [{i}/{len(files)}] {rel} ({size} bytes) "
              f"-> blob {blob['sha'][:12]}", flush=True)
    print(f"Reused {reused} unchanged blobs from base tree")

    # Build the tree in batches chained with base_tree so very large
    # file counts don't produce one giant request. No initial
    # base_tree: the uploaded tree replaces the branch tree exactly.
    tree_sha = None
    for start in range(0, len(entries), TREE_BATCH):
        payload = {"tree": entries[start:start + TREE_BATCH]}
        if tree_sha is not None:
            payload["base_tree"] = tree_sha
        tree = gh.call("POST", gh.repo_path("/git/trees"), payload)
        tree_sha = tree["sha"]
        print(f"  tree batch {start // TREE_BATCH + 1}: {tree_sha}")

    parents = [] if orphan else [head_sha]
    commit = gh.call("POST", gh.repo_path("/git/commits"), {
        "message": message,
        "tree": tree_sha,
        "parents": parents,
    })
    commit_sha = commit["sha"]
    print(f"  commit: {commit_sha} (parents: {parents or 'none'})")

    if create_ref:
        gh.call("POST", gh.repo_path("/git/refs"), {
            "ref": f"refs/heads/{branch}",
            "sha": commit_sha,
        })
        print(f"  created refs/heads/{branch} -> {commit_sha}")
    else:
        ref = urllib.parse.quote(f"heads/{branch}", safe="/")
        gh.call("PATCH", gh.repo_path(f"/git/refs/{ref}"), {
            "sha": commit_sha,
            "force": bool(force or orphan),
        })
        print(f"  updated refs/heads/{branch} -> {commit_sha}"
              f"{' (force)' if (force or orphan) else ''}")

    return {"files": len(files), "bytes": total_bytes,
            "tree": tree_sha, "commit": commit_sha}


# --------------------------------------------------------------------------
# Verify
# --------------------------------------------------------------------------

def verify(gh: GitHub, branch: str, source: Path, full: bool) -> int:
    head_sha = get_branch_head(gh, branch)
    if head_sha is None:
        print(f"{gh.owner}/{gh.repo}: branch {branch!r} does not exist "
              f"yet (repo empty or branch missing). Nothing to verify.")
        return 2
    commit = gh.call("GET", gh.repo_path(f"/git/commits/{head_sha}"))
    tree_sha = commit["tree"]["sha"]
    print(f"ref refs/heads/{branch}: {head_sha}")
    print(f"commit message: {commit.get('message')!r}")
    print(f"commit parents: "
          f"{[p['sha'] for p in commit.get('parents', [])] or 'none'}")
    print(f"tree: {tree_sha}")

    tree = gh.call("GET",
                   gh.repo_path(f"/git/trees/{tree_sha}?recursive=1"))
    if tree.get("truncated"):
        print("WARNING: recursive tree response was truncated by "
              "GitHub; counts below are partial.")
    blobs = {e["path"]: e for e in tree.get("tree", [])
             if e.get("type") == "blob"}
    total = sum(e.get("size", 0) for e in blobs.values())
    print(f"remote files: {len(blobs)}  remote bytes: {total}")

    # Spot-check: README-ish first, then first/last/largest paths.
    picks = []
    for candidate in ("README.md", "readme.md", "README"):
        if candidate in blobs:
            picks.append(candidate)
            break
    if blobs:
        picks.append(sorted(blobs)[0])
        picks.append(sorted(blobs)[-1])
        picks.append(max(blobs, key=lambda p: blobs[p].get("size", 0)))
    seen = set()
    for path in picks:
        if path in seen:
            continue
        seen.add(path)
        print(f"  spot-check {path}: {blobs[path].get('size')} bytes, "
              f"mode {blobs[path].get('mode')}, "
              f"blob {blobs[path]['sha'][:12]}")

    if source.is_dir():
        files, _skipped = collect_files(source)
        local = {rel: size for rel, _p, size, _m in files}
        if full:
            missing = sorted(set(local) - set(blobs))
            extra = sorted(set(blobs) - set(local))
            mismatched = sorted(
                p for p in set(local) & set(blobs)
                if local[p] != blobs[p].get("size"))
            print(f"local files: {len(local)}  "
                  f"missing remotely: {len(missing)}  "
                  f"extra remotely: {len(extra)}  "
                  f"size mismatches: {len(mismatched)}")
            for label, items in (("missing", missing), ("extra", extra),
                                 ("mismatched", mismatched)):
                for item in items[:20]:
                    print(f"  {label}: {item}")
            if missing or extra or mismatched:
                print("VERIFY FAILED: remote tree != local tree")
                return 1
            print("VERIFY OK: remote tree matches local tree "
                  "(paths and sizes)")
        else:
            bad = [p for p in seen
                   if p in local and local[p] != blobs[p].get("size")]
            if bad:
                print(f"VERIFY FAILED: size mismatch on {bad}")
                return 1
            print("VERIFY OK (spot-check; use --full to compare every "
                  "path and size against the local tree)")
    else:
        print(f"(local source {source} not present; remote-only check)")
        print("VERIFY OK (remote read-back only)")
    return 0


# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------

def main(argv=None) -> int:
    parser = argparse.ArgumentParser(
        description="Upload a local tree to GitHub via the Git Data API "
                    "(custom.github connector; no git push).")
    parser.add_argument("message_words", nargs="*",
                        help="commit message words; default is the "
                             "initial-commit message")
    parser.add_argument("--message", "-m", default=None,
                        help="commit message (overrides positional)")
    parser.add_argument("--source", type=Path, default=DEFAULT_SOURCE,
                        help=f"local tree to upload "
                             f"(default {DEFAULT_SOURCE})")
    parser.add_argument("--owner", default="TylerCollison")
    parser.add_argument("--repo", default="Wartime")
    parser.add_argument("--branch", default="main")
    parser.add_argument("--dry-run", action="store_true",
                        help="list files that would be uploaded; "
                             "no network calls")
    parser.add_argument("--verify", action="store_true",
                        help="read back ref/commit/tree from GitHub "
                             "and spot-check paths and sizes")
    parser.add_argument("--full", action="store_true",
                        help="with --verify, compare every path/size "
                             "against the local tree")
    parser.add_argument("--force", action="store_true",
                        help="force-update the branch ref even for a "
                             "non-empty repo (history rewrite)")
    args = parser.parse_args(argv)

    message = (args.message
               or " ".join(args.message_words).strip()
               or DEFAULT_MESSAGE)
    gh = GitHub(args.owner, args.repo)

    if args.verify:
        try:
            return verify(gh, args.branch, args.source, args.full)
        except ApiError as e:
            print(f"ERROR: {e}", file=sys.stderr)
            return 1

    source = args.source.expanduser()
    if not source.is_dir():
        print(f"ERROR: source directory does not exist: {source}",
              file=sys.stderr)
        return 1
    files, skipped = collect_files(source)
    for rel, why in skipped:
        print(f"SKIP {rel} ({why})")
    if not files:
        print(f"ERROR: no files found under {source}", file=sys.stderr)
        return 1
    check_sizes(files)
    total = sum(s for _r, _p, s, _m in files)

    if args.dry_run:
        print(f"DRY RUN: would upload {len(files)} files "
              f"({total} bytes) from {source} to "
              f"{args.owner}/{args.repo} branch {args.branch}")
        print(f"commit message: {message!r}")
        for rel, _p, size, mode in files:
            print(f"  {mode} {size:>10}  {rel}")
        print(f"summary: {len(files)} files, {total} bytes, "
              f"{len(skipped)} skipped")
        return 0

    try:
        result = upload(gh, args.branch, files, message, args.force)
    except ApiError as e:
        print(f"ERROR: {e}", file=sys.stderr)
        print("Upload stopped. Re-running is safe: blobs/trees are "
              "content-addressed and a lone seed commit is detected "
              "and orphaned away.", file=sys.stderr)
        return 1

    print("SUMMARY")
    print(f"  repo:   https://github.com/{args.owner}/{args.repo} "
          f"(branch {args.branch})")
    print(f"  files:  {result['files']}")
    print(f"  bytes:  {result['bytes']}")
    print(f"  tree:   {result['tree']}")
    print(f"  commit: {result['commit']}")
    print("Next: python3 upload_wartime.py --verify --full")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
