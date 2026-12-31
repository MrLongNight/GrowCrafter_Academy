import unittest

from check_catalog_integrity import validate_catalogs


def fixture():
    skill = {"tracks": [{"track_id": "T1", "stages": [
        {"stage_id": "T1_S1", "prerequisite_stage_ids": [], "units": [
            {"unit_id": "T1_E1", "unlocks_categories": ["soil_unlock_tag"]}
        ]},
        {"stage_id": "T1_S2", "prerequisite_stage_ids": ["T1_S1"], "units": []},
    ]}], "special_seminars": [{"seminar_id": "SEM_1"}]}
    grow = {"brands": [{"brand_id": "brand"}], "products": [
        {"id": "g1", "price_eur": 10, "category": "soil", "subcategory": "pots",
         "brand_id": "brand", "unlock_any_of": ["T1_E1"]}]}
    seed = {"breeders": [{"breeder_id": "breeder"}], "products": [
        {"id": "s1", "price_eur": 12, "unit_type": "seeds",
         "breeder_id": "breeder", "unlock_any_of": ["SEM_1"]}]}
    mapping = {"entries": [{"product_id": "g1", "equipment_slots": ["lamp"],
                            "max_installed": 1}],
               "slot_dependencies": [{"slot": "lamp", "requires": ["lamp"]}]}
    return skill, grow, seed, mapping


class CatalogIntegrityTest(unittest.TestCase):
    def test_accepts_consistent_catalogs(self):
        self.assertEqual(validate_catalogs(*fixture()), [])

    def test_accepts_distinct_skill_unlock_tags_and_catalog_categories(self):
        docs = fixture()
        docs[0]["tracks"][0]["stages"][0]["units"][0]["unlocks_categories"] = [
            "tents_indoor_t1", "seedshop_tier1_auto_photo"
        ]
        docs[1]["products"][0]["category"] = "tents_structures"
        self.assertEqual(validate_catalogs(*docs), [])

    def test_rejects_duplicate_product_ids(self):
        docs = fixture()
        docs[1]["products"].append(dict(docs[1]["products"][0]))
        self.assertTrue(any("duplicate growshop.products id" in e for e in validate_catalogs(*docs)))

    def test_rejects_non_positive_price_and_unknown_unlock(self):
        docs = fixture()
        docs[1]["products"][0]["price_eur"] = 0
        docs[2]["products"][0]["unlock_any_of"] = ["missing"]
        errors = validate_catalogs(*docs)
        self.assertTrue(any("price_eur must be positive" in e for e in errors))
        self.assertTrue(any("unknown unlock reference" in e for e in errors))

    def test_rejects_missing_or_orphaned_equipment_mapping(self):
        docs = fixture()
        docs[3]["entries"] = [{"product_id": "orphan", "equipment_slots": ["lamp"],
                               "max_installed": 1}]
        errors = validate_catalogs(*docs)
        self.assertTrue(any("missing growshop product g1" in e for e in errors))
        self.assertTrue(any("unknown growshop product orphan" in e for e in errors))

    def test_rejects_unknown_prerequisite_and_slot(self):
        docs = fixture()
        docs[0]["tracks"][0]["stages"][1]["prerequisite_stage_ids"] = ["missing"]
        docs[3]["slot_dependencies"][0]["requires"] = ["unknown"]
        errors = validate_catalogs(*docs)
        self.assertTrue(any("unknown prerequisite stage" in e for e in errors))
        self.assertTrue(any("required unknown slot" in e for e in errors))


if __name__ == "__main__":
    unittest.main()
