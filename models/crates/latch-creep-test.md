# 🧪 Latch Creep Test

> **TL;DR**: Two TPU latches stay closed on a test crate and get measured after 24 hours and after a week. The test is running, there are no results yet.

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

1. Open the latch and measure its total length right away. TPU recovers once the load is gone.
2. Measure the control latches at the same time.
3. Close the latch again.

## 📊 Results

Total length in mm:

| Latch | Start (2026-12-29) | 24 h (2026-12-30) | 1 week (2027-01-05) |
|---|---|---|---|
| A, mounted | 27.49 | | |
| B, mounted | 27.37 | | |
| Control 1 | 27.39 | | |
| Control 2 | 27.34 | | |

The change in the control latches shows what comes from the material settling and from the caliper. Only the change beyond that counts as creep.
