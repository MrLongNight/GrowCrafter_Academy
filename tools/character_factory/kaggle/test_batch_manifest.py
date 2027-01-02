#!/usr/bin/env python3
"""Unit tests for CHAR-15H deterministic batch manifest helpers."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from batch_manifest import input_hash_cache_key, normalize_character_id, partition_character_batch  # noqa: E402


class TestBatchManifest(unittest.TestCase):
    def test_normalizes_character_id(self) -> None:
        self.assertEqual(normalize_character_id(" C07 Frau Dutt "), "c07_frau_dutt")

    def test_rejects_invalid_character_id(self) -> None:
        for value in ("", "player", "c7_short"):
            with self.subTest(value=value), self.assertRaises(ValueError):
                normalize_character_id(value)

    def test_cache_key_is_stable_and_character_scoped(self) -> None:
        digest = "a" * 64
        first = input_hash_cache_key("c01_spieler_hoodie", digest)
        self.assertEqual(first, input_hash_cache_key("C01 Spieler Hoodie", digest))
        self.assertNotEqual(first, input_hash_cache_key("c02_handwerker", digest))
        self.assertNotEqual(first, input_hash_cache_key("c01_spieler_hoodie", "b" * 64))

    def test_cache_key_rejects_non_sha256(self) -> None:
        with self.assertRaises(ValueError):
            input_hash_cache_key("c01_spieler_hoodie", "not-a-hash")

    def test_single_slot_preserves_order(self) -> None:
        batch = [{"character_id": "c01_player"}, {"character_id": "c02_npc"}]
        self.assertEqual(partition_character_batch(batch), [[
            {"character_id": "c01_player"}, {"character_id": "c02_npc"}
        ]])

    def test_dual_slots_partition_round_robin_without_loss(self) -> None:
        batch = [{"character_id": f"c{i:02d}_npc"} for i in range(1, 6)]
        slots = partition_character_batch(batch, slots=2)
        self.assertEqual([[item["character_id"] for item in slot] for slot in slots], [
            ["c01_npc", "c03_npc", "c05_npc"],
            ["c02_npc", "c04_npc"],
        ])

    def test_rejects_duplicate_ids_and_unsupported_slot_count(self) -> None:
        with self.assertRaises(ValueError):
            partition_character_batch([{"character_id": "c01_player"}, {"character_id": "c01_player"}])
        with self.assertRaises(ValueError):
            partition_character_batch([], slots=3)


if __name__ == "__main__":
    unittest.main()
