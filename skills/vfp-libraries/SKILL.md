---
name: vfp-libraries
description: Proven open-source Visual FoxPro libraries to use instead of writing new code - JSON, XML, CSV, Excel xlsx, SQL Server bulk copy, e-mail, REST, .NET bridge, encryption, regular expressions, dates and time zones, PDF, barcodes and QR codes, charts, high-DPI forms, ribbon, error handling, logging, parallel processing, unit tests, IDE tools, deployment. Use it whenever a VFP task needs one of these, before writing a parser, a mail sender, an API wrapper or any general-purpose class yourself.
---

# Use a community library before writing new code

1. Read the kit's `docs/14-community-libraries.md` (or the project's copy in
   `docs/ai/`). Find the need in its tables.
2. If the project already has a library for it (look in `Libs\` and
   `docs/ai/`), use that one - do not add a second JSON parser or mail class.
3. If a listed library fits, tell the developer which one, what it needs
   (pure VFP, .NET, a DLL), its licence, and where it comes from (the original
   repository linked there). Adding it to the project is the developer's
   decision.
4. Write new code only when nothing fits - and say why nothing fitted.

Never download a library from a mirror or bundle, and never add a compiled
DLL / FLL / EXE whose source and origin are not known.
