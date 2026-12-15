# Manual smoke test

Pending execution in Roblox Studio.

1. Build and install the plugin in a disposable blank place.
2. Open and close the DevKit panel via its toolbar button.
3. Add a Part with an enabled ParticleEmitter whose Rate is 150.
4. Add a disabled Script containing a while true do loop.
5. Scan and verify counts and warnings. Click a finding and verify selection.
6. Lower the emitter rate and scan again; verify the old warning disappears.
7. Verify scanning does not change or delete instances.
8. Test with a large project and record scan duration and responsiveness.

Record actual results before marking a release tested.

## Snapshot and expanded diagnostics tests (pending)
- Capture two ordinary parts, restore copies, verify originals remain and undo restores the previous state.
- Select nested objects and verify only the top-level selection is captured.
- Verify script-containing and non-archivable trees are skipped.
- Verify empty capture preserves previous snapshots and closing Studio loses them.
- Verify script warnings are advisory and check false positives in comments and strings.

## v0.4.0 tests (pending)
- Preview asset replacement in selected trees, change selection and verify Apply requires a new preview.
- Apply to disposable assets, verify only matching references change, then undo.
- In a disposable published place capture selected script sources, restart Studio, recover and compare source text. Verify originals unchanged and undo recovery.
- Verify no source backup is attempted for place ID zero.
