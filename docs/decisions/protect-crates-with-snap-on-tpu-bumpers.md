# 📋 Protect Crates with Snap-on TPU Bumpers

## 📌 Status

**Accepted**: 2026-12-31

## 🤔 Context

- [Crates](../../models/crates/README.md) are carried around. The rigid bottom rim of the lowest one takes every shock when a stack is put down.
- In a HomeRacker frame, the lowest crate rests on rails with its bare bottom rim.
- Any crate can become the lowest one when a stack is reordered.

## 🔧 Decision

- The bumper is a loose part in TPU that snaps over the bottom rim. The crate needs no changes for it.
- A 1mm lip reaches over the rim and is interrupted at the closing stations, where the ribs stand on the rim.
- The bumper is 0.2mm smaller than the rim on each side. It grips and doesn't wiggle.
- Shrinkage is a parameter, because it varies between filaments. The default of 0.3% is measured on TPU for AMS: 66.10mm and 66.01mm on a part designed with 66.26mm.
- The bumper comes off before a crate goes into a frame.

### ❌ Alternatives

- **0.1mm gap to the rim**: goes on and off too easily and wiggles.
- **Same size as the rim**: goes on well, with a little play left.
- **Bumper that stays on in the frame**: the rails would have to fit crates with and without it.

## 📊 Consequences

- ✅ One bumper serves a whole stack and can be replaced on its own.
- ⚠️ Taking it off needs some effort, one corner after the other.
- ⚠️ Only the sizes for 1 x 1 and 2 x 2 Gridfinity crates are tested. On the largest crate, a shrinkage that is off by 0.1% changes the width by 0.3mm.
