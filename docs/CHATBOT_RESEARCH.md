# Advocato Legal Chatbot — Data Source & Architecture Research

**Date:** 2026-07-23
**Method:** Every source below was fetched live on this date unless explicitly marked *unverified*. URLs cited inline. LLM pricing figures come from the Anthropic API reference (cached 2026-06-04).

---

## 1. Executive Summary

**Yes, use case B (Pakistani authorities retrieval) is buildable from free sources — with one honest caveat about citation format.**

- **Raw judgments are freely and legally available.** Every superior court of Pakistan (Supreme Court, all five High Courts, Federal Shariat Court) publishes judgments as free PDFs on its own website, several with structured/predictable URLs that make bulk collection straightforward (LHC is the standout: `https://sys.lhc.gov.pk/appjudgments/2026LHC4800.pdf`-style sequential URLs, 2010–present).
- **It is legal.** Section 57(1)(q)(ii) of Pakistan's Copyright Ordinance 1962 explicitly makes reproduction/publication of "any judgment or order of a Court, tribunal or other judicial authority" a non-infringement unless the court itself prohibits it (verified full text at [WIPO Lex](https://www.wipo.int/wipolex/en/text/129350)). Statutes published in the official Gazette are covered by the parallel clause 57(1)(q)(i).
- **The gap vs pakistanlawsite is editorial, not raw data.** Pakistanlawsite's value-add is PLD Publishers' law reports (PLD, SCMR, CLC, YLR, PCrLJ…): headnotes, editorial summaries, and the page-citation system lawyers cite in court. Those headnotes ARE copyrighted original works. Free sources give you full judgment text plus court-issued neutral citations (`2026 LHC 4800`, `2026 SHC KHI 1457`) and "Approved for Reporting" flags — but not `PLD 2020 SC 1`-style reporter citations for most documents.
- **It has been done.** Indian Kanoon proved the model in India (1.4M+ free documents scraped from public court sites, built part-time by one PhD student — [Wikipedia](https://en.wikipedia.org/wiki/Indian_Kanoon), [VoxPopuLII](https://blog.law.cornell.edu/voxpop/2011/04/22/indian-kanoon-the-genesis-and-the-legal-thirst/)). In Pakistan, at least four startups already sell AI legal research built on this data — [Pakistan LawBot](https://pakistanlawbot.com/) (Rs 1,000–3,000/month, claims full PLD/SCMR/HC index with "real & clickable" citations), [LawGPT.pk](https://lawgpt.pk/), [Wakeel AI](https://www.wakeel.ai/), [QanoonMate](https://www.qanoonmate.com/). This validates both feasibility and market demand — and means Advocato's differentiator should be integration with the lawyer's own case data (use case A + B combined), which competitors don't have.

**Recommended path:** (1) Ship use case A first (own-case Q&A via cloud LLM over local Drift data — days of work, no corpus needed). (2) Build the corpus in priority order: Supreme Court → LHC → SHC caselaw portal → IHC → statutes from pakistancode.gov.pk → remaining HCs. (3) Serve retrieval from a small backend API (hybrid BM25 + embeddings, ~$20–50/month VPS), with the Flutter app calling it. Total corpus is realistically 100k–300k judgments; one-off embedding cost is tens of dollars, per-query LLM cost well under $0.01 on Claude Haiku.

---

## 2. Use Case A — Chatbot Over the Lawyer's Own Case Data

**Difficulty: low. No external corpus required.**

Advocato is offline-first (Drift/SQLite, no backend). The lawyer's cases, hearings, documents metadata, and deadlines already live on-device in structured form. That means:

### Recommended architecture (pragmatic path)

1. **Structured context injection, not RAG.** A lawyer's own dataset is small (hundreds of cases, thousands of hearings). For most questions ("what's coming up next week?", "summarize the history of case X", "which cases cite the Qanun-e-Shahadat issue?"), you don't need vector search — you need SQL. Give the LLM either:
   - **Pre-assembled context**: run Drift queries client-side, serialize the relevant case/hearings/documents rows to compact JSON/markdown, put them in the prompt; or
   - **Tool use**: expose 3–5 read-only tools (`search_cases`, `get_case_detail`, `get_upcoming_hearings`, `search_documents`) and let the model call them. The Anthropic Messages API tool-use loop is well suited; the app executes tools locally against Drift and returns results.
2. **Cloud LLM call with an API key** is the pragmatic path despite offline-first design: the chat feature simply requires connectivity (degrade gracefully offline). Claude Haiku 4.5 is $1/$5 per MTok input/output; a typical own-case query (~3k tokens context in, ~500 out) costs well under one US cent. Use prompt caching on the static system prompt (cache reads bill at ~0.1x).
3. **Privacy note:** client case data leaves the device on each query. This must be disclosed in-app; consider a per-chat consent toggle, and strip client CNIC/contact fields from injected context by default.

### On-device options (noted, not recommended for v1)

- Small local models via `llama.cpp`/MediaPipe/Gemma-class runtimes can run on flagship phones, but quality on legal reasoning and Urdu-adjacent named entities is poor relative to frontier models, and APK size/thermals are real costs. Revisit if privacy demands it.
- A middle path: on-device retrieval (SQLite FTS5 over the lawyer's data — Drift already exposes FTS5) + cloud LLM for generation, so only the retrieved snippets leave the device rather than whole tables.

---

## 3. Use Case B — Verified Free Data Sources for Pakistani Authorities

### 3.1 Source table — courts (case law)

| # | Source | URL | Contents / coverage | Format | Full-text search | Bulk feasibility | Free? |
|---|--------|-----|--------------------|--------|-----------------|------------------|-------|
| 1 | **Supreme Court of Pakistan** | https://www.supremecourt.gov.pk/judgement-search/ ; latest 25 at https://www.supremecourt.gov.pk/latest-judgements/ | SC judgments; PDFs by case no. Kaggle mirror covers judgments to May 2025 | PDF (`/downloads_judgements/c.p._1418_2023.pdf` pattern — real example URL seen in search index) | Search form by case/party (per Oxford guide) | **Good** — flat `/downloads_judgements/` directory of PDFs; also an official mobile app with judgment search ([Play Store](https://play.google.com/store/apps/details?id=pk.gov.supremecourt)) | Yes |
| 2 | **Lahore High Court** | https://lhc.gov.pk/ → https://data.lhc.gov.pk/reported_judgments/judgments_approved_for_reporting | "Judgments approved for reporting" + Green Bench orders; year filter **2010–2026**; each entry has case no/title, judge, tag-line (mini-headnote!), upload date | PDF at `https://sys.lhc.gov.pk/appjudgments/{YEAR}LHC{NUMBER}.pdf` (e.g. `2026LHC4800.pdf`) | Filter by judge, dates, case no, title, citation/tag line | **Excellent** — sequential numeric URLs, trivially enumerable; ~4,800 numbered by mid-2026 implies thousands/yr (estimate) | Yes |
| 3 | **Sindh High Court caselaw portal** | https://caselaw.shc.gov.pk/caselaw/public/home | SHC judgments/orders "Approved For Reporting", all benches (Karachi, Sukkur, Hyderabad, Larkana, Mirpur Khas); neutral citations like `2026 SHC KHI 1457`. Portal states it holds *important* judgments, not every disposal | Downloads via `download-file.php?doc=<encoded>` | Yes — public advance search + keyword/statute/ordinance search, no login needed (login exists for extra features) | **Moderate** — listing pages are public and paginated; download links are encoded but scrapeable | Yes |
| 4 | **Islamabad High Court (MIS portal)** | https://mis.ihc.gov.pk/ (search: `/frmSrchOrdr.aspx`, judgments: `/frmJgmnt.aspx?jgs=1`) | "Reported and significant judgements"; case-law system advertises "Laws, judgments & orders, Citations by using powerful search engine" | PDF at `https://mis.ihc.gov.pk/attachments/judgements/{id}/1/{filename}.pdf` (filenames include "(Approved_For_Reporting)") | Yes | **Good** — numeric attachment IDs | Yes |
| 5 | **Peshawar High Court** | https://peshawarhighcourt.gov.pk/PHCCMS/reportedJudgments.php (plus legacy pages under `/app/site/47/...`) | Reported judgments; filters: year **2010–2026**, ~60 judges, category (Criminal/Civil/Revenue/Constitutional/Service/Corporate) | PDF (behind filter UI; our fetch returned the empty search template, so per-file URL pattern unverified) | Filtered search | **Moderate** — needs form-driven scraping | Yes |
| 6 | **Balochistan High Court** | https://bhc.gov.pk/ → https://portal.bhc.gov.pk/judgments and https://bhc.gov.pk/resources/judgments | Judgments portal + curated "significant judgments" | Not inspected in detail (portal is JS app) — *partially unverified* | Portal search | Unknown — smallest volume court anyway | Yes |
| 7 | **Federal Shariat Court** | https://www.federalshariatcourt.gov.pk/ → reported judgments at `/judnew1.html`, leading judgments at `/en/leading-judgements/` | FSC reported + leading judgments; searchable by case no, party, judge; also research notes | Downloadable documents (format not stated on index) | Yes | Moderate | Yes |
| 8 | **CommonLII Pakistan** | http://www.commonlii.org/pk/cases/PKSC/ | Supreme Court of Pakistan judgments **from 2002 onward** in clean HTML (per [Oxford Bodleian LibGuide](https://libguides.bodleian.ox.ac.uk/lawecases/pak), verified) | HTML | Yes (AustLII-style search) | **Poor for scraping** — commonlii.org returned HTTP 403 to our automated fetches (AustLII family actively blocks bots). Fine as a human cross-reference; do not build the pipeline on it | Yes (browser) |
| 9 | **Punjab district judiciary** | https://dsj.punjab.gov.pk/ (+ mobile app) | Case status/search for all 43 Punjab districts; Rawalpindi sessions fully digitized ([Tribune](https://tribune.com.pk/story/2531796/rawalpindi-district-judiciary-goes-online)) | Case metadata, not systematic full-text judgments | Case search | Low value for an authorities corpus (district judgments are rarely cited as precedent) | Yes |

**Notes on access:** `scp.gov.pk`, `www.supremecourt.gov.pk`, and `commonlii.org` all returned HTTP 403 to our non-browser fetcher while being confirmed live via search indexes and the Oxford guide — expect bot protection (Cloudflare-style) on the SC site; a scraper will need browser-like headers and polite rate limits. All court sites verified live 2026-07-23 except where marked.

### 3.2 Source table — statutes

| Source | URL | Contents | Format | Notes |
|--------|-----|----------|--------|-------|
| **Pakistan Code** (Ministry of Law & Justice) | https://pakistancode.gov.pk/ | **All federal statutes 1850–2026**, categorized (Criminal 69, Civil 147, Family, Labour, Banking…); Constitution, PPC, CrPC, CPC | HTML + PDF, advanced search, mobile apps | Disclaimer: "for information purposes only… refer to the original Gazette." No bulk download, but per-law pages are enumerable. **This is the backbone statute source.** |
| **Punjab Laws** (Provincial Assembly) | http://punjablaws.gov.pk/ | Punjab provincial laws; search by year/title/keyword/subject | HTML/PDF | "All rights Reserved by Provincial Assembly of the Punjab" notice — but statutes are Gazette-published government works (see 3.3) |
| **KP Code** | http://kpcode.kp.gov.pk/ | KP provincial laws, **English + Urdu**, alphabetical/departmental/chronological browse + advanced search | HTML/PDF | "© Law & Parliamentary Affairs Department, Govt of KP"; "only for informational purposes" |
| **Sindh Laws** | https://sindhlaws.gov.pk/ | Sindh Code in **English, Urdu, and Sindhi**; Gazette acts/ordinances/bills | HTML/PDF | Verified live |
| **Balochistan Code** | http://balochistancode.gob.pk/ | Balochistan acts, ordinances, rules, bye-laws, Gazette notifications; English/Urdu | PDF viewer | Verified live |

### 3.3 Legal position — can you copy this? (verified)

Full text verified at [WIPO Lex — Copyright Ordinance, 1962 (XXXIV of 1962)](https://www.wipo.int/wipolex/en/text/129350):

- **Section 57(1)(q)** — the following is *not* an infringement of copyright: "the reproduction or publication of — (i) any matter which has been published in any official Gazette, or the report of any committee … unless the reproduction or publication of such matter or report is prohibited by the Government; **(ii) any judgment or order of a Court, tribunal or other judicial authority, unless the reproduction or publication of such judgment or order is prohibited by the Court, tribunal or other judicial authority**."
- **Section 2(m)** — "Government work" includes works made or published by or under the direction or control of "any Court, tribunal or other judicial or legislative authority in Pakistan".
- **Section 13(d)** — Government is first owner of copyright in Government works; **Section 22** — Government-work copyright lasts 50 years from publication.

**Practical reading:** the judgments and statutes themselves are free to reproduce (statutes reach the public via the official Gazette, squarely within 57(1)(q)(i)). What is **not** free: PLD Publishers' **headnotes, editorial summaries, selection and arrangement** in PLD/SCMR/CLC/YLR etc. — those are original literary works owned by the publisher. Do **not** scrape pakistanlawsite or reproduce reporter headnotes. Citation *references* themselves (e.g. the string "PLD 2020 SC 1") are facts and not copyrightable, so mapping neutral citations to reporter citations where courts publish them (some judgment PDFs and the "approved for reporting" metadata include them) is fine. Site-level "all rights reserved" footers on government portals cannot override the statutory exception for the underlying government works, though scraping should still respect robots.txt and rate limits as a matter of good citizenship (and CommonLII's active bot-blocking should be respected).

### 3.4 Existing datasets (head start)

| Dataset | URL | Contents | License |
|---------|-----|----------|---------|
| HuggingFace `Ibtehaj10/supreme-court-of-pak-judgments` | https://huggingface.co/datasets/Ibtehaj10/supreme-court-of-pak-judgments | 1,414 rows / 25.1 MB: judgment `text`, `case_details`, precomputed `embeddings` (mxbai-embed-large-v1), `citation_number`. Small but a ready-made prototype corpus | MIT |
| Kaggle "Supreme Court of Pakistan Judgments Dataset" (ammarshafiq) | https://www.kaggle.com/datasets/ammarshafiq/supreme-court-of-pakistan-judgments-dataset | SC judgments scraped up to **May 2025** (per search snippet; page is JS-gated — *details unverified*) | unverified |
| Punjab Judicial Academy "Case Law with Propositions" | https://pja.gov.pk/caselawprop | Curated case law organized by legal proposition — potentially valuable topic labels. Site presented a TLS-certificate error to our fetcher — *unverified* | — |
| Law & Justice Commission of Pakistan publications | http://ljcp.gov.pk/nljcp/home/publication | Law reports/reform publications — *found via search, not fetched; unverified* | — |
| Federal Judicial Academy | https://fja.gov.pk/ | Returned HTTP 403 to fetcher — *unverified* | — |

### 3.5 Gap analysis vs pakistanlawsite (candid)

[Pakistanlawsite](https://www.pakistanlawsite.com/) (verified): subscription Rs 9,000/quarter or Rs 36,000/year + Rs 2,000 registration (USD 700/yr international); carries PLD Publishers' full reporter line — PLD, SCMR, CLC, PCrLJ, PTD, PLC, CLD, YLR, GBLR — plus statutes and 1,200+ essays. Also in the paid space: [Pak Legal Database](https://www.paklegaldatabase.com/) (claims 350,000+ judgments, 7-day trial) and [EastLaw](https://eastlaw.pk/) (freemium digital library; site is a JS app — feature details unverified).

| Capability | Pakistanlawsite | Free-source corpus | Mitigation |
|------------|----------------|--------------------|-----------|
| Full judgment text | Yes | **Yes** (courts' own PDFs) | — |
| Reporter citations (PLD/SCMR/…) | Yes, canonical | Only where printed inside judgment PDFs or metadata | Extract citation strings from PDF text via regex (`PLD \d{4} SC \d+`, `\d{4} SCMR \d+`, `\d{4} CLC \d+`, etc.) — judgments *cite* thousands of reporter citations internally, which builds most of the citation graph even without owning the reporters |
| Headnotes / editorial summaries | Yes (copyrighted) | No | Generate our own AI summaries/propositions per judgment (legally clean, and a batch-LLM job); clearly label as AI-generated |
| Historical depth (pre-2000s) | Deep (reporters go back decades) | Weak — court sites mostly start ~2002 (CommonLII SC) / ~2010 (LHC, PHC) | Accept the gap for v1; landmark old cases are quoted at length inside modern judgments anyway; consider licensed content later |
| "Approved for reporting" signal | Implicit (it's the reporter) | **Yes** — LHC/SHC/IHC explicitly flag it | Use as a quality/precedential-weight boost in ranking |
| Coverage completeness | Editorial selection | LHC ~complete since 2010; SHC "important judgments" only; SC good recent coverage | Prioritize breadth on SC + LHC first |

**Bottom line:** you can match pakistanlawsite on *finding relevant recent authority* (arguably beat it, with semantic search), but not on canonical reporter pagination or pre-2000 depth. Practicing lawyers ultimately cite reporter citations in court — so the product framing should be "find the authority + verify in your reporter," not "replacement for PLD."

---

## 4. Recommended Corpus-Building Plan & RAG Architecture

### 4.1 Corpus plan (priority order, rough effort)

| Phase | Source | Est. docs | Effort | Why first |
|-------|--------|-----------|--------|-----------|
| 0 | HuggingFace SC dataset (1,414 judgments + embeddings) | 1.4k | Hours | Prototype end-to-end pipeline immediately |
| 1 | Supreme Court (`/downloads_judgements/` PDFs + Kaggle mirror) | ~10–20k *(estimate)* | 1–2 wks (incl. bot-protection handling) | Highest precedential value; binding on all courts |
| 2 | LHC reported judgments (`sys.lhc.gov.pk/appjudgments/{Y}LHC{N}.pdf`, 2010–2026) | ~50–100k *(estimate from sequential numbering ~4.8k by Jul 2026)* | 1 wk — easiest bulk source | Largest HC; sequential URLs; tag-lines = free mini-headnotes |
| 3 | SHC caselaw portal (public listings) | ~10–30k *(estimate)* | 1–2 wks | Neutral citations + approved-for-reporting flags |
| 4 | IHC MIS attachments | ~10k+ *(estimate)* | 1 wk | Structured attachment IDs |
| 5 | pakistancode.gov.pk + 4 provincial codes (statutes) | ~2–3k statutes | 1 wk | Statutes are the other half of "authorities"; section-level chunking |
| 6 | PHC (form-driven), BHC portal, FSC | ~10–20k *(estimate)* | 2 wks | Completeness |

All doc counts are **estimates** — none of the sites publish totals; treat them as order-of-magnitude. Realistic total: **100k–300k judgments + ~3k statutes**, essentially all in **English** (superior-court judgments are written in English; Urdu is used in some lower-court and FSC materials, and the SC ordered official-language adoption of Urdu in 2015 — [Dawn](https://www.dawn.com/news/1205686) — but English remains the language of reported judgments). Choose a multilingual embedding model anyway so Urdu queries ("قبضہ", party names) still match.

**Pipeline per document:** PDF → text (most court PDFs are digital text, not scans; OCR fallback for old ones) → metadata extraction (court, bench, case no, judge, date, approved-for-reporting flag) → citation extraction (regex over PLD/SCMR/CLC/MLD/YLR/PLJ/PCrLJ/PTD + neutral formats) → section-aware chunking → embed + index. Re-crawl deltas weekly (all portals sort by upload date).

### 4.2 RAG architecture sketch

Research on legal retrieval (verified sources: [hybrid BM25+dense benchmarking](https://www.chitika.com/hybrid-retrieval-rag/), [section-weighted hybrid legal case retrieval, arXiv 2606.03138](https://arxiv.org/pdf/2606.03138), [rhetorical-role segmentation, arXiv 2508.00679](https://arxiv.org/pdf/2508.00679), [AQgR Indian case law RAG, arXiv 2508.04710](https://arxiv.org/pdf/2508.04710)) consistently shows: **hybrid lexical+semantic retrieval beats either alone by 10–30%**, and **structure-aware chunking of judgments (facts / issues / reasoning / holding) beats fixed-token chunking**.

```
Flutter app ──HTTPS──> Small backend API (FastAPI/Go, $20–50/mo VPS)
                         ├── BM25 index  (Tantivy / SQLite FTS5 / Meilisearch)
                         ├── Vector index (Qdrant or pgvector; ~2–3M chunks)
                         ├── Fusion: Reciprocal Rank Fusion → cross-encoder rerank (top 50→10)
                         ├── Boosts: citation-graph in-degree (PageRank-lite),
                         │           court level (SC > HC), approved-for-reporting, recency
                         └── LLM call (Claude Haiku 4.5 / Sonnet 4.6) with retrieved
                             chunks + STRICT grounded-citation prompt
```

- **Chunking:** ~400–500 tokens, aligned to paragraph numbers (Pakistani judgments are paragraph-numbered — perfect for pinpoint cites). Store `judgment_id, para_range, court, year, citation strings`.
- **Embeddings:** Anthropic offers **no embeddings endpoint** — use an open-source model (bge-m3 or multilingual-e5-large; both handle English+Urdu) self-hosted, or a third-party embedding API. One-off cost for ~150k judgments (~1–1.5B tokens → ~2.5–3M chunks): a few days on a rented GPU or roughly **$20–200 via API** depending on provider *(estimate)*. Storage: ~3M × 1024-dim vectors ≈ 6 GB fp16 — fits the same VPS.
- **Citation graph:** extracted citations give edges judgment→judgment. In-degree is a strong authority prior (this is Indian Kanoon's core trick — it "categorizes how cited cases are viewed by courts").
- **LLM cost per query** (Anthropic pricing, cached 2026-06-04: Haiku 4.5 $1/$5 per MTok; Sonnet 4.6 $3/$15): ~6k tokens in (system + 10 chunks) + ~800 out ⇒ **~$0.01 on Haiku, ~$0.03 on Sonnet**. Prompt-cache the static system prompt (cache reads ~0.1x). Use the Batches API (50% off) for offline enrichment jobs (per-judgment AI headnotes, proposition tagging).
- **Monthly ballpark at 1,000 active lawyers × 30 queries:** ~$300–900 LLM + $20–50 infra. Charge Rs 1,000–2,000/month (competitor-validated price point) and unit economics work.
- **On-device is not viable for use case B** — the corpus index alone is GBs; a backend API is required. This is the first genuine backend for Advocato, so keep it stateless + read-only initially (no user data server-side except queries).

---

## 5. Risks & Disclaimers

1. **Hallucinated citations are the catastrophic failure mode.** Lawyers worldwide have been sanctioned for filing AI-invented citations; a Pakistani judge's use of GPT-4 in a judgment already sparked national debate ([IBA](https://www.ibanet.org/AI-in-Pakistani-courts-of-law)). **Mandate: retrieval-grounded citations only.** The generation prompt must (a) forbid citing anything not present in retrieved chunks, (b) require verbatim quotes with paragraph numbers, (c) attach the source PDF link for every authority so the lawyer verifies in one tap. Post-process the answer: regex-extract every citation string and reject/flag any that doesn't match a retrieved document ID. Pakistan LawBot markets exactly this ("Every citation is real & clickable") — it is table stakes.
2. **Not legal advice.** Ship a persistent disclaimer: AI research assistant, output must be independently verified, no advocate–client relationship with the tool.
3. **Coverage honesty.** Show corpus coverage in-product ("SC 2002–present, LHC 2010–present…"). A silent gap (e.g., pre-2010 LHC) that causes a missed controlling authority is worse than an acknowledged one.
4. **Copyright hygiene.** Never ingest pakistanlawsite/PLD headnotes; keep an auditable source-URL provenance field on every document. Respect CommonLII's bot-blocking (don't scrape it).
5. **Scraper fragility & bot protection.** Government sites reorganize without notice and SC/some portals 403 non-browser agents. Keep raw PDFs archived (S3/Backblaze, ~200 GB *(estimate)*) so a site change never loses the corpus; crawl politely (rate-limited, off-peak).
6. **Privacy (use case A):** own-case chat sends client data to a cloud LLM — disclose, get consent, minimize fields sent. Anthropic API data-retention settings should be reviewed for the production org.
7. **Urdu queries:** corpus is English; lawyers may query in Urdu/Roman Urdu. Multilingual embeddings + an LLM that reads Urdu handle this adequately, but test explicitly.

---

## Appendix A — Competitive landscape (verified 2026-07-23)

| Product | URL | Model | Notes |
|---------|-----|-------|-------|
| Pakistan LawBot | https://pakistanlawbot.com/ | Rs 1,000 (Standard) / Rs 3,000 (Pro) per month, 7-day trial | AI research + drafting + lawyer marketplace; claims "Every PLD, SCMR, MLD, every High Court judgment, and All statutes indexed"; English + Urdu; daily updates |
| LawGPT.pk | https://lawgpt.pk/ | — | AI search over "Pakistan's extensive case law and statute database", drafting, case management |
| Wakeel AI | https://www.wakeel.ai/ | — | "Super app for law": workflow, case history Q&A, lawyer connections |
| QanoonMate | https://www.qanoonmate.com/ | — | AI legal platform, claims "Pakistan's largest legal database" (unverified claim) |
| Pakistanlawsite (incumbent, non-AI) | https://www.pakistanlawsite.com/ | Rs 36,000/yr | PLD Publishers' official database |
| Pak Legal Database | https://www.paklegaldatabase.com/ | paid, 7-day trial | Claims 350,000+ judgments |
| EastLaw | https://eastlaw.pk/ | freemium | "Pakistan's Largest Digital Legal Library"; public latest-judgments page; details unverified (JS app) |

**Advocato's edge:** none of these sit inside the lawyer's case-management workflow. "Ask about *your* cases AND the law in one chat, with hearing dates synced from the court" is the differentiated wedge.

## Appendix B — How Indian Kanoon did it (the template)

Built by Sushant Sinha starting summer 2007, publicly launched 4 Jan 2008, as a **part-time project during his CS PhD** at the University of Michigan ([VoxPopuLII](https://blog.law.cornell.edu/voxpop/2011/04/22/indian-kanoon-the-genesis-and-the-legal-thirst/)). Today: 1.4M+ central laws, Supreme Court + 24 High Courts + 17 tribunals judgments, free search ([Wikipedia](https://en.wikipedia.org/wiki/Indian_Kanoon)). Key techniques: scraping public court websites, **breaking laws into clause-level documents and interlinking them with judgments**, citation analysis showing how later courts treated a case, and word/phrase search. Free web product, monetized via a paid API. Pakistan's court-website landscape in 2026 is roughly where India's was then — arguably better (LHC's sequential PDFs are cleaner than most Indian HC sites were).

## Appendix C — Verification log

- Fetched OK (2026-07-23): lhc.gov.pk, data.lhc.gov.pk, caselaw.shc.gov.pk (public home), mis.ihc.gov.pk, peshawarhighcourt.gov.pk (+PHCCMS search UI), bhc.gov.pk, federalshariatcourt.gov.pk, pakistancode.gov.pk, punjablaws.gov.pk, kpcode.kp.gov.pk, sindhlaws.gov.pk, balochistancode.gob.pk, pakistanlawsite.com, pakistanlawbot.com, huggingface.co (SC dataset), libguides.bodleian.ox.ac.uk/lawecases/pak, wipo.int (Copyright Ordinance full text).
- Live but bot-blocked (403 to fetcher; confirmed live via search/Oxford guide): scp.gov.pk, supremecourt.gov.pk, commonlii.org, asianlii.org, fja.gov.pk.
- Unverified details (existence confirmed, contents not): Kaggle SC dataset specifics, pja.gov.pk/caselawprop (TLS error), ljcp.gov.pk publications, EastLaw free-tier scope, BHC portal internals, per-file URL pattern on Peshawar HC.
- qanoon.pk: connection refused — appears defunct; unrelated "Qanoon"-branded services exist (qanoononline.com.pk, qanoongroup.com).
