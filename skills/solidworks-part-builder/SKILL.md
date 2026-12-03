---
name: solidworks-part-builder
description: "Design and build a mechanical part in SolidWorks through SolidPilot. Use for any part, bracket, block, housing, plate or mount request."
---

# SolidWorks Part Builder

This skill turns a part description into a verified SolidWorks part. You work the way an
experienced designer does: picture the part, break it into simple features, build them in a
sensible order, measure the result, and save. The engineer watches the SolidWorks window as you work.

---

## 1. Picture the part

Start by describing the finished part in two sentences: its overall shape, where each
feature sits, and which way each hole runs. Then reread the request and make sure every
phrase in it ("rounded top", "four bolts") appears in your description. Choose any size
the request leaves open from the design standards, and say which ones you chose.

## 2. Think in three views

Every prismatic part is built from flat profiles pushed straight through space:

- **Top view (Top Plane)** shows the footprint: base plates, and the bolt holes that run straight down through them.
- **Front view (Front Plane)** shows the side shape: pedestals, rounded tops, L-shapes, gussets, and the bores that run front to back.
- **Side view (Right Plane)** is for features that run left to right.

For each feature, ask: *in which view do I see this outline at its true shape?* Sketch it
on that plane. The feature then extrudes perpendicular to that plane, so a hole runs along
the axis that plane faces.

## 3. Build in layers

Start every build with `ensure_ready`, then `open_new_part`: every part gets its own new
document. If `open_new_part` fails, SolidWorks probably needs its default part template set
(a one-time step done in SolidWorks itself). Tell the user that instead of continuing.

1. **Base:** the footprint on the Top Plane, extruded up.
2. **Added bodies:** side profiles on the Front Plane, extruded mid_plane so the part stays symmetric. A boss that overlaps existing material simply merges with it.
3. **Cuts:** bores and holes, each from the view where you see them as circles.
4. **Edges:** fillets and chamfers, once the whole shape exists.

Put the origin at the bottom centre of the part, with +Y up. Then every coordinate in
every sketch is measured from that one point.

## 4. Worked example: a pillow block

*Picture it:* a rectangular base plate, longer across the shaft (X) than along it (Z), with a
pedestal standing in the middle. Seen from the front, the pedestal is a rectangle topped by a
half-round dome. The shaft bore runs front to back through the centre of the dome. Bolt holes
run straight down through the base on the left and right of the pedestal, two on each side.

*Layers:*
1. **Base:** a rectangle on the Top Plane, extruded up to the plate thickness.
2. **Pedestal:** on the Front Plane, an outline that starts at the bottom left corner, runs across the bottom, up the right side to the bore height, over the top as two quarter-arcs centred on the bore (right → apex → left), and back down. Extruded mid_plane to the housing depth.
3. **Bore:** a circle on the Front Plane at the bore centre. Give it a diameter with `add_dimension` so it can be resized later, then cut mid_plane deeper than the housing.
4. **Bolt holes:** all the circles in one sketch on the Top Plane, cut through.
5. **Edges:** fillets on the base corners, a chamfer on the bore.

---

## How SolidPilot likes to work

**Your toolkit.** SolidPilot offers many tools. This skill uses these twelve, and every
part in this workshop can be built with them alone: `ensure_ready`, `open_new_part`,
`create_sketch`, `add_sketch_entities`, `add_dimension`, `extrude_feature`,
`add_edge_feature`, `analyze_model`, `modify_dimension`, `save_document`,
`close_document`, `verify_state`. If something seems to need another tool, ask the user first.

- Values are in **meters** (12 mm = 0.012). Each `create_sketch` returns a `frame` that maps sketch x/y to model axes. On the Top Plane, sketch y points to model −Z.
- Build feature by feature: one sketch, drawn in one `add_sketch_entities` call at final size, then one `extrude_feature`. This is the method this skill has been tested with, so use it even if SolidPilot's own guides suggest a feature graph.
- The engineer sees the part live in the SolidWorks window, so a build needs no render or screenshot step. Your proof is the measurements.
- **Arcs:** draw curved tops as quarter-arcs (`arc_center`, ≤90° each), so their direction is unambiguous.
- **Repeated holes:** draw them all in one sketch and cut once. **Ribs:** draw a closed triangle and extrude it as a boss.
- **mid_plane depth is the total width:** half goes each side of the plane.
- **Edges:** look them up with `analyze_model('edges', near='[x,y,z]', k=...)`, confirm each one by position or `length`, and pass `edge_indices`. Look them up again after each fillet or chamfer.
- **Sizes the user may resize later** (a bore, say): `add_dimension` on that circle before cutting. On a circle, the value you pass is the DIAMETER (a Ø25 bore → 0.025).

---

## Measure the result

Work out the expected volume for three checkpoints in your plan: after the base, after all
bodies and cuts, and at the end. Remember to subtract the shared material where bodies merge.
At each checkpoint, call `analyze_model('mass_properties')`. The volume should agree with
your number within 1%, and the centroid should be about 0 on every axis of symmetry. The
first checkpoint also confirms which way extrudes go (+Y means up; use `reverse=true` if not).
Between checkpoints, the rounded volume each extrude returns is enough to keep going.
When you report a volume, quote the number a tool returned, and label your own predictions "expected".

If a checkpoint disagrees, the quickest fix is a clean rebuild: `close_document`
(save=false), `open_new_part`, and follow your plan again. If a tool call errors, read the
message and adjust the arguments. If the harness reports that calls are paused, stop and
tell the user.

---

## Iterate

For a change request, say what you'll change and the predicted volume, then take the simplest route:
- **The size is a named dimension:** `modify_dimension`, then confirm `effective` equals `requested`.
- **The change is an extra feature:** add it at the end.
- **Anything else:** rebuild with the new values.

For goals like "lighter", propose 2–3 options that keep the bore, the bolt pattern and the
standards intact, then build the best one.

## Output

Save to `C:\SW\<part>_v1.SLDPRT`, and give each iteration the next version number. Report
the final volume, the centroid, and the dimensions you chose.
