# docs/ai — what the AI must know about this project

<!-- Copy this folder to docs\ai\ in your project. -->

One subject per file. `CLAUDE.md` (in the project root) says **when** to read
each one. Write a finding here **when it is found** — not at the end of the
week. A finding is: what happens, how it was measured (version, data, the
smallest code), and what to do about it.

| file | holds |
|---|---|
| `open-items.md` | decisions waiting, known defects, next steps — read first, updated last |
| `architecture.md` | start-up, global variables, connections, base classes, menus, where things are |
| `vfp-traps.md` | VFP behaviour that fails silently — start from the kit's `docs/07-vfp-traps.md` |
| `forms.md` | how forms are edited here — start from the kit's `docs/05-forms-as-text.md` |
| `tooling.md` | running the app headless, querying the database, building, releasing |
| `global-instructions-backup.md` | a copy of your personal `CLAUDE.md` (it lives on C:) |

Add a file per business area when it grows: `stock.md`, `invoicing.md`…
Each starts with a few lines: what the area is, the main programs and
tables, and the traps found there.
