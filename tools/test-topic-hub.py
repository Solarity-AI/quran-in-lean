# /// script
# requires-python = ">=3.9"
# dependencies = ["playwright==1.66.0"]
# ///
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
"""With docs/ served over HTTP and Chrome installed:
uv run tools/test-topic-hub.py http://localhost:8000/
"""
import sys
import unittest
from urllib.parse import urlencode, urljoin

from playwright.sync_api import expect, sync_playwright


class TopicHub(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        driver = sync_playwright().start()
        cls.addClassCleanup(driver.stop)
        cls.browser = driver.chromium.launch(channel="chrome")
        cls.addClassCleanup(cls.browser.close)

    def setUp(self):
        self.page = self.browser.new_page()
        self.addCleanup(self.page.close)

    def visit(self, width, **filters):
        self.page.set_viewport_size({"width": width, "height": 900})
        self.page.goto(urljoin(BASE, "?" + urlencode(filters)), wait_until="domcontentloaded")
        self.page.locator(".topic").first.wait_for(state="attached")

    def reading(self, scholar):
        return self.page.locator("#r-women-4-34-" + scholar)

    def test_verse_comparison(self):
        for width in (1536, 2560):
            with self.subTest(width=width):
                self.visit(width, topic="women")
                # Verse 4:34 has 3 Sunni scholars and 1 each from the other traditions.
                leaders = [self.reading(name).bounding_box() for name in ("tabari", "tabatabai", "asad")]
                first = leaders[0]
                for card in leaders[1:]:
                    self.assertAlmostEqual(card["y"], first["y"], delta=1)
                    self.assertAlmostEqual(card["height"], first["height"], delta=1)
                    self.assertAlmostEqual(card["width"], first["width"], delta=1)
                self.assertLess(first["x"], leaders[1]["x"])
                self.assertLess(leaders[1]["x"], leaders[2]["x"])
                for name in ("ibn-kathir", "qurtubi"):
                    row = self.reading(name).bounding_box()
                    self.assertGreaterEqual(row["y"], first["y"] + first["height"] - 1)
                    self.assertAlmostEqual(row["x"], first["x"], delta=1)
                    self.assertAlmostEqual(row["x"] + row["width"], leaders[-1]["x"] + leaders[-1]["width"], delta=1)

    def test_single_tradition(self):
        for width in (1536, 2560):
            with self.subTest(width=width):
                self.visit(width, topic="women", trad="shia")
                card = self.reading("tabatabai")
                limits = self.page.locator("#t-women .tbody").bounding_box()
                box = card.bounding_box()
                left_gap = box["x"] - limits["x"]
                right_gap = limits["x"] + limits["width"] - (box["x"] + box["width"])
                self.assertAlmostEqual(left_gap, right_gap, delta=4)
                self.assertGreaterEqual(box["width"], min(700, limits["width"] - 64))
                self.assertEqual(self.page.locator(".reading:not(.t-shia)").count(), 0)

    def test_wide_type(self):
        self.visit(2560, topic="women")
        for selector in ("label[for=q]", "footer", ".reading .chip", ".reading .more"):
            with self.subTest(selector=selector):
                sizes = self.page.locator(selector).evaluate_all(
                    "nodes => nodes.map(node => parseFloat(getComputedStyle(node).fontSize))"
                )
                self.assertGreaterEqual(min(sizes), 14)

    def test_phone_count_and_source(self):
        self.visit(360, topic="women", trad="shia")
        data = self.page.request.get(urljoin(BASE, "topics.json")).json()
        topic = next(t for t in data["topics"] if t["id"] == "women")
        expected = [r for r in topic["readings"] if r["tradition"] in ("shia", "school:jafari")]
        total = sum(len(t["readings"]) for t in data["topics"])
        expect(self.page.locator("#count")).to_contain_text(f"{len(expected)} of {total} readings")
        self.assertEqual(self.page.locator(".reading").count(), len(expected))
        card = self.reading("tabatabai")
        card.locator("summary").click()
        source = next(r["url"] for r in expected if r["id"] == "women-4-34-tabatabai")
        expect(card.locator(f'a[href="{source}"]').first).to_be_visible()
        self.assertLessEqual(self.page.evaluate("document.documentElement.scrollWidth"), 360)

    def test_literal_search(self):
        # Punctuation and markup characters are part of the scholar's name in this fixture.
        fixture_name = "A&B <edition> (revised.)"

        def use_fixture(route):
            response = route.fetch()
            data = response.json()
            reading = next(r for t in data["topics"] for r in t["readings"] if r["id"] == "women-4-34-tabatabai")
            reading["scholar"] = fixture_name
            route.fulfill(response=response, json=data)

        self.page.route("**/topics.json", use_fixture)
        self.visit(1536, topic="women")
        self.page.locator("#q").fill("a&b <EDITION> (revised.)")
        expect(self.page.locator(".reading")).to_have_count(1)
        scholar = self.reading("tabatabai").locator(".who")
        expect(scholar).to_have_text(fixture_name)
        expect(scholar.locator("mark")).to_have_text(["A&B", "<edition>", "(revised.)"])
        expect(self.page.locator("#count")).to_contain_text("1 of ")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit("Usage: uv run tools/test-topic-hub.py <site-url>")
    BASE = sys.argv.pop(1)
    unittest.main()
