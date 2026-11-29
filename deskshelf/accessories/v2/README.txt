DESK RAIL ACCESSORIES V2 — A01 / A02 / A03
=========================================
Fits original freestanding 21 mm oak dowel system: 70 mm centre spacing,
74.5 mm centre height, 85 mm rail top, nominal 21.55 mm accessory bores.
X = towards user, Y = up, Z = along rails in OpenSCAD assembly.
All dimensions in mm. All STLs contain single components, normalized to bed.

A01 FRONT MOUNT (open laptop, usable keyboard)
Print 2 each arm_rear, arm_front, arm_lower. Arms are identical.
Clamp each rear arm over both rails with lower clamp underneath, using
3 M4 x 40 bolts, nuts, washers per arm. Use recessed socket-head bolts.
Join front extension to rear arm at the half-width lap with 2 M4 x 40
bolts, washers, nuts per arm. Support foot is integrated in extension.
The two half-width laps slide together with their flat faces in contact.
Space arms to suit laptop width (about 230 mm centres for a 326 mm laptop).
Add thin felt to pad and rubber feet. Laptop base rear edge near x=80,
front edge near x=307 (retaining lip). Nominal slope 5 degrees. Base depth
234 mm assumed; confirm physical fit and adjust CAD if necessary. The foot
must sit on the desk, not float. Notebook bay is open between the arms.
Do not remove the feet or rely on rail friction for cantilever loading.

A02 CLOSED LAPTOP DOCK (two slots, long edges perpendicular to rails)
Print 1 each dock_rear, dock_lower, dock_front; 2 or more cable_comb;
optional 2-4 spacers of the chosen thickness. The two stations support the
long bottom edge of each closed laptop, standing upright. The back edge
of laptop may be near x=-20, front near x=306; orient ports as appropriate.
Rear station clamps both rails with six M4 x 40 bolts/nuts/washers.
Front station sits on desk via integrated foot, joins rear station at a
horizontal lap: four M4 x 25 bolts/nuts/washers. Check foot contact.
28 mm nominal slots; U-shaped inserts reduce gap to ~23.4, 19.4 or 15.4 mm
for 2, 4, or 6 mm spacers respectively, before padding. Choose actual fit
with felt; don't force the laptop. Insert spacers with U opening upwards.
Keep cooling vents, hinges and ports clear; follow laptop manufacturer's
closed-lid operation guidance. Cable combs hook under an oak rail and are
retained with reusable ties through/around saddle; do not use as strain
relief for laptop power connectors. Allow slack and unplug before moving.

A03 FRONT-OPENING DRAWER
Print 2 runner, 2 runner_cap, 1 drawer. Fit each runner below rails with cap
above and three M4 x 40 bolts/nuts/washers. Space runners 107 mm centre to
centre (101 mm clear between inner guide walls); adjust for sliding fit.
Drawer approx 100 wide x 112 deep x 30 high, plus handle. Bottom rests on
runner lips. Rear stops built in. Insert drawer from front, then install
one short M3 screw through a runner's 2.6 mm pilot into the drawer side
slot as a travel stop. Choose screw length/washer so only ~1-2 mm enters
slot, does not bind or protrude hazardously; remove screw to remove drawer.
Travel approximately 60 mm. Light stationery only; don't pull down on it.

PRINTING / VALIDATION
PETG recommended; 0.24-0.28 mm layers, 4-5 walls, 20-30% infill to start.
Structural parts supplied with side-profile orientation. Review bridging
at horizontal bores, bolt holes and dock slots; rotate or use local support
if required. Drawer prints open-side up. Individual parts fit a 220 mm
cube. No packed plate supplied: arrange by accessory in slicer. No physical
fit/load tests or slicer material estimate performed. Dry-fit hardware,
check rail supports, fit non-slip pads, test with dummy loads including
one laptop only and repeated drawer/keyboard operation. Do not use any
accessory that rocks, shifts, cracks or tips; add rail restraint if needed.
OpenSCAD: set part="assembly" for illustrative layout (foundation supports
not shown); each module can be exported separately with part selection.
