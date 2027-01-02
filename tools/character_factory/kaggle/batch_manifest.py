#!/usr/bin/env python3
"""Deterministic batch planning helpers for the CHAR-15H Kaggle pipeline."""

from __future__ import annotations

import hashlib
import re
from collections.abc import Iterable, Mapping
from typing import Any


def normalize_character_id(value: str) -> str:
    """Normalize a character identifier to the repository's cNN_slug form."""
    slug = re.sub(r"[^a-z0-9]+", "_", str(value or "").strip().lower()).strip("_")
    if not slug:
        raise ValueError("character_id must not be empty")
    if not re.match(r"^c\d{2,}_", slug):
        raise ValueError(f"invalid character_id: {value!r}")
    return slug


def input_hash_cache_key(character_id: str, input_sha256: str) -> str:
    """Return a stable cache key scoped to both character and input bytes."""
    char_id = normalize_character_id(character_id)
    digest = str(input_sha256 or "").strip().lower()
    if not re.fullmatch(r"[0-9a-f]{64}", digest):
        raise ValueError("input_sha256 must be a 64-character hexadecimal SHA-256 digest")
    payload = f"{char_id}:{digest}".encode("utf-8")
    return hashlib.sha256(payload).hexdigest()


def partition_character_batch(
    characters: Iterable[Mapping[str, Any]], *, slots: int = 1
) -> list[list[dict[str, Any]]]:
    """Partition a batch deterministically across one or two independent GPU slots."""
    if slots not in (1, 2):
        raise ValueError("slots must be 1 or 2")
    normalized: list[dict[str, Any]] = []
    seen: set[str] = set()
    for item in characters:
        if not isinstance(item, Mapping):
            raise ValueError("each batch entry must be a mapping")
        entry = dict(item)
        char_id = normalize_character_id(str(entry.get("character_id", "")))
        if char_id in seen:
            raise ValueError(f"duplicate character_id: {char_id}")
        seen.add(char_id)
        entry["character_id"] = char_id
        normalized.append(entry)

    partitions: list[list[dict[str, Any]]] = [[] for _ in range(slots)]
    for index, entry in enumerate(normalized):
        partitions[index % slots].append(entry)
    return partitions
