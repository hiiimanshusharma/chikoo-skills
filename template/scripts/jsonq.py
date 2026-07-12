#!/usr/bin/env python3
"""Tiny JSON helper for the hook scripts. Replaces the handful of `jq`
filters the repo actually uses so the hooks work on systems without jq.

Usage examples:
  echo "$J" | jsonq.py get tool_input.file_path
  echo "$J" | jsonq.py get tool_input.command --default ""
  jsonq.py file-get .tdd-session.json issue
  jsonq.py write-obj .tdd-session.json issue=27 branch=feature/x activated_at=2026-01-01
  echo "$J" | jsonq.py len statusCheckRollup
  echo "$J" | jsonq.py count statusCheckRollup conclusion=FAILURE
  echo "$J" | jsonq.py count-ne statusCheckRollup status=COMPLETED
  echo "$J" | jsonq.py print-where statusCheckRollup conclusion=FAILURE "  - {name}"
"""
import json
import sys


def _dig(d, path):
    cur = d
    for part in path.split(".") if path else []:
        if not isinstance(cur, dict):
            return None
        cur = cur.get(part)
        if cur is None:
            return None
    return cur


def _array_at(d, path):
    v = _dig(d, path)
    return v if isinstance(v, list) else []


def _split_kv(token):
    k, _, v = token.partition("=")
    return k, v


def main(argv):
    if len(argv) < 2:
        sys.exit("usage: jsonq.py <get|file-get|write-obj|len|count|count-ne|print-where> ...")
    cmd = argv[1]

    if cmd == "get":
        if len(argv) < 3:
            sys.exit("usage: jsonq.py get <dotted.path> [--default DEFAULT]")
        path = argv[2]
        default = ""
        if "--default" in argv[3:]:
            i = argv.index("--default")
            default = argv[i + 1]
        try:
            d = json.load(sys.stdin)
        except json.JSONDecodeError:
            print(default)
            return
        v = _dig(d, path)
        print(default if v is None else v)
        return

    if cmd == "file-get":
        if len(argv) < 4:
            sys.exit("usage: jsonq.py file-get <file> <dotted.path>")
        try:
            with open(argv[2]) as f:
                d = json.load(f)
        except (OSError, json.JSONDecodeError):
            print("")
            return
        v = _dig(d, argv[3])
        print("" if v is None else v)
        return

    if cmd == "write-obj":
        if len(argv) < 3:
            sys.exit("usage: jsonq.py write-obj <file> key=value ...")
        out = {}
        for token in argv[3:]:
            k, v = _split_kv(token)
            out[k] = v
        with open(argv[2], "w") as f:
            json.dump(out, f)
        return

    if cmd == "len":
        if len(argv) < 3:
            sys.exit("usage: jsonq.py len <dotted.path>")
        d = json.load(sys.stdin)
        print(len(_array_at(d, argv[2])))
        return

    if cmd in ("count", "count-ne"):
        if len(argv) < 4:
            sys.exit(f"usage: jsonq.py {cmd} <dotted.path> field=value")
        d = json.load(sys.stdin)
        k, v = _split_kv(argv[3])
        items = _array_at(d, argv[2])
        if cmd == "count":
            print(sum(1 for it in items if isinstance(it, dict) and it.get(k) == v))
        else:
            print(sum(1 for it in items if isinstance(it, dict) and it.get(k) != v))
        return

    if cmd == "print-where":
        if len(argv) < 5:
            sys.exit("usage: jsonq.py print-where <dotted.path> field=value <format>")
        d = json.load(sys.stdin)
        k, v = _split_kv(argv[3])
        fmt = argv[4]
        for it in _array_at(d, argv[2]):
            if isinstance(it, dict) and it.get(k) == v:
                try:
                    print(fmt.format(**it))
                except KeyError:
                    print(fmt)
        return

    sys.exit(f"unknown command: {cmd}")


if __name__ == "__main__":
    main(sys.argv)
