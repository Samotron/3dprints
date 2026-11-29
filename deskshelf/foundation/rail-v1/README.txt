DESK RAIL V1 — 21 mm oak / 70 mm centres
======================================
Original design, millimetres. For Flashforge Adventurer 5M (220 x 220 mm).

FOUNDATION
- Cut one 2400 mm dowel into two 1190 mm lengths, allowing for saw kerf.
- Print four support.stl, or foundation_plate.stl (contains four).
- Bore nominal 21.45 mm. Print fit_test.stl first; measure the actual wood.
- Slide all four supports onto both dowels. Suggested left-edge positions
  along the dowels: 8, 365, 770, 1162 mm (20 mm wide supports).
  Reposition to suit the laptop bay and other accessories; avoid long spans.
- Rail centre height 74.5 mm; wood top 85 mm; centres 70 mm.
- Support footprint 125 mm deep, 89.725 mm high, 20 mm wide.
- Rubber pads under the supports. If needed, pre-drill small radial pilot
  holes and use short screws to keep the supports from migrating on the wood.
  No screw holes are pre-modelled in the foundation.

LAPTOP ADD-ON (two 14-inch HP EliteBook 840 G5 envelopes)
- Print two each: clamp_top, clamp_bottom, front_foot and spacer2.
  laptop_plate.stl contains these eight parts. spacer4 is optional.
- Hardware: six M4 x 35 mm socket-head screws (length excludes head),
  six M4 nuts and washers under the nuts; thin felt/rubber; nonslip foot pads.
- Place two upper mounts over the rails, near the left end, spaced to suit
  the laptop and avoid vents. Insert the lower clamp halves from below;
  three screws per mount through the top into the lower half, with nuts
  underneath. Tighten evenly, by hand, without crushing the print or dowels.
- The upper mount includes a 24 mm nominal slot, tilted 5 degrees backwards,
  and a sloped pad for the rear portion of the front laptop base.
- Fit a U-shaped spacer into each rear slot if needed (spacer2 gives ~19.35 mm
  internal gap; spacer4 ~15.35 mm, before felt). Choose after measuring the
  lower laptop chassis. Do not force a tight slot or obscure vents/ports.
- ONLY use rear cradle if laptop can naturally open nearly flat; do not
  force the hinge. Lower chassis goes in slot, screen upwards. Check screen
  clearances and rearward stability with dummy loads before using laptops.
- The primary laptop base sits on the rear pads and separate front feet.
  Position each front foot so its retaining lip sits just ahead of the front
  laptop edge. Feet are not rigidly connected to rails: use nonslip pads,
  verify that they cannot shift during typing or laptop removal. The feet
  avoid a cantilever and leave the centre open for notebooks.
- Nominal keyboard slope 5 degrees; rear support about 95 mm, front about
  75 mm. Approximate total assembly depth 369 mm, excluding cables and
  actual screen overhang. Screen and base CAD are illustrative only.
- Add a thin retention strap to rear laptop if there is any risk of lifting
  or accidental dislodgement; do not obstruct ventilation.

PRINTING
- PETG recommended for structural parts. 0.24-0.28 mm layers, 4-5 walls,
  25% infill as a starting point. Supplied orientation prints on the side;
  review small horizontal bolt holes/counterbores in slicer; support may be
  needed there depending on bridging performance. Do not use a large brim
  on foundation_plate (217.73 mm square); split jobs if slicer needs margin.
- Laptop plate fits 204.34 x 205.35 mm. Individual parts can be duplicated
  and arranged manually. Fit test and alternative spacer are separate.
- STL geometry was checked for watertightness, connected part count and
  overall dimensions. No physical load tests, slicer estimates or actual
  laptop/dowel measurements were performed. Test stability with dummy loads
  including rear laptop alone; do not use if the assembly rocks or tips.
- OpenSCAD source includes assembly preview and individual component exports.
