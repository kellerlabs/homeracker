# 📋 Join Crates with TPU Latches for Transport and Splice Bars for Permanent Joints

> **TL;DR**: TPU latches are consumables for joints that open often. Joints that stay closed get a rigid splice bar with a lock pin. There is no data yet on how fast latches wear. Test latches are printed in TPU 95A with 3 walls and 100% infill in a rectilinear pattern.

## 📌 Status

**Accepted**: 2026-12-29

## 🤔 Context

- Stacked [crates](../../models/crates/README.md) need a joint that opens quickly for transport. Wall extensions need one that stays closed for months or years.
- The crate itself has no moving parts, so a broken joint costs a small reprint and the crate survives.
- A latch pulls the crates together because it is stretched by 6-7% when closed. Stretched TPU loses tension over time.

## 🔧 Decision

Every closing station on a crate takes either connector:

| Connector | Material | Use |
|---|---|---|
| 🔴 Latch | TPU 95A | Transport, frequent opening and closing |
| 🟣 Splice bar + lock pin | Rigid filament | Wall extensions and other joints that stay closed |

The splice bar has no built-in stretch, and the weight of a stack rests on the crate rims. It carries load only while the stack is lifted.

### 🧱 Cradle

The cradle at the bottom of a crate interrupts both ribs, which makes it the weakest spot of the wall. A 1.2mm side wall on each rib continues past it. Lowest section modulus of a 42mm wide strip of wall around one station, a measure of its bending strength:

| Cradle | Section modulus |
|---|---|
| Open to the sides | 9 mm³ |
| Open, slope above it 1mm lower | 14 mm³ |
| 0.8mm side walls | 41 mm³ |
| **1.2mm side walls** | **61 mm³** |

The side walls shorten the bar of latch and splice bar from 19mm to 16mm.

### 📉 Tension loss at 23 °C

BASF publishes creep curves for two injection-molding TPUs [1]. The loss at a constant 5% stretch, read off the diagrams and relative to the tension after 1 hour:

| Held for | TPU 85A | TPU 64D |
|---|---|---|
| 1,000 h (6 weeks) | ~20% | ~35% |
| 100,000 h (11 years) | ~35% | ~55% |

- 95A lies between the two in hardness, so its loss is estimated to lie between them too.
- Extruded TPU 82A filament lost 46% of its stress in a relaxation test at 1% stretch [2].
- No long-term data was found for printed TPU 95A.

### ❌ Alternatives

- **TPU latches everywhere**: they lose tension in joints that stay closed.
- **Splice bars everywhere**: every opening means pushing out a lock pin.
- **Hinged or screwed latches**: they add moving parts or hardware to the crate.

## 📊 Consequences

- ✅ One crate design covers both uses, and connectors can be swapped at any time.
- ✅ A latch that has lost tension stays shut, because its tooth sits in a groove of the pocket.
- ⚠️ Latches have to be replaced. Their service life is unknown, a [creep test](../../models/crates/latch-creep-test.md) is running.
- ⚠️ Heat speeds up permanent deformation. The compression set of a printable TPU 95A is 34% at 23 °C, 60% at 55 °C and 70% at 70 °C [3]. Closed latches don't belong in a hot car.
- ⚠️ Rigid filament creeps under constant load too. Printed PLA dropped to 56% of its datasheet stiffness after a week of bending [4]. Lock pins are squeezed in their holes, so they can loosen.

## 📚 References

All checked 2026-12-29.

1. [BASF, Elastollan Material Properties](https://basf.com/dam/jcr:b36f0d83-b60b-35d8-8dab-35f7f0795b37/basf/www/kr/documents/ko/product/Elastollan_Material%20Properties.pdf), p. 20-21, Fig. 30 and 31
2. [Viscoelastic Behaviour of Flexible Thermoplastic Polyurethane Additively Manufactured Parts](https://pmc.ncbi.nlm.nih.gov/articles/PMC8309542/), section 3.1
3. [Prusament TPU 95A datasheet](https://3d.nice-cdn.com/upload/file/prusament-tpu-95a-technical-data-sheet%5B0%5D.pdf)
4. [Fischbach and Weinberg, Effect of physical aging on the flexural creep in 3D printed thermoplastic](https://arxiv.org/pdf/2302.11240), section 4
