# 🧪 Latch Creep Test

> **TL;DR**: Two TPU latches stay closed on a test crate and get measured after 24 hours and after 8 days. After 24 hours they are about 0.3mm longer than the control latches would explain, which is half of their stretch. The measurement after 8 days is still open.

## 📌 What

Measures how much a closed TPU latch lengthens over time, compared with control latches that are never mounted.

## 🤔 Why

A closed latch is stretched by about 0.6mm. Whatever part of that stretch becomes permanent is lost as tension. No long-term data was found for printed TPU 95A, see [join-crates-with-tpu-latches-and-splice-bars](../../docs/decisions/join-crates-with-tpu-latches-and-splice-bars.md).

## 🔧 How

| Condition | Value |
|---|---|
| Latch | Version 5 from [draft 14](https://github.com/kellerlabs/assets/blob/main/homeracker/models/crates/drafts/14-round-ribs/seam.scad), 27.8mm long in the model |
| Material | Bambu Lab TPU 95A HF |
| Print | 3 walls, 100% infill, rectilinear pattern |
| Crate | [Draft 07](https://github.com/kellerlabs/assets/blob/main/homeracker/models/crates/drafts/07-test-print/seam_test.scad), one latch on each side |
| Room | About 22 °C, 38% humidity |
| Start | 2026-12-29 |

At every measurement:

1. Shake and twist the closed crates and note whether anything rattles or moves.
2. Open the latch and measure its total length right away. TPU recovers once the load is gone.
3. Measure the control latches at the same time.
4. Close the latch again.

## 📊 Results

Total length in mm:

| Latch | Start (2026-12-29) | 24 h (2026-12-30) | 8 days (2027-01-06) |
|---|---|---|---|
| A, mounted | 27.49 | 27.77 (+0.28) | |
| B, mounted | 27.37 | 27.79 (+0.42) | |
| Control 1 | 27.39 | 27.41 (+0.02) | |
| Control 2 | 27.34 | 27.42 (+0.08) | |

The change in the control latches shows what comes from the material settling and from the caliper. Only the change beyond that counts as creep.

After 24 hours the mounted latches grew by 0.35mm on average and the control latches by 0.05mm, which leaves 0.3mm of creep. The control latches moved by up to 0.08mm, so differences of that size are measuring error.

The crates still hold together without rattling when shaken. Twisted by hand, they move slightly against each other.
