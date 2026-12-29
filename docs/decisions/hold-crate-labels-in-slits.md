# 📋 Hold Crate Labels in Slits

## 📌 Status

**Accepted**: 2026-12-29

## 🤔 Context

- [Crates](../../models/crates/README.md) need labels that can be swapped and stay on during transport.
- Rims close every field between the ribs at the top and bottom, so a plate can't slide in from above.
- Crates have many labels, so each one has to be cheap.

## 🔧 Decision

- The foot of a 2mm plate stands in a 4mm deep slit in the rib below, flush with the wall.
- The slit has 0.2mm of tolerance. Its bottom millimeter has only 0.1mm from front to back, so friction and gravity hold the plate.
- The part of the plate beside the foot rests on the rib's 45 degree slope, which keeps wide plates level.
- Edges that stand upright on the print bed are rounded, and the slit's front ends in a flat 0.4mm ledge, so nothing bulges into the fit.
- Foot and height are the same on every plate. Only the width varies, up to 0.1mm away from the stations.
- All four sides get slits by default, one parameter turns them off.

### ❌ Alternatives

- **3x1mm magnets in plate and wall**: two magnets per label are expensive, need gluing with the right polarity and put a boss on the wall.
- **Slits as wide as the field**: each field width needs its own plates.

## 📊 Consequences

- ✅ A label costs only filament.
- ✅ Any plate fits any slit with room for its width, on crates and wall extensions.
- ✅ Plates stay clear of the splice bar's lock pin.
- ⚠️ The grip depends on how accurately printer and filament hit 0.1mm. It isn't test-printed yet.
- ⚠️ Sides of 1 Gridfinity unit have no space for a label.
