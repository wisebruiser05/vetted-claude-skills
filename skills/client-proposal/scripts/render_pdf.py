#!/usr/bin/env python3
"""Render a proposal HTML file to an A4 PDF using Playwright's Chromium.

Page size, margins and page numbers come from the HTML's own @page CSS,
so the PDF matches what Chrome's "Print to PDF" would produce.

Usage:
    python render_pdf.py proposal.html            # writes proposal.pdf
    python render_pdf.py proposal.html out.pdf

First run only:
    pip install playwright && playwright install chromium
"""
import sys
from pathlib import Path


def main() -> int:
    if len(sys.argv) not in (2, 3):
        print(__doc__.strip(), file=sys.stderr)
        return 2
    html = Path(sys.argv[1]).resolve()
    pdf = Path(sys.argv[2]).resolve() if len(sys.argv) == 3 else html.with_suffix(".pdf")
    if not html.is_file():
        print(f"Not found: {html}", file=sys.stderr)
        return 1

    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        print("Playwright is missing. Run: pip install playwright && playwright install chromium",
              file=sys.stderr)
        return 1

    with sync_playwright() as p:
        browser = p.chromium.launch()
        page = browser.new_page()
        page.goto(html.as_uri(), wait_until="networkidle")
        page.emulate_media(media="print")
        page.pdf(path=str(pdf), prefer_css_page_size=True, print_background=True)
        browser.close()

    print(pdf)
    return 0


if __name__ == "__main__":
    sys.exit(main())
