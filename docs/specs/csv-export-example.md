# Spec: CSV export for the current data table view

> **This is a smoke-test spec**, not a real feature request. It's deliberately
> small and generic so it applies to almost any app with a table/list view.
> Use it to verify the pipeline end-to-end, then delete it (or keep it as a
> template) once you're running real specs through this loop.

## Problem

Users who want to analyze their data outside the app (in a spreadsheet, a
BI tool, or to share with someone who doesn't have an account) currently
have no way to get data out except copy-pasting rows by hand, which breaks
down past a screen's worth of data.

## Goals

- Let a user export the rows currently visible in a table view to a CSV file
  with one click.
- Respect whatever filters, search, and sort the user has already applied —
  the export should match what they're looking at, not the whole table.
- Handle at least 10,000 rows without timing out or freezing the UI.

## Non-goals

- Exporting to formats other than CSV (no Excel, PDF, or JSON export yet).
- Scheduling or automating recurring exports.
- Exporting data the user doesn't already have permission to view.
- Preserving custom column formatting (colors, conditional formatting) —
  plain values only.

## User stories

- As a user with a filtered, sorted view of my data, I want to export exactly
  what I see, so I don't have to redo the filtering somewhere else.
- As a user with a large dataset, I want the export to complete reliably
  without freezing the page, so I don't lose confidence in the feature.
- As a user, I want the exported file to open correctly in Excel and Google
  Sheets, so I don't have to fix encoding or delimiter issues by hand.

## Requirements

**Functional**
- An "Export CSV" action is available from the table view's toolbar.
- The export includes the same columns currently shown, in the same order,
  including any column the user has manually reordered or hidden.
- The export applies current filters, search terms, and sort order.
- Column headers in the CSV match the visible column labels, not internal
  field names.
- The user gets a visible progress or loading state while the export runs.
- The downloaded file is named `<view-name>-<YYYY-MM-DD>.csv`.

**Non-functional**
- Exports up to 10,000 rows complete in under 10 seconds on a typical
  connection.
- Exports above a size threshold (TBD — see open questions) run as a
  background job with a notification when ready, rather than blocking the UI.
- CSV output is UTF-8 encoded with a BOM, so accented characters and emoji
  render correctly in Excel.
- Values containing commas, quotes, or newlines are properly escaped per
  RFC 4180.

## Open questions

- What's the row-count threshold above which this should become a background
  job instead of a synchronous download? (Affects whether this needs queue
  infrastructure or can ship as a simple endpoint.)
- Should there be a maximum export size, and if so, what happens when a user
  hits it?
- Do we need to log/audit exports for compliance reasons, given they may
  contain user data?
- Should the export respect column-level permissions (e.g. a column visible
  in the UI but that shouldn't leave the system)?
