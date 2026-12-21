---
name: client-proposal
description: Write a client proposal, quote, statement of work or bid response for software, IT, agency or consulting work, or convert an RFP, meeting notes or an old proposal into one. Produces a single-file HTML proposal and an A4 PDF a client can sign, plus a short cover email. Use when the user asks for a proposal, quotation, SOW, bid, tender response or pricing document for a client.
---

# Client proposal

The goal is a proposal a busy client can read in ten minutes, trust, and sign. Short, specific and honest beats long and impressive.

## 1. Gather the inputs first

Read every source the user gives you in full (RFP, notes, emails, an old proposal). Then ask once, in a single message, for whatever is still missing:

- **Your side:** company name, logo, a one-paragraph "about us", and optional proof such as client logos, certifications or awards. Use only proof the user supplies.
- **Client side:** company name, logo, and the contact person.
- **Commercials:** price and currency, tax, payment split, validity period, timeline, warranty, support or maintenance plan.
- **Reference:** proposal number and date.

Anything still missing goes into the document as a visible **To confirm** chip (`<span class="chip confirm">To confirm</span>`). Never invent a price, date, name, statistic, certification, client or legal term. At the end, list every To confirm item back to the user.

## 2. Writing rules

- Plain English for a busy decision-maker. Lead with what the client gets, not with what they already know about their own business.
- Cut filler and stock AI phrasing: "leverage", "seamless", "robust", "cutting-edge", "end-to-end solution", "in today's fast-paced world", "we are pleased to", "state-of-the-art".
- Say each thing once. If a point is in one section, it does not come back in another.
- No cross-references ("see Section 5", "as per Annexure B"). Put the information where the reader needs it.
- Prefer short paragraphs and bullets. Use tables only for prices.
- Make inclusions and exclusions explicit. List costs the client pays to other providers (hosting, licences, SMS, app-store fees) separately from your price.
- Echo the client's own words and decisions ("as your IT team asked, data stays in your region").
- Choices that depend on the client are worded as their choice: "If you prefer to stay on Azure, we host it there."
- Name a third party only when the client needs to know who it is, and say in one clause what it does.

## 3. Structure

Use this order and drop any section that does not apply. A small job can be three pages.

1. **Cover:** title ("Proposal for [project]"), one-line subtitle, both logos, prepared for and prepared by, proposal number, date, valid-until date.
2. **Overview:** a key-facts strip (price, go-live, warranty, plus the one or two facts this client cares about most), one paragraph on what will be built, and two or three bullets on launch scope.
3. **Your requirements and our response:** numbered points grouped by the client's teams or themes. Each point has a bold label, your answer, and a chip if needed (To confirm, Optional, Included).
4. **Solution and scope:** an optional simple diagram (inline SVG), then one sub-heading per module with short bullets.
5. **Integrations and data** (if any): what you connect to, what you do not change, and each data flow with its direction and frequency.
6. **Hosting, security and other costs:** hosting, security, access, ownership, then "Costs outside our price".
7. **Milestones and timeline:** M1, M2 and so on, one line each with weeks, plus a note on assumptions (approval times, client hardware, data readiness).
8. **Commercial proposal:** price table, tax line, payment terms tied to milestones, "the price covers", "not included", optional extras with price and added time, and the maintenance plan.
9. **What we need from you:** client responsibilities, assumptions, warranty and support.
10. **About us:** the user's paragraph and proof images, used as supplied.
11. **Terms:** see below.
12. **Acceptance:** an acknowledgement line, two signature blocks (name, title, date) and an end-of-document mark.

### Terms

Use the user's standard terms if they have them. If not, draft short clauses under these headings: change requests, acceptance and testing, delays, cancellation, ownership of code and IP, confidentiality, limitation of liability, governing law. Mark every number (thresholds, percentages, notice periods, jurisdiction) as To confirm. Tell the user that the terms must be reviewed by someone qualified before the proposal is sent. You are drafting, not giving legal advice.

## 4. Build the files

1. Copy `template/proposal.html` (next to this file) and fill it in. Brand colours and the font are CSS variables at the top (`--brand`, `--accent`, `--font`). Change those rather than editing rules throughout.
2. Embed images as base64 data URIs so the HTML is a single file that works offline and attached to an email.
3. Render the PDF:

   ```bash
   pip install playwright && playwright install chromium   # first time only
   python scripts/render_pdf.py proposal.html proposal.pdf
   ```

   The template's CSS adds page numbers and keeps them off the cover. If Playwright is not available, open the HTML in Chrome or Edge, print to PDF on A4, and turn on "Background graphics".

## 5. Check before you deliver

- **Look at every page.** Render page images (for example `pdftoppm -r 50 -png proposal.pdf page`) and view them. Fix half-empty pages and headings stranded at the bottom of a page: add `class="break"` to start a section on a new page.
- **Search the text** for cross-references (`Section [0-9]`, `Annex`), the banned phrases in section 2, and leftover `[placeholders]`.
- **Check the maths.** Line items add up to the total, the payment split adds up to 100% and to the total, the valid-until date is after the issue date, and the milestones fit the promised go-live.
- **Deliver** the PDF and the HTML, one line on what is in it, and the list of To confirm items.

## 6. Cover email (only if asked)

Keep it short and polite. If the proposal sits behind a password-protected link, never put the password in the same email. Send it by another channel.

> **Subject:** [Project] – proposal
>
> Dear [Name],
>
> Thank you for the time you gave us on [date/meeting]. As discussed, please find our proposal for [project] attached. It covers:
>
> - [point]
> - [point]
> - [point]
>
> The proposal is prepared for [Client] only, so please keep it within your team.
>
> We would be glad to walk you through it in a short call. Please let us know a time that suits you.
>
> Kind regards,
> [Name]
> [Company] · [Phone] · [Email]
