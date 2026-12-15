# Technical audit

Static review only; no Studio runtime execution.

Fixed: deprecated widget API, settings encoding and read-back, edit-mode guards, layout ordering, redundant rollback.

Open risks: scanner heuristics and caps, broad asset scan scope, settings concurrency, backup truncation and single-version retention, external references in clones, no Luau syntax or behavioral CI tests, no runtime validation. Prioritize modular rules, fixture tests, bounded scanning, versioned backups and unified UI. Do not claim release readiness until tested.
