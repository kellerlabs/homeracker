# 📋 Hold Crate Labels in Slits

## 📌 Status

**Accepted**: 2026-12-31

## 🤔 Context

- [Crates](../../models/crates/README.md) need labels that can be swapped and stay on during transport.
- Rims close every field between the ribs at the top and bottom, so a plate can't slide in from above.
- Crates have many labels, so each one has to be cheap.

## 🔧 Decision

- The foot of a 2mm plate stands in a 5mm deep slit in the rib below, flush with the wall.
- The foot is one closed loop, like on a lock pin: two sides, round turns and a wide dome that rises when the sides move in. It is 1.2mm thick, three lines.
- The slit's ends are hollow by 0.4mm, the loop's sides bulge by the same amount and run parallel to them, so the plate clicks in.
- The slit has 0.3mm of tolerance in width and thickness.
- The crate only has the hollow. The spring and its wear are on the label, which is cheap to replace.
- The foot has a 0.4mm chamfer at its lower front edge, which leads it into the slit. A chamfer all around would cost the loop its first layer, together with the slicer's elephant foot compensation.
- The plate has a 1mm chamfer at its back top edge, so it can be lifted out of the slit below the upper rib of a 6 unit extension.
- The part of the plate beside the foot rests on the rib's 45 degree slope, which keeps wide plates level.
- Edges that stand upright on the print bed are rounded, and the slit's front ends in a flat 0.4mm ledge, so nothing bulges into the fit.
- Foot and height are the same on every plate. Only the width varies, up to 0.1mm away from the stations.
- All four sides get slits by default, one parameter turns them off.

### ❌ Alternatives

- **3x1mm magnets in plate and wall**: two magnets per label are expensive, need gluing with the right polarity and put a boss on the wall.
- **Slit that narrows towards its bottom**: the plate wedges in, but the grip came from the seam. Slits that differ by 0.1mm didn't grip in the expected order.
- **Two open springy arms**: they click in, but their free tips print badly.
- **Thinner loops**: a 0.84mm loop shakes loose, a 1mm loop only clicked into one of three equal slits.
- **Thicker loop**: a 1.6mm loop goes in well but is very hard to get out.
- **Slits as wide as the field**: each field width needs its own plates.

## 📊 Consequences

- ✅ A label costs only filament.
- ✅ Any plate fits any slit with room for its width, on crates and wall extensions.
- ✅ Plates stay clear of the splice bar's lock pin.
- ✅ Plates in basic and matte PLA fit slits in basic and matte PLA, in any combination.
- ⚠️ The loop wears when a plate is changed many times. A worn plate slides in without a click, and several hard knocks upside down shake it loose.
- ⚠️ Sides of 1 Gridfinity unit have no space for a label.
