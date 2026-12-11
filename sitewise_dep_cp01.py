#!/usr/bin/env python3
"""DEP-CP01: verify/repair frozen contract checkout bytes; no Git index changes."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

BASE = 'backend/src/sitewise/customer_contracts'
MANIFEST = BASE + '/source_manifest.json'
RULES = [BASE + '/**/*.py text eol=lf', BASE + '/**/*.json text eol=lf']


def sha(data):
    return hashlib.sha256(data).hexdigest()


def git(root, *args):
    p = subprocess.run(['git', '-C', str(root), *args], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if p.returncode:
        raise RuntimeError('git ' + ' '.join(args) + ': ' + p.stderr.decode(errors='replace').strip())
    return p.stdout


def write(path, data):
    # Preserve existing permissions; replace within same filesystem.
    fd, name = tempfile.mkstemp(prefix='.dep-cp01-', dir=path.parent)
    try:
        with os.fdopen(fd, 'wb') as f:
            f.write(data)
        if path.exists():
            os.chmod(name, path.stat().st_mode)
        os.replace(name, path)
    finally:
        if os.path.exists(name):
            os.unlink(name)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--repo', default='.', help='Path to the SiteWise Git working tree')
    p.add_argument('--apply', action='store_true', help='Apply only the verified LF correction and attributes; default is dry run')
    args = p.parse_args()
    root = Path(os.fsdecode(git(Path(args.repo).resolve(), 'rev-parse', '--show-toplevel')).strip()).resolve()
    print('Repository:', root)
    print('Mode:', 'APPLY' if args.apply else 'DRY RUN')
    print('HEAD:', git(root, 'rev-parse', 'HEAD').decode().strip())
    def safe(rel):
        path = root / rel
        if path.is_symlink() or not path.resolve().is_relative_to(root):
            raise RuntimeError('Unsafe file path: ' + rel)
        return path
    def original(rel):
        head = git(root, 'show', 'HEAD:' + rel)
        index = git(root, 'show', ':' + rel)
        if head != index:
            raise RuntimeError('Staged changes in protected file: ' + rel)
        return head
    manifest = safe(MANIFEST)
    manifest_bytes = manifest.read_bytes()
    head_manifest = original(MANIFEST)
    if manifest_bytes.replace(b'\r\n', b'\n') != head_manifest:
        raise RuntimeError('Manifest has changes beyond CRLF conversion; manual review required.')
    spec = json.loads(head_manifest)
    files = spec.get('files')
    if not isinstance(files, dict) or not files:
        raise RuntimeError('Invalid or empty source manifest.')
    planned = {}
    protected = []
    for key, expected in files.items():
        if not isinstance(key, str) or not isinstance(expected, str) or not re.fullmatch('[0-9a-f]{64}', expected):
            raise RuntimeError('Invalid manifest entry.')
        parts = key.split('/')
        if any(s in ('', '.', '..') for s in parts) or '\\' in key or ':' in key or not key.endswith(('.py', '.json')):
            raise RuntimeError('Unexpected frozen source path: ' + key)
        rel = BASE + '/' + key
        path = safe(rel)
        head = original(rel)
        current = path.read_bytes()
        if sha(head) != expected or b'\r\n' in head:
            raise RuntimeError('Committed bytes do not match LF manifest: ' + rel)
        if current != head and current.replace(b'\r\n', b'\n') != head:
            raise RuntimeError('Non-line-ending local changes; refusing overwrite: ' + rel)
        print(('MATCH' if current == head else 'CRLF ONLY') + '  ' + rel + '  ' + expected)
        protected.append((rel, path, expected))
        if current != head:
            planned[path] = (current, head)
    # Manifest is not re-hashed or semantically changed; preserve its tracked LF bytes too.
    if manifest_bytes != head_manifest:
        planned[manifest] = (manifest_bytes, head_manifest)
    attr = safe('.gitattributes')
    old = attr.read_bytes() if attr.exists() else None
    existing = (old or b'').decode('utf-8')
    if any(marker in existing for marker in ('<<<<<<<', '=======', '>>>>>>>')):
        raise RuntimeError('Unresolved .gitattributes conflict.')
    missing = [rule for rule in RULES if rule not in existing.splitlines()]
    if missing:
        prefix = old or b''
        if prefix and not prefix.endswith(b'\n'):
            prefix += b'\n'
        new = prefix + b'\n# SiteWise frozen questionnaire contract bytes\n' + ('\n'.join(missing) + '\n').encode()
        planned[attr] = (old, new)
    print('Planned writes:', len(planned))
    for path in planned:
        print(' ', path.relative_to(root))
    if not args.apply:
        print('Dry run only. No files or Git index changed. Use --apply to perform the scoped repair.')
        return
    completed = []
    try:
        for path, (before, after) in planned.items():
            current = path.read_bytes() if path.exists() else None
            if current != before:
                raise RuntimeError('Concurrent change detected: ' + str(path))
            write(path, after)
            completed.append(path)
        for rel, path, expected in protected:
            if sha(path.read_bytes()) != expected:
                raise RuntimeError('Post-repair hash mismatch: ' + rel)
            attrs = git(root, 'check-attr', 'text', 'eol', '--', rel).decode().splitlines()
            if not any(line.endswith(': text: set') for line in attrs) or not any(line.endswith(': eol: lf') for line in attrs):
                raise RuntimeError('Effective Git attributes overridden: ' + rel + ' ' + str(attrs))
        print('PASS: all frozen-source SHA-256 hashes and effective LF attributes verified.')
        print('No commit, staging, push, database operation or publication performed.')
        print('Next: restart backend if needed, then verify the real Stage 5 seven-row response.')
    except Exception:
        for path in reversed(completed):
            before, after = planned[path]
            if path.read_bytes() != after:
                print('ROLLBACK SKIPPED: concurrent edit at', path, file=sys.stderr)
                continue
            if before is None:
                path.unlink()
            else:
                write(path, before)
        raise


if __name__ == '__main__':
    try:
        main()
    except (RuntimeError, OSError, ValueError, subprocess.SubprocessError) as exc:
        print('REFUSED:', exc, file=sys.stderr)
        sys.exit(1)
