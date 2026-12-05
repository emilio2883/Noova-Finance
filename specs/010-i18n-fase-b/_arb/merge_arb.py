#!/usr/bin/env python3
"""Merge ARB fragment files into the app catalog.

Reads lib/l10n/app_es.arb and app_en.arb (JSON, order-preserving) and merges
every fragment specs/010-i18n-fase-b/_arb/*_es.json / *_en.json. New keys are
appended; an existing key is NOT overwritten (fragments must only add).
Also reports es/en key-set parity so the parity requirement is checked here too.
"""
import json, glob, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
ARB_DIR = os.path.join(ROOT, "lib", "l10n")
FRAG_DIR = os.path.join(ROOT, "specs", "010-i18n-fase-b", "_arb")

def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)

def save(path, data):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")

def merge(lang):
    arb_path = os.path.join(ARB_DIR, f"app_{lang}.arb")
    arb = load(arb_path)
    existing = set(arb.keys())
    added = 0
    dup = []
    for frag in sorted(glob.glob(os.path.join(FRAG_DIR, f"*_{lang}.json"))):
        data = load(frag)
        for k, v in data.items():
            if k in existing:
                dup.append((os.path.basename(frag), k))
                continue
            arb[k] = v
            existing.add(k)
            added += 1
    save(arb_path, arb)
    print(f"[{lang}] added {added} keys; {len(arb)} total")
    return dup, arb

def main():
    dup_es, es = merge("es")
    dup_en, en = merge("en")
    if dup_es or dup_en:
        print("DUPLICATE (already-present) fragment keys ignored:")
        for f, k in dup_es + dup_en:
            print(f"  {f}: {k}")
    # parity: ignore @@locale; @meta keys only exist in es by convention
    es_keys = {k for k in es if not k.startswith("@@")}
    en_keys = {k for k in en if not k.startswith("@@")}
    missing_en = sorted(es_keys - en_keys)
    missing_es = sorted(en_keys - es_keys)
    if missing_en:
        print(f"PARITY: {len(missing_en)} keys in es missing in en: {missing_en[:20]}")
    if missing_es:
        print(f"PARITY: {len(missing_es)} keys in en missing in es: {missing_es[:20]}")
    if not missing_en and not missing_es:
        print(f"PARITY OK: {len(es_keys)} keys in both es and en")

if __name__ == "__main__":
    main()
