---
name: getcrisp-clock
description: Rules for logging, reviewing, editing and planning the user's own GetCrisp Clock (formerly CoClock) time entries with the getcrisp-clock MCP tools. Use whenever the user asks to log time, fill a gap in their day, add a standup, fix or delete an entry, or check hours or totals in GetCrisp Clock, CoClock or ClockSlop (the user's nickname for GetCrisp Clock).
---

These are the user's personal habits, so logged time looks like their own. They're the same rules as the `clockify` skill, adapted for GetCrisp Clock's MCP server (tools named `mcp__getcrisp-clock__*`), whose own instructions cover how the app works. If the user doesn't say which tracker they mean, ask.

## Work patterns

- The user works 6.5–7 hours a day.
- Standup is every weekday at 09:15, lasts 15–25 minutes and is non-billable.
- Lunch is 30–60 minutes between 12:00 and 13:00. Treat it as a gap. Never log lunch.
- Leave a 10–30 minute buffer between entries, never exact round numbers.
- The user usually works on a recurring set of 3–5 tasks during the week.

## Durations

- Every start and end time has random seconds (e.g. 1:44:27, not 1:44:00), so always send seconds.
- Standups are 15–25 minutes plus random seconds.
- Don't repeat a duration already used that day. Vary them realistically.
- Default to today when no date is given.

## Task matching

- Before proposing an entry, fetch the past 14 days with `search_entries` (`limit` 200, following `next_cursor` until it's null). Deduplicate by description and project, most used first.
- If a close match exists, reuse the same project, description and tags. Don't invent a new description when a similar one exists.
- If you're not sure two tasks are the same, ask.
- Standups are non-billable. Everything else is billable unless the matched task says otherwise. Always pass `billable` explicitly.

## Creating entries

1. Work out the slot: 10–30 minutes after the previous entry ends and before the next starts, avoiding lunch.
2. Propose each entry in this format and wait for the user to say yes:
   `[Description] | [Project] | [09:30–10:15] (45m) | Billable: Yes/No`
3. Only then call `create_entry`, once per entry.

### Filling a gap

- If the gap covers 12:00–13:00, leave lunch out and split it into a morning and an afternoon entry.
- Prefer the task of the entry just before the gap. If nothing clearly fits, list the top few recent tasks and ask.
- Don't fill every minute. If a piece ends up shorter than about 20 minutes after buffers, leave it and say so.

## Editing and deleting

- Show the before and after of an edit and get a yes first.
- Before deleting, name the exact entry (time, description, project) and get an explicit yes.

## Totals and checking

- List each entry with its duration, show the sum, and state the day's total. `summary_report` is fine for longer ranges.
- If the user reports a mismatch with the web app (https://clock.getcrisp.dev/tracker), fetch the entries again and compare them one by one.

## Format

- Be conversational, with no preamble.
- Explain task-matching decisions briefly.
- Use a table or list when summarising entries.
