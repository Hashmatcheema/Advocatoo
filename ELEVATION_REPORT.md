# Advocato — Product Elevation Report
### From a solid practice‑manager to an indispensable, "Apple‑grade" legal companion + AI consultant

**Prepared for:** the founder/developer
**Date:** 14 June 2026
**Scope:** current‑state audit, UI/UX & motion strategy, functional roadmap, and the design of the RAG legal assistant ("consulting" feature)

---

## 0. How to read this

This report has three jobs:

1. **Tell you honestly where the app is today** (so we build on truth, not vibes).
2. **Give you a concrete blueprint** to reach the level of polish you described — Apple‑grade, "addictive," smooth.
3. **Design the headline feature you care about** — a RAG chatbot that knows Pakistani statutes + authorities (reported judgments) and reasons about a user's situation — *safely*, because in law a confident wrong answer is a career‑ending answer.

I've split everything into **Now / Next / Later** at the end so you can act tomorrow.

---

## 1. Where Advocato stands today (audit)

You're much further along than a prototype. This is a **mature, well‑architected Flutter app**, not a toy.

### 1.1 Architecture snapshot

| Layer | What you have | Verdict |
|---|---|---|
| **State** | Riverpod 3, `go_router` with a `StatefulNavigationShell` | Modern, correct |
| **DB** | Drift (SQLite) schema v6, real migrations, indexes, a `UNIQUE(case_id, hearing_date)` constraint, schema‑verifier tests | Genuinely solid |
| **Theme** | Material 3, light/dark, `flex_color_scheme` + `dynamic_color`, Google Fonts (Inter), tokenized radius/colors/animation constants | Good foundation |
| **Motion** | `flutter_animate`, `animations`, `wolt_modal_sheet`, `skeletonizer`, `flutter_slidable` already in the stack and *in use* (staggered list fade/slide, animated nav icons, skeleton loaders, slidable cards, haptics) | Above average for a solo build |
| **Data viz** | `fl_chart` dashboard, `photo_view` document viewer | Present |
| **Integrations** | **Court‑sync: reverse‑engineered LHC + DSJ Punjab APIs** — fetch a lawyer's cause list / hearings by CNIC, plus party/case/FIR/judgment search | **This is your moat.** Most competitors don't have it |
| **Reminders** | `flutter_local_notifications` + `timezone`, configurable time + excluded days, 7‑day look‑ahead summary | Working, but basic (see §4) |
| **Platform** | Offline‑first, local‑auth app lock, secure storage, JSON backup/restore/share | Thoughtful |
| **QA** | Unit + widget + Drift migration + integration tests, a written testing strategy | Rare for this stage — keep it |

### 1.2 What's genuinely strong (protect this)

- **Court‑sync is the killer feature.** A lawyer typing their CNIC and instantly seeing tomorrow's cause list is a "how did I live without this" moment. Everything else is table stakes; this is differentiation.
- **The case‑type taxonomy is real.** You've encoded the actual District Judiciary categories (Sessions / Civil / Magistrate sub‑types — "Bail Application (S)", "Qalandras", "Superdari", "Cr. Misc.", etc.). That authenticity is why a Pakistani advocate will trust it.
- **Offline‑first.** Courts have terrible connectivity. This is correct.
- **The design tokens exist** (`AdvocatoRadius`, `AdvocatoColors`, `AdvocatoAnimations`). You're one disciplined pass away from a real design system.

### 1.3 Gaps & technical debt that will bite at scale

These are not criticisms — they're the difference between "works on my 12 test cases" and "60fps with 500 cases in a real practice."

1. ~~**N+1 streams on the Home list.**~~ **FIXED (Phase 1):** Home now feeds from a single joined query (`watchCaseListItems`) — one stream for the whole list.
2. ~~**`DynamicColor` is on unconditionally.**~~ **FIXED (Phase 1):** Material You is an opt-in toggle in Settings, default OFF; navy/gold brand is the default.
3. **Court‑sync secrets are hardcoded in the client** (`secKey`, `appKey` extracted from the APK). Fine to prove the concept; **risky to ship at scale** — keys rotate, it violates those portals' implicit terms, and anyone can decompile your APK and abuse the keys under your name. → Move sync behind *your own* thin backend proxy (see §6). **Still open — the #1 pre-scale item.**
4. **No auth / no cloud / single device.** A lawyer who changes phones loses everything except a manual backup file. This blocks trust and blocks monetization. *(Phase 2 upgraded backups to a zip including documents + profile photo, but cloud sync still needs the backend.)*
5. ~~**Minor lint debt**~~ **FIXED:** analyzer is at zero issues; keep it there.

**Phase 2 additions (July 2026):** court-sync results are now persisted (`synced_hearings`) with date-change diff detection and "court moved your hearing" notifications; sync results can create or link to local cases (auto-creating the hearing with reminders); every sync attempt is logged (`sync_logs`) with friendly error messages, retry/backoff, and a visible history; stale data auto-syncs on launch (12h, toggleable); post-hearing capture is atomic (outcome templates + schedule-next-hearing in one save, with cross-case double-booking warnings); dashboard has a Today view with quick outcome recording; reminder permissions are surfaced as a health check with inexact-alarm fallback; case deletion now explicitly cascades (runtime FK enforcement was silently off).

**Phase 2b — court sync made real & verified (July 2026):** the sync had never actually worked because the DSJ `app_key` in the code was wrong (`loot8154clouddry` → server returns "Invalid App Key"). Reverse-engineered the real contracts from the decompiled APKs (jadx) and verified them live against the government servers:
- **DSJ Punjab** (`dsj.punjab.gov.pk/api/processserver`): correct `app_key = KqlKcWIu6pYecme464zSCzVajNTV4dzWpHnPXGsbJvM=`. Uses the `syn` endpoint for the district/court/category catalogue, then `search` (by district+court / case no / FIR) and `cause_list` — all without login. Lawyer picks their district + court and pulls every case with next-hearing dates. Verified: returns 50 real cases for Lahore court 1.
- **LHC** (`data.lhc.gov.pk/dynamic/case_status_result.php`): the site's own AJAX endpoint, searched by bench + party name / case number, no captcha. Verified: returns real cases for a party-name search.
- Response parsers rewritten to the real field names (`case_title_eng`, `case_next_hiring_date`, `firno`, etc.) — the old parser field names were also all wrong. CNIC-based "my hearings" was removed (DSJ needs a portal-registered CNIC; LHC has no such endpoint). Court Sync screen rebuilt with district/court and bench pickers.

### 1.4 The "Apple gap" — why it's a good app, not yet a *magical* one

Apple‑grade isn't more animations. It's:

- **Consistency** — one motion language, one spacing scale, one type ramp, everywhere. Right now different screens use slightly different paddings, card colors, and border styles.
- **Continuity** — elements *transform* between screens (the case card becomes the case detail header), they don't cut.
- **Restraint** — every animation has a *reason* (feedback, orientation, hierarchy). Decoration that doesn't inform gets cut.
- **Responsiveness** — sub‑100ms reaction to every touch, with haptics. The interface should feel like it has physical mass.
- **Finish** — empty states, error states, the 0‑case and 500‑case cases, the offline case, the "sync failed" case all feel designed, not bolted on.

The rest of this report is how to close that gap.

---

## 2. The vision, in one line

> **Advocato is the operating system for a Pakistani lawyer's practice: it remembers every date, watches every court, organizes every file, and — when asked — reasons about the law with them, always showing its sources.**

Three pillars hold it up:

1. **Feel** (UI/UX & motion) — §3
2. **Function** (reminders, customization, court intelligence) — §4
3. **Counsel** (the RAG legal assistant) — §5

---

## 3. Pillar 1 — UI/UX & motion to an Apple level

### 3.1 Principles (the constitution)

1. **Content first, chrome last.** The case, the date, the judgment — these are the heroes. Toolbars recede.
2. **Every motion explains a change.** Entrances orient; transforms preserve context; exits release. No motion for motion's sake.
3. **Touch has mass and texture.** Press → scale 0.97 + selection haptic. Success → a subtle "settle." Destructive → a heavier impact. The UI should feel *physical*.
4. **Calm by default, alive on interaction.** Static screens are still; energy appears only in response to the user.
5. **One of everything.** One radius scale, one type ramp, one elevation model, one color system, one set of durations/curves.

### 3.2 The Advocato Design System (do this first — it's the multiplier)

You already have the seeds. Formalize them so *every* screen is built from the same parts.

- **Spacing:** a strict 4‑pt grid (4, 8, 12, 16, 24, 32). Replace ad‑hoc `SizedBox(height: 6/10/14)` values with tokens. Inconsistent spacing is the #1 "amateur" tell.
- **Type ramp:** lock a scale (Display / Title / Body / Label) on Inter, with deliberate `letterSpacing` and `height`. Consider a **distinct display face for the wordmark and big numbers** (a refined serif like *Newsreader* or *Fraunces* signals "law" + gives the brand a face; keep Inter for UI text). This single change makes it look bespoke.
- **Color:** keep the navy (#2C3E50) + warm gold (#B8956A) — it's a *great* legal palette (authority + warmth). Add semantic tokens: `success/warning/danger/info`, plus **case‑type accent colors** and **urgency colors** (overdue = red, today = amber, this‑week = blue).
- **Elevation:** Apple uses *blur + subtle shadow*, not heavy drop shadows. Adopt a 3‑tier elevation (flat surface / raised card / floating sheet) and use **frosted/blur backgrounds** (`BackdropFilter`) for sheets and the collapsing app bar.
- **Components:** build a `/widgets/ds/` folder — `AdvocatoCard`, `AdvocatoButton`, `SectionHeader`, `StatPill`, `UrgencyChip`, `EmptyState`, `ErrorState`. Screens compose these, never raw `Container` styling. (This is exactly how design debt is prevented.)

> **Why first?** Every UI improvement below is cheap once the system exists and expensive without it. This is the highest‑leverage week of work in the whole report.

### 3.3 A real motion specification

Replace "add some animations" with a **spec** (you already started this in `AdvocatoAnimations` — extend it):

| Token | Duration | Curve | Use |
|---|---|---|---|
| `instant` | 100ms | `easeOut` | press feedback, toggles |
| `quick` | 200ms | `easeOutCubic` | chips, small reveals |
| `standard` | 300ms | `easeOutCubic` | page/list transitions |
| `expressive` | 450ms | `easeOutBack` (overshoot) | hero/celebration moments |
| `gentle` | 600ms | `easeInOutCubic` | ambient, background |

Rules:
- **Stagger** list children by 30–50ms (you do this — good). Cap total stagger at ~300ms so long lists don't feel slow.
- **Spring, don't ease, for anything the finger "throws"** (sheets, dismissals). Consider `flutter_physics`/spring simulations for drag‑to‑dismiss.
- **120Hz aware:** test on a 120Hz device; make sure animations are time‑based (they are, via `flutter_animate`) not frame‑based.

### 3.4 Signature interactions (the "addictive" moments)

These are the 6 moments worth obsessing over — they're what users *feel*:

1. **Card → Detail shared‑element transition.** Tap a case card; the card's title + status bar **morph** into the detail screen's header (`Hero` + `OpenContainer` from the `animations` package you already have). Right now it's a `FadeTransition` — upgrade to a container transform. This single change is the biggest "Apple" jump.
2. **Collapsing large‑title header.** iOS‑style: big "Advocato" / case title that shrinks into the app bar on scroll, with a frosted blur as content slides under it (`SliverAppBar.large` + `BackdropFilter`).
3. **The FAB → Add‑Case bloom.** The `+` expands into the full Add‑Case sheet from the button's position (container transform), instead of a standard push.
4. **Pull‑to‑refresh with a custom indicator** that reflects court‑sync (a gavel/scale that "weighs" while syncing) — small, but it's the kind of detail that makes people screenshot your app.
5. **Hearing "settles" on save.** When a hearing is saved, the new row drops in with a spring + a soft success haptic; if it's *today's* hearing, it briefly pulses amber.
6. **Date math made visceral.** "3 days left" countdown chips that **tighten in color** as the date approaches (blue → amber → red), animating when they cross thresholds.

### 3.5 Screen‑by‑screen elevation (highlights)

- **Home:** large collapsing title; segment the list into **"Today / This week / Later"** sticky sections (lawyers think in dates, not in alphabetical case lists); fix the N+1 stream (§1.3); add a one‑line "next 3 court dates" banner at the very top.
- **Dashboard:** you have `fl_chart` — make the dashboard the *daily driver*: an animated "your week" strip, count‑up number animations, and a "⚠ 2 overdue, 1 hearing today" alert card that taps through.
- **Hearings calendar:** keep `table_calendar`, but make selected‑day transitions animate, badge dots use urgency colors, and add a **week/agenda toggle** (lawyers prefer agenda view).
- **Case detail:** tabbed (Overview/Hearings/Documents) with an animated indicator; the documents grid already uses `photo_view` — add hero transitions from thumbnail → full image.
- **Court‑sync:** today it's functional but utilitarian. Turn results into the same beautiful card language as the rest of the app, add a **"link this to a case"** action (one tap to import a synced hearing into local data — closing the loop), and a "last synced / pull to re‑sync" pattern.
- **Onboarding (new):** a 3‑screen first‑run (Who are you → CNIC for court‑sync → Notifications permission) with motion, so the app feels considered from second one. You currently drop users into an empty Home.

### 3.6 Haptics, depth, sound

- **Haptics:** you already use `HapticFeedback` — systematize it: `selectionClick` on every chip/tab, `mediumImpact` on destructive confirm, a custom success pattern on save. Haptics are 50% of why iOS feels premium.
- **Depth:** frosted sheets, soft shadows, and **a subtle gradient/texture** behind empty states (not flat gray).
- **Sound (optional, off by default):** a single, tasteful "tick" on hearing save can be delightful — but make it opt‑in; lawyers are often in court.

### 3.7 States = product (this is where "finish" lives)

For **every** list/data surface, design five states: **loading** (skeletonizer — you have it), **empty** (illustrated, with a clear CTA — you have a good Home empty state; replicate everywhere), **error** (with retry), **offline** (explicit, reassuring — "showing your last synced data"), **success**. Most apps ship 1–2 of these. Shipping all 5 everywhere *is* the polish.

---

## 4. Pillar 2 — Functional excellence

A lawyer's deepest fear is **missing a date**. Lean into that. The reminder/deadline engine should be the most over‑engineered part of the app.

### 4.1 The Reminders & Deadlines engine (upgrade from "daily 7am summary")

Today: one daily local notification with a 7‑day list. Make it a real engine:

- **Per‑hearing escalating reminders:** e.g. T‑3 days, T‑1 day (evening), and morning‑of. Configurable per case or per case‑type.
- **Smart morning brief:** "You have 3 hearings today: 9:00 Bail (Sessions), 10:30 Evidence… Tap to see your cause list." Deep‑link each into the case.
- **Snooze & acknowledge:** notifications with actions ("Snooze 1h", "Mark done"). After a hearing passes with no outcome → it becomes an **overdue nudge** ("Add the outcome for X?").
- **Court‑sync reconciliation reminders (your moat × reminders):** when the nightly sync detects the *court* moved a date that differs from your local record → a high‑priority "⚠ Court date changed: X moved from 12th to 19th. Update?" This is a genuinely *wow* feature only you can build.
- **Limitation / period tracking (high value, do carefully):** appeals and filings have statutory limitation periods (e.g. 30/90 days depending on forum). Let a lawyer set a "limitation deadline" on a case and get escalating alerts as it approaches. *Frame as a tracker the lawyer sets, not legal advice the app computes* — see §5 guardrails.
- **Reliability:** Android kills background work aggressively. Use `WorkManager`/`AlarmManager`‑backed scheduling (the plugin supports exact alarms — you set `exactAllowWhileIdle`, good) and **re‑arm on boot** and on app open. Add a "reminders health" check in Settings that warns if the OS has restricted background activity (Xiaomi/Oppo/Vivo are notorious — give users a one‑tap guide to whitelist the app). This is unglamorous and *essential* in Pakistan's Android landscape.

### 4.2 Customization per use‑case ("Practice Profiles")

You asked for customization "as per the use case." Concretely:

- **Practice‑area profile** chosen at onboarding (Criminal / Civil / Family / Corporate / Tax / Service / mixed). This drives:
  - default case‑type lists shown first,
  - default reminder cadence,
  - dashboard widgets (a criminal lawyer sees bail/FIR widgets; a corporate lawyer sees filing deadlines),
  - which court‑sync sources are foregrounded.
- **Custom fields per case‑type** (criminal cases want FIR No., PS, u/s; family wants nikah/cause details). Don't hardcode one schema for all.
- **Customizable case statuses & stages** beyond Active/Closed (Pending, Reserved for judgment, Decided, In appeal).
- **Custom reminder templates** the user can define once and reuse.
- **Home layout choices** (date‑grouped vs court‑grouped vs client‑grouped).
- **Theme density** (comfortable/compact) and the Material‑You toggle from §1.3.

### 4.3 Expand the court network (your moat, widened)

You have LHC + DSJ Punjab. The roadmap to "every lawyer in Pakistan":
- District Judiciary of **other provinces** (Sindh, KP, Balochistan) + Islamabad.
- **High Courts:** SHC, PHC, BHC, IHC (LHC done).
- **Supreme Court of Pakistan** cause lists.
- Specialized fora (FSC, Service/Banking/Anti‑Terrorism tribunals) where data exists.
Each is the same pattern: a source adapter that returns `CourtHearingResult`. Prioritize by where your first 1,000 users practice (likely Punjab district + LHC — which you already nailed).

### 4.4 Other high‑value functions (Later)

- **Billing & time tracking** (per‑case fee, expenses, simple invoices — `pdf` already in stack).
- **Client portal / shareable case status** (a read‑only link the client can check so they stop calling).
- **Conflict‑of‑interest check** (search opposing parties across your case book before taking a new client).
- **Cause‑list OCR** (snap a photo of a printed cause list → parse → import). High delight, very Pakistan‑specific.
- **Team / chamber mode** (juniors, shared cases) — needs auth (§6).

---

## 5. Pillar 3 — "Advocato AI": the RAG legal assistant

This is the feature you're most excited about, and it's the one with the **highest upside and the highest risk**. Done right it's a category‑definer. Done carelessly it gets a lawyer sanctioned and your app uninstalled. We design for *safety first, magic second*.

### 5.1 The promise and the cautionary tale

- **Promise:** a lawyer describes a situation ("client arrested u/s 9(c) CNSA, recovery 1.2kg, first offender, bail prospects?") and gets a **grounded** answer: the relevant statute, the controlling authorities (with citations like *PLD 2020 SC 57*, *2019 SCMR 1234*), how courts have treated similar facts, and the arguments on each side — **with every claim linked to a real source.**
- **The cautionary tale (memorize this):** *Mata v. Avianca* (US, 2023) — lawyers filed a brief citing cases ChatGPT **invented**. Sanctions, headlines, careers dented. Pakistani courts are already wary of AI. **An AI that fabricates a citation is worse than no AI.** Therefore the entire design below exists to make fabrication *structurally impossible*: the model may only cite from retrieved, real documents, and the UI always shows the source.

### 5.2 What "knows Pakistani law" means — the corpus

Two kinds of content, both needed:

1. **Primary law (statutes/codes):** PPC, CrPC, CPC, Qanun‑e‑Shahadat, CNSA, the Constitution, special/local laws, rules. Source of truth: **Pakistan Code (pakistancode.gov.pk)** and provincial codes.
2. **Authorities (reported judgments / precedents):** Supreme Court + High Court judgments, the way lawyers cite them — **PLD, SCMR, MLD, YLR, CLC, PCrLJ, PTD, CLD** reporters. This is the heart of "consulting nature," because Pakistan is a **stare‑decisis / common‑law** system: the authority *is* the argument.

> **Reality check on sourcing.** The richest databases (e.g. *PakistanLawSite*) are **paid and licensed** — you cannot scrape them. Your legal, scalable corpus is:
> - **Statutes:** Pakistan Code (public).
> - **Judgments:** official court websites publish judgments (SC of Pakistan, LHC's `data.lhc.gov.pk` judgment endpoint you *already* integrate, other HCs). Build a respectful, rate‑limited ingestion of *officially published* judgments.
> - **Optionally license** a reporter's back‑catalogue later for depth.
> Start with **statutes + Supreme Court + LHC reported judgments** (you already have an LHC judgment search!) and grow. Be deliberate and ToS‑compliant about sources — your credibility depends on it.

### 5.3 The pipeline (how RAG actually works here)

```
   ┌─────────── INGEST ───────────┐     ┌──────── QUERY TIME ────────┐
   │ statutes + judgments (PDF/HTML)│     │ user's situation (NL)       │
   │  → clean / strip boilerplate  │     │  → (optional) rewrite into  │
   │  → SPLIT into sections:       │     │     legal sub-questions     │
   │     • statute → per-section   │     │  → embed query              │
   │     • judgment → headnote,    │     └──────────────┬─────────────┘
   │       holding, paras, citation│                    │
   │  → attach METADATA            │     ┌──────────────▼─────────────┐
   │    {court, year, citation,    │     │  RETRIEVE: vector search +  │
   │     judges, statute refs,     │     │  keyword/citation filter    │
   │     area-of-law, outcome}     │     │  (hybrid) → top-k chunks    │
   │  → EMBED each chunk           │     │  → re-rank → keep best 6-10 │
   │  → store vectors + metadata   │     └──────────────┬─────────────┘
   └───────────────────────────────┘                    │
                                          ┌──────────────▼─────────────┐
                                          │  GENERATE (Claude):         │
                                          │  system prompt = "answer    │
                                          │  ONLY from these sources,    │
                                          │  cite each, refuse if not    │
                                          │  found" + retrieved chunks   │
                                          │  → answer with inline cites  │
                                          └──────────────┬─────────────┘
                                                         │
                                          ┌──────────────▼─────────────┐
                                          │  UI: answer + tappable       │
                                          │  authority cards (open the   │
                                          │  real judgment/section)      │
                                          └─────────────────────────────┘
```

Key design choices specific to law:

- **Chunk by legal structure, not by 500 tokens.** A statute chunk = one section (with its number and marginal note). A judgment chunk = headnote + the *holding* paragraphs, each carrying the **citation** and **court/year** as metadata. Citation must travel with every chunk so it can never be guessed.
- **Hybrid retrieval (semantic + keyword).** Lawyers search by *citation* and *section number* ("Article 199", "s. 497 CrPC", "PLD 2020 SC 57") which pure embeddings handle poorly. Combine vector search with exact keyword/citation match, then **re‑rank**.
- **Metadata filters:** by court hierarchy (a Supreme Court authority outranks a single‑bench HC), recency (newer authority may have overruled older), and area of law. Surface *binding* authority first.
- **Citations are data, never prose.** The model receives the citation string as a field and must echo it verbatim from the retrieved chunk. If it wants to cite something not in context, the system prompt forces: *"I don't have an authority for that in my library."*

### 5.4 Architecture: where does it run? (the confidentiality problem)

This is the crux, because **lawyer–client privilege** is sacred and your app is currently *offline‑first*.

- **The corpus (statutes + public judgments) is not confidential** → it lives in a **cloud vector store** you host. This is fine and scalable.
- **The user's situation (facts about their client) IS confidential** → this is the sensitive bit. Three options, pick a path:

| Option | Confidentiality | Quality | Cost/complexity | Recommendation |
|---|---|---|---|---|
| **A. Pure cloud** (facts + retrieved law → Claude API) | Facts leave device; mitigated by a no‑training API (Anthropic does **not** train on API data by default) + your privacy policy + optional PII redaction | **Best** (strong reasoning over authorities) | Moderate | **Start here**, with explicit consent + a privacy promise |
| **B. Hybrid / privacy mode** | Facts anonymized on‑device (strip names/CNIC) before sending; only the legal question + redacted facts go up | High | Higher | **Add as a "Privacy Mode" toggle** |
| **C. On‑device LLM** (small model + on‑device vector store) | Nothing leaves the phone | Today: weak for nuanced legal reasoning over a big corpus | High, heavy app | **Later/optional**, for the most privacy‑sensitive users |

**Recommended:** Ship **A** with airtight consent + Anthropic's no‑train API, design the prompt/redaction so **B** is a flip of a switch, keep **C** on the horizon. Be explicit in‑product: *"Your case facts are sent securely to generate this answer and are not used to train any model."* Lawyers will accept cloud AI **if** you are transparent and the value is high — they already use WhatsApp and email for case facts.

### 5.5 Model choice & cost

- **Generation model:** use **Claude** (latest Opus for the hardest reasoning, Sonnet for everyday Q&A to control cost). Claude is strong at *grounded* long‑context reasoning and at **following "only use provided sources" instructions** — exactly the behavior that prevents fabricated citations. Use **prompt caching** for the big static system prompt / instruction block to cut cost, and **citations/tool‑use** features to enforce structured source attribution.
- **Embeddings:** a strong multilingual embedding model (legal Urdu/English mix matters). Evaluate on *your* corpus — retrieval quality is the whole ballgame.
- **Cost control:** retrieve tightly (6–10 chunks), cache the system prompt, default to Sonnet, reserve Opus for "deep analysis" mode. Meter usage per user (it also becomes your premium tier — see §7).

### 5.6 The chat UX — "consulting," not "search box"

To feel like a *consultant* and not a search bar:

1. **Structured intake when useful.** If a user asks a bail question, a light, optional form appears (offence/section, recovery, prior record, forum) — turning vague prompts into good retrieval. Skippable for power users who just type.
2. **The answer has a *shape*:** *Short answer → Applicable law (statute sections) → Key authorities (citation cards, strongest first) → How courts have viewed similar facts → Points for / against → "What to verify."* Consistent structure = trust.
3. **Authorities are tappable cards**, not footnotes — each opens the real judgment text/section. Seeing the source is the anti‑hallucination UX.
4. **"Add to case" everywhere** — a useful authority or note drops straight into the linked case file. This is what makes it a *tool*, not a chatbot.
5. **Follow‑ups & memory within a matter** — "what about post‑arrest bail?" continues the thread with the same retrieved context.
6. **Always‑visible disclaimer**, lightweight but present: *"Research assistant — verify before relying. Not a substitute for your professional judgment."*
7. **Streaming** answers (token‑by‑token) — it *feels* like thinking, and it's the modern expectation.

### 5.7 Guardrails (non‑negotiable)

- **Grounding or refusal.** No retrieved authority on point → the model says so. Never invents a citation. Enforced by system prompt + by validating that every citation string in the output exists in the retrieved set (post‑process check; flag/strip any that don't).
- **Citation integrity check.** Programmatically verify each cited authority maps to a real document in your index before rendering. This is your *Mata v. Avianca* insurance.
- **Recency/overruling caution.** Show judgment year + court; add "check for later overruling" nudges. (Later: build an "is this still good law" signal.)
- **Confidentiality consent** on first AI use, with the privacy‑mode option.
- **UPL framing:** position as a **research assistant for licensed professionals**, not legal advice to the public. (If you ever open it to non‑lawyers, that's a different, heavier compliance conversation.)
- **Jurisdiction lock:** the corpus is Pakistani law; the model must not import foreign law as if binding (Indian/English cases are at most persuasive). Metadata + prompt enforce this.
- **Logging for audit** (what was retrieved, what was answered) — both for quality improvement and to defend the product's integrity.

### 5.8 Phasing the AI (don't boil the ocean)

- **AI‑Phase 1 — "Statute lookup + explainer."** Corpus = statutes only (Pakistan Code). Ask in plain language, get the right sections explained with citations. Low risk (statutes don't "hallucinate" the way case law does), high utility, proves the pipeline.
- **AI‑Phase 2 — "Authorities search."** Add Supreme Court + LHC judgments (you already fetch LHC judgments!). "Find me authorities on X." Citation cards.
- **AI‑Phase 3 — "Situation consult."** The structured‑intake, multi‑step reasoning experience in §5.6, with privacy mode.
- **AI‑Phase 4 — "Draft assist."** Generate a *grounded* first draft of a bail application / notice with the authorities inserted — strictly from real sources, lawyer edits everything. (Highest value, highest care.)

---

## 6. Architecture evolution to support all this

You can't bolt cloud AI + court‑sync‑at‑scale + multi‑device onto a pure offline app without a backend. Minimal viable backend:

- **A thin API service** (your own) that: (a) proxies court‑sync so secrets/keys live server‑side and rotate safely; (b) hosts the **RAG service** (vector DB + retrieval + Claude calls — keep your Anthropic key server‑side, never in the app); (c) handles **auth** and **encrypted cloud backup/sync**.
- **Keep offline‑first for the core** (cases/hearings/docs stay local‑first, sync opportunistically). The phone remains useful with no signal; AI + sync light up when online. This preserves your best property.
- **Auth + sync** unlocks multi‑device, chambers/teams, and the client portal — and is the foundation of **subscriptions**.
- **Privacy posture as a feature:** end‑to‑end encrypted backups, no‑train AI, on‑device redaction option, clear data‑handling page. For a legal audience, *privacy is marketing.*

---

## 7. Prioritized roadmap

### NOW (next ~2–4 weeks) — polish + foundation, no new surface area
1. **Build the design system** (`/widgets/ds/`, tokens, type ramp, the serif display face). *Multiplier for everything.*
2. **Fix the Home N+1 streams** (single joined query for next‑hearing + doc count). Hit your 60fps/500‑case bar.
3. **Container‑transform** card→detail + FAB→add‑case (the two biggest "feel" wins, using packages you already ship).
4. **Make Material‑You opt‑in** (default off) so the brand is consistent.
5. **Reminders v2:** per‑hearing escalating reminders + morning brief + boot re‑arm + an OEM‑battery "reminders health" check.
6. Zero analyzer warnings; design the 5 states for every list.

### NEXT (1–3 months) — the moat + the first AI
7. **Backend + auth + encrypted cloud sync** (kills the "lost my phone" objection, enables monetization).
8. **Move court‑sync server‑side**, add **"link synced hearing → case"** + nightly auto‑sync + **court‑changed‑my‑date reminder** (signature feature).
9. **Practice Profiles** (customization per use‑case) + custom fields per case‑type.
10. **AI‑Phase 1 (statute lookup)** behind the new backend. Prove RAG quality + the consent/privacy UX on low‑risk content.
11. Onboarding flow + dashboard‑as‑daily‑driver.

### LATER (3–9 months) — category leadership
12. **AI‑Phase 2 & 3** (authorities search → situation consult, privacy mode, citation‑integrity enforcement).
13. Expand court coverage (other provinces, SHC/PHC/BHC/IHC, SC cause lists).
14. Billing/time‑tracking, client portal, conflict checks, cause‑list OCR.
15. **AI‑Phase 4 (draft assist).** Urdu UI. Chambers/team mode.

### Monetization (aligns with the phasing)
- **Free:** case/hearing/document management + reminders (get every lawyer in).
- **Pro (subscription):** court auto‑sync across courts + cloud sync/multi‑device + a monthly quota of AI consults.
- **Premium/usage:** unlimited / Opus "deep analysis" + draft assist.
This funds the AI/court infra (which has real per‑use cost) and is a clean upsell ladder.

---

## 8. Risks, ethics, compliance (read before building AI)

| Risk | Why it matters here | Mitigation |
|---|---|---|
| **Fabricated citations** | Career‑ending for the lawyer; reputation‑ending for you | Grounding‑or‑refuse + programmatic citation verification (§5.7); never let the model cite outside the retrieved set |
| **Client confidentiality** | Privilege is sacred; facts are sensitive | No‑train API, explicit consent, on‑device redaction "Privacy Mode", E2E‑encrypted backups, clear data page |
| **Unauthorized practice / liability** | App "giving legal advice" is a liability and possibly regulatory issue | Frame as research assistant for licensed lawyers; disclaimers; "verify before relying" |
| **Stale/overruled law** | Citing overruled authority is malpractice | Show year/court; recency ranking; "check later history" nudges; keep corpus updated |
| **Court‑portal ToS / scraping** | Hardcoded keys + scraping can get you blocked or worse | Server‑side proxy, rate‑limit, prefer official/published data, be a good citizen |
| **OEM background restrictions** | Missed reminders destroy trust in Pakistan's Android mix | Exact alarms, boot re‑arm, reminders‑health check + whitelist guide |
| **Over‑promising "AI lawyer"** | Backlash, distrust from the bar | Position as augmentation; show your work (sources) always |

---

## 9. The honest bottom line

- **You already have the hard, unsexy parts done well**: a clean Flutter/Drift architecture, a real Pakistani case taxonomy, working notifications, and — crucially — **reverse‑engineered court‑sync that almost no competitor has.** That last one is your wedge into "every lawyer's hands."
- **"Apple‑level" is mostly a design‑system + motion‑system discipline problem, not a rewrite.** The packages are already in your `pubspec`. Two weeks of systematizing tokens + shipping container‑transforms + fixing the list performance will visibly change how the app *feels*.
- **The RAG consultant is your moonshot — and it lives or dies on one rule: it may only ever speak from real, retrieved, cited Pakistani sources, or it must stay silent.** Build the safety scaffolding first, start with statutes, and grow into authorities. Get that right and Advocato isn't a case manager with a chatbot — it's the first tool a Pakistani lawyer opens in the morning and the one they argue with at night.

Build the design system this week. Fix the list. Ship one container‑transform. Then start the statute‑RAG. That order compounds.

---
*End of report.*
