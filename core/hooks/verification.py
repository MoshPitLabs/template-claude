"""Incremental, per-agent verification gate. Invoked by the two shell hooks."""
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import sys
import tempfile

BASE = Path(__file__).resolve().parents[1]
ROOT = BASE.parent


def rules():
    for path in sorted((BASE / "config").glob("verify-gate.*.conf")):
        for line in path.read_text().splitlines():
            if not line.strip() or line.lstrip().startswith("#"):
                continue
            files, tools, verifier, message, passed, rejected = line.split("\t")
            yield (re.compile(files), re.compile(tools if tools != "-" else "(?!)"),
                   verifier, message, re.compile(passed, re.M), re.compile(rejected, re.M))


def snapshot(files):
    # Compare metadata, not shell text: covers arbitrary scripts and partial failures.
    def fail(error):
        raise error

    result = hashlib.sha256()
    for folder, dirs, names in os.walk(ROOT, onerror=fail):
        dirs[:] = sorted(d for d in dirs if d != ".git")
        relative = os.path.relpath(folder, ROOT)
        for name in sorted(names):
            path = name if relative == "." else os.path.join(relative, name)
            if files.search(path):
                stat = os.lstat(ROOT / path)
                result.update(os.fsencode(path) + b"\0")
                result.update(f"{stat.st_ino}:{stat.st_size}:{stat.st_mtime_ns}:{stat.st_ctime_ns}\n".encode())
    return result.hexdigest()


def verdict(response, passed, rejected):
    if isinstance(response, str):
        try:
            response = json.loads(response)
        except ValueError:
            pass
    if isinstance(response, dict):
        if response.get("isError") or response.get("is_error") or response.get("error"):
            return False
        response = response.get("content", response.get("text"))
    if isinstance(response, list):
        response = "\n".join(part["text"] for part in response
                             if isinstance(part, dict) and isinstance(part.get("text"), str))
    return isinstance(response, str) and bool(passed.search(response)) and not rejected.search(response)


def update(event, state, rule, stopping):
    files, tools, verifier, message, passed, rejected = rule
    tool = event.get("tool_name")
    if stopping:
        if state.get("dirty") or ("baseline" in state and state["baseline"] != snapshot(files)):
            return message
        return

    if event.get("hook_event_name") == "PreToolUse":
        if tool == "Bash" and "baseline" not in state and not state.get("dirty"):
            state["baseline"] = snapshot(files)
        elif tool == verifier:
            # Missing/failed PostToolUse must not count as a passing verification.
            state.update(dirty=True, pending=snapshot(files), call=event.get("tool_use_id"))
        return

    if tool == verifier:
        pending = state.pop("pending", None)
        call = state.pop("call", None)
        ok = (pending is not None and call == event.get("tool_use_id")
              and verdict(event.get("tool_response"), passed, rejected)
              and pending == snapshot(files))
        state.clear()
        if ok:
            state["baseline"] = pending
        else:
            state["dirty"] = True
        return

    data = event.get("tool_input") or {}
    paths = []
    if tool == "apply_patch":
        paths = re.findall(r"^\*\*\* (?:Add File|Update File|Delete File|Move to): (.+)$",
                           data.get("command", ""), re.M)
    elif tool in ("Edit", "Write", "MultiEdit"):
        paths = [data["file_path"]]
    if tools.search(tool or "") or any(files.search(p) for p in paths):
        state.clear()
        state["dirty"] = True


def run(event, stopping):
    if stopping and event.get("stop_hook_active"):
        return
    active = list(rules())
    if not active:
        return
    identity = [str(BASE), event["session_id"], event.get("agent_id") or "main"]
    key = hashlib.sha256(json.dumps(identity).encode()).hexdigest()
    directory = Path(tempfile.gettempdir()) / f"team-gate-{os.getuid()}"
    directory.mkdir(mode=0o700, exist_ok=True)
    if directory.is_symlink() or directory.stat().st_uid != os.getuid() or directory.stat().st_mode & 0o077:
        raise ValueError("unsafe gate state directory")
    path = directory / key
    with (directory / (key + ".lock")).open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        records = json.loads(path.read_text()) if path.exists() else {}
        for rule in active:
            record = records.setdefault(rule[2] + ":" + rule[0].pattern, {})
            if not isinstance(record, dict):
                raise ValueError("invalid verification record")
            reason = update(event, record, rule, stopping)
            if reason:
                return reason
        if not stopping and any(records.values()):
            tmp = path.with_suffix(".tmp")
            tmp.write_text(json.dumps(records))
            tmp.replace(path)


if __name__ == "__main__":
    stopping = sys.argv[1] == "stop"
    try:
        reason = run(json.load(sys.stdin), stopping)
    except (OSError, ValueError, KeyError, TypeError, AttributeError, re.error) as error:
        reason = f"Verification status unknown: {error}. Check the gate and report missing evidence."
        if not stopping:
            print(reason, file=sys.stderr)
            sys.exit(2)
    if reason:
        print(json.dumps({"decision": "block", "reason": reason}))
