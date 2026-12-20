# 8. Dos and don'ts

## Setting up

| do | don't |
|---|---|
| Keep the project on a data drive, in git, pushed after every commit | Keep anything the project needs only on C:, in `%TEMP%`, or in the AI's private memory |
| Commit the FoxBin2Prg text twins with their binaries | Commit a `.scx` without its `.sct` (or `.vcx`/`.vct`, `.frx`/`.frt`) |
| `.gitattributes` with `* -text` | Let git convert line ends of VFP files |
| Give the AI a development start-up program with no dialogs | Make the AI drive your login screen |
| A local test copy of the database | Let the AI practise on live data |

## Every session

| do | don't |
|---|---|
| Start from a clean `git status` | Start with your own changes uncommitted — you cannot tell yours from the AI's |
| One task per session; say "don't change anything yet" when you want analysis | "Work on the invoices" for three weeks |
| Ask "did you run it?" and "what would have failed?" | Accept "it should work" |
| Run a control: the same test on the unchanged code | Chase a third theory without one |
| Read the diff line by line before you keep it | Judge by "it runs" |
| End with: open-items updated, findings in `docs\ai\`, commit, push | Leave what was learned in the chat |

## The AI and VFP code

| do | don't |
|---|---|
| Edit forms through the `.sc2`, with `sc2edit` and a round-trip build | Edit a `.sc2` that does not match its `.scx` |
| Declare a new form method (`*m:`) and property (`*p:` + value) | Copy only the `PROCEDURE` body |
| Tight diffs: change what needs changing, keep the formatting and comment style | Let the AI "tidy" files it was not asked to touch |
| Fix a shared library or base class when that is the right place — with your yes | Work around a base-class bug in fifty forms; or change `Libs\` without asking |
| Put comments inside method bodies | Put a comment on the `PROCEDURE` line (it is lost) |
| `m.name` for variables in shared routines | Trust an unqualified name when a table is open |
| Check every `SQLEXEC` return value | Expect `ON ERROR` to catch a failed `SQLEXEC` |
| `SET XACT_ABORT ON` in a batch with its own transaction | Assume a failed statement stops the batch |

## Headless runs

| do | don't |
|---|---|
| A watchdog on every run; stop only the VFP you started | Kill every `vfp9` — one of them is the developer's |
| `ON ERROR` writing to the result file, through a PUBLIC or `#DEFINE` path | Reference a LOCAL in the `ON ERROR` expression |
| Delete the old result file before the run | Read a stale result as a fresh one |
| One headless VFP at a time | Run probes in parallel |
| Ask the developer to close a file VFP has locked | Stop their VFP to free it |

## Safety

| do | don't |
|---|---|
| Ask before anything hard to undo: deleting, overwriting, pushing, writing outside the project | Treat permission once as permission always |
| Production: `SELECT` only, with permission each time, naming the database and what is read | Run a fix script on production "to save time" |
| Keep client data outside the repo | Put client names, figures or screenshots of real records in commits or public docs |
| Keep passwords out of git and off the command line | Pass a password as a `sqlcmd` argument |

## Writing for the user

| do | don't |
|---|---|
| Messages speak to the user about *their* data, in plain words | Mention internal names, other databases or other customers in a message |
| Explain a short code where it first appears | Assume the reader knows what `FIL` or `R7` means |
