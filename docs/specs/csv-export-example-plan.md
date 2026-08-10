# Implementation plan: CSV export for the current data table view

> Companion plan for `docs/specs/csv-export-example.md`. That spec is a
> smoke-test spec, not a real feature request — this repo has no application
> code (no table/list view) for it to attach to. This plan is generic and
> framework-agnostic, produced to exercise the `/spec-kickoff` pipeline.
> Delete both files once you're running real specs through this loop.

## Spec summary

- **Goal:** One-click "Export CSV" from a table view's toolbar, matching
  whatever filters/search/sort/column-visibility/order the user currently
  has applied.
- **Scope:** Handles up to 10,000 rows in <10s; UTF-8 with BOM; RFC 4180
  escaping; filename pattern `<view-name>-<YYYY-MM-DD>.csv`; visible loading
  state.
- **Non-goals:** No other export formats (Excel/PDF/JSON), no scheduled or
  recurring exports, no exporting data outside the user's permissions, no
  cell-level formatting preserved.
- **Open questions in the spec itself:** row-count threshold for
  background-job vs. synchronous export, max export size and failure
  behavior, audit logging for compliance, column-level permission
  enforcement on export.

## Data model / schema changes

None. Export is a read-time transform of data already fetched for the table
view — no new persisted fields. If audit logging is added later (see open
questions), that's an additive `export_events` log table, not a schema
change to existing data.

## New/changed modules, in build order

1. **CSV serializer** (`lib/csv/serialize.ts` or equivalent) — pure
   function: `rows[], columns[] → string`. Handles RFC 4180 escaping (quote
   fields containing `,`, `"`, `\n`; double up embedded quotes) and UTF-8 BOM
   prefix. No UI/data dependencies — easiest to build and test first.
2. **Export selection logic** (`lib/table/export-selection.ts`) — given
   current table state (active filters, search term, sort, visible/ordered/
   hidden columns), produce the exact `rows[]`/`columns[]` the serializer
   needs, reusing whatever selector/query the table already uses to render
   — do not re-derive filtering logic separately, or the export will drift
   from what's on screen.
3. **Filename helper** — `<view-name>-<YYYY-MM-DD>.csv`, sanitizing
   `view-name` for filesystem-unsafe characters.
4. **Export trigger + progress UI** — toolbar "Export CSV" action, loading/
   progress state, wired to (2)→(1)→download.
5. **Size-threshold branch (sync vs. background job)** — gated behind the
   open question below; stub as a synchronous path only until the threshold
   is decided, so this doesn't block shipping the core feature.

## Edge cases / error states from the spec

- Empty result set (filters produce 0 rows) — still download a valid CSV
  with just headers, not an error.
- Values with embedded commas, quotes, newlines, emoji/accented chars —
  covered by (1)'s escaping + BOM.
- Very large row counts (10k+) — must not block the main thread;
  stream/chunk generation rather than building one giant string
  synchronously if the platform supports it.
- User changes filters/sort while export is in progress — either snapshot
  state at click time or disable re-triggering until the current export
  resolves; must not silently export a mismatched view.
- Permission edge case — a column visible in the UI that shouldn't leave
  the system (explicitly an open question, not yet a defined behavior).

## Test plan

- Unit tests on the CSV serializer: delimiter/quote/newline escaping, BOM
  presence, empty input, unicode round-trip through a CSV parser.
- Unit tests on export-selection: given a fake table state (filters+sort+
  column config), asserts output rows/columns match what the table's own
  rendering would show — this is the test most likely to catch drift.
- Integration/e2e: click "Export CSV" with an applied filter+sort+hidden
  column, verify downloaded file's headers/order/content match the visible
  view.
- Performance test: 10,000-row dataset exports in <10s without blocking UI
  (measurable via a long-task/frame-drop check in the e2e run).

## Needs a decision before real implementation starts

(Spec's own open questions.)

- Row-count threshold for sync vs. background-job export.
- Max export size and failure UX if exceeded.
- Whether exports need audit/compliance logging.
- Whether column-level permissions must be enforced separately from UI
  visibility.

## Task breakdown

1. Build CSV serializer with RFC 4180 escaping + UTF-8 BOM.
2. Build export-selection logic reusing table's filter/sort/column state.
3. Add filename helper: `<view-name>-<YYYY-MM-DD>.csv`.
4. Wire "Export CSV" toolbar action with progress/loading state.
5. Handle edge cases: empty result set, in-flight filter changes, 10k+ rows
   without blocking UI.
6. Write tests: serializer unit tests, selection-logic unit tests, e2e
   export flow, 10k-row perf check.
7. Resolve open questions: size threshold, max export cap, audit logging,
   column-permission enforcement.
