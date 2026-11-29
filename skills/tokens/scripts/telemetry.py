import sys
import json
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8")
sys.stderr.reconfigure(encoding="utf-8")

SKIP_DIRS = {
    ".git", "node_modules", "__pycache__", ".venv", "venv",
    "dist", "build", ".next", ".cache", ".tmp"
}
BINARY_EXTS = {
    ".exe", ".dll", ".so", ".dylib", ".bin", ".zip", ".rar", ".7z",
    ".tar", ".gz", ".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico",
    ".pdf", ".mp4", ".mp3", ".wav", ".woff", ".woff2", ".ttf", ".pyc",
    ".db", ".sqlite", ".pb"
}


def get_brain_dir():
    return Path.home() / ".gemini" / "antigravity" / "brain"


def estimate_tokens_from_bytes(raw_bytes: bytes) -> int:
    """Estimate LLM tokens safely across ASCII and UTF-8 multibyte text."""
    try:
        text = raw_bytes.decode("utf-8")
    except UnicodeDecodeError:
        return len(raw_bytes) // 4
    ascii_chars = sum(1 for ch in text if ord(ch) < 128)
    non_ascii_chars = len(text) - ascii_chars
    # ~4 chars/token for ASCII code/prose, ~1.5 chars/token for Thai/CJK UTF-8
    return max(1, round(ascii_chars / 4.0 + non_ascii_chars / 1.5)) if text else 0


def scan_path_tokens(target_path: str, top_n: int = 10) -> dict:
    root = Path(target_path).resolve()
    if not root.exists():
        raise ValueError(f"Path not found: {target_path}")

    files = []
    if root.is_file():
        candidates = [root]
    else:
        candidates = []
        for path in root.rglob("*"):
            if any(part in SKIP_DIRS for part in path.relative_to(root).parts):
                continue
            if path.is_file():
                candidates.append(path)

    total_bytes = 0
    total_tokens = 0
    skipped_binary = 0

    for fpath in candidates:
        if fpath.suffix.lower() in BINARY_EXTS:
            skipped_binary += 1
            continue
        try:
            raw = fpath.read_bytes()
        except OSError:
            continue
        if b"\x00" in raw[:1024]:
            skipped_binary += 1
            continue
        size = len(raw)
        est = estimate_tokens_from_bytes(raw)
        total_bytes += size
        total_tokens += est
        rel = fpath.name if root.is_file() else str(fpath.relative_to(root)).replace("\\", "/")
        files.append({"file": rel, "bytes": size, "est_tokens": est})

    files.sort(key=lambda item: item["est_tokens"], reverse=True)
    return {
        "mode": "scan",
        "target": str(root),
        "file_count": len(files),
        "skipped_binary": skipped_binary,
        "total_bytes": total_bytes,
        "estimated_tokens": total_tokens,
        "top_files": files[:top_n],
    }


def find_transcript(brain_dir, conversation_id=None):
    """Return the conversation identity and the exact transcript path to read."""
    brain_dir = brain_dir.resolve()
    if conversation_id is not None:
        if (not conversation_id or conversation_id in {".", ".."} or
                any(char in conversation_id for char in "/\\:")):
            raise ValueError("Invalid conversation ID.")
        directories = [brain_dir / conversation_id]
    elif brain_dir.is_dir():
        directories = [path for path in brain_dir.iterdir() if not path.name.startswith(".")]
    else:
        directories = []

    matches = []
    for directory in directories:
        if directory.resolve() != directory:
            continue
        for preference, relative in enumerate(("transcript.jsonl", ".system_generated/logs/transcript.jsonl")):
            candidate = directory / relative
            if candidate.is_file() and candidate.resolve().is_relative_to(directory):
                matches.append((candidate.stat().st_mtime_ns, directory.name, preference, candidate))
    if matches:
        _, name, _, path = max(matches)
        return name, path
    return None


def analyze_transcript(conversation_id, transcript):
    total_in = 0
    total_cache = 0
    total_out = 0
    steps = 0
    turns = 0
    first_step_input = None
    last_step = {}
    incomplete_tail = False
    observed = set()

    with transcript.open(encoding="utf-8") as stream:
        for number, line in enumerate(stream, 1):
            if not line.strip():
                continue
            try:
                d = json.loads(line)
            except json.JSONDecodeError as error:
                if not line.endswith("\n"):
                    incomplete_tail = True
                    break
                raise ValueError(f"Invalid JSON at line {number}.") from error
            if not isinstance(d, dict):
                raise ValueError(f"Expected an object at line {number}.")
            recorded = {}
            for field in ("input_tokens", "cache_read_tokens", "output_tokens"):
                value = d.get(field)
                if value is not None:
                    if type(value) is not int or value < 0:
                        raise ValueError(f"Invalid {field} at line {number}.")
                    recorded[field] = value
            if recorded:
                observed.update(recorded)
                last_step = recorded
            steps += 1
            if d.get("source") == "USER_EXPLICIT" and d.get("type") == "USER_INPUT":
                turns += 1
            inp = d.get("input_tokens")
            cache = d.get("cache_read_tokens")
            out = d.get("output_tokens")

            if inp is not None:
                total_in += inp
                if first_step_input is None:
                    first_step_input = inp + (cache or 0)
            if cache is not None:
                total_cache += cache
            if out is not None:
                total_out += out

    cache_pct = (total_cache / (total_in + total_cache) * 100) if (total_in + total_cache) > 0 else 0
    avg_out = (total_out / steps) if steps > 0 else 0

    return {
        "conv_id": conversation_id,
        "status": "partial" if incomplete_tail else "ok" if observed else "no_usage" if steps else "empty",
        "observed_metrics": sorted(observed),
        "last_step_observed_metrics": sorted(last_step),
        "steps": steps,
        "turns": turns,
        "base_input": first_step_input or 0,
        "fresh_input": total_in,
        "cache_read": total_cache,
        "output_tokens": total_out,
        "cache_hit_pct": round(cache_pct, 2),
        "avg_out_step": round(avg_out, 1),
        "last_step": {
            "input": last_step.get("input_tokens", 0),
            "cache": last_step.get("cache_read_tokens", 0),
            "output": last_step.get("output_tokens", 0)
        }
    }


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description="UAS Token Budget & Session Telemetry")
    parser.add_argument("--scan", type=str, default=None, help="Scan a file or directory to estimate token budget")
    parser.add_argument("--top", type=int, default=10, help="Number of top files to show in --scan mode")
    parser.add_argument("--conv", type=str, default=None, help="Conversation ID (default: latest active transcript)")
    parser.add_argument("--json", action="store_true", help="Output raw JSON")
    args = parser.parse_args()

    try:
        if args.scan is not None:
            res = scan_path_tokens(args.scan, args.top)
        else:
            selection = find_transcript(get_brain_dir(), args.conv)
            if selection is None:
                raise ValueError("Conversation transcript not found.")
            res = analyze_transcript(*selection)
    except (OSError, ValueError) as error:
        print(f"Error: {error}", file=sys.stderr)
        sys.exit(1)

    if args.json:
        print(json.dumps(res, ensure_ascii=False, indent=2))
    elif args.scan is not None:
        print(f"[Token Scan] {res['target']}")
        print(f"- Scanned files: {res['file_count']} (skipped binaries: {res['skipped_binary']})")
        print(f"- Total size:    {res['total_bytes']:,} bytes")
        print(f"- Est. tokens:   ~{res['estimated_tokens']:,} tokens")
        if res["top_files"]:
            print("- Largest files:")
            for item in res["top_files"]:
                print(f"  * {item['file']}: ~{item['est_tokens']:,} tokens ({item['bytes']:,} B)")
    else:
        print(f"[Token Telemetry: {res['conv_id'][:8]}...]")
        if res["status"] != "ok":
            print(f"- Data status: {res['status']}")
        if len(res["observed_metrics"]) < 3:
            print(f"- Recorded metrics: {', '.join(res['observed_metrics']) or 'none'}")
        print(f"- Total Steps / Turns: {res['steps']} steps | {res['turns']} user turns")
        print(f"- Base Input (Turn 1): {res['base_input']:,} tokens")
        print(f"- Fresh Input Tokens:  {res['fresh_input']:,} tokens")
        print(f"- Prompt Cache Read:   {res['cache_read']:,} tokens (Hit: {res['cache_hit_pct']}%)")
        print(f"- Output Generated:    {res['output_tokens']:,} tokens (Avg: {res['avg_out_step']}/step)")
        ls = res['last_step']
        print(f"- Latest Step Tokens:  Input={ls['input']:,} | Cache={ls['cache']:,} | Output={ls['output']:,}")
        if len(res["last_step_observed_metrics"]) < 3:
            metrics = ", ".join(res["last_step_observed_metrics"]) or "none"
            print(f"- Latest step recorded metrics: {metrics}")
