---
name: example-design-standards
description: "Our shop's design standards for machined brackets, blocks and housings. Use whenever designing or changing a SolidWorks part, together with solidworks-part-builder."
---

# Design Standards

Apply these rules whenever you pick or change a dimension. solidworks-part-builder covers how to build the part; this skill covers what good dimensions look like.

## Rules
- Bolt clearance holes: M6 → Ø6.6, M8 → Ø9, M10 → Ø11.
- Edge distance: measured from the hole CENTRE to the nearest outside edge, at least 1.5× the hole diameter (Ø9 → 13.5 mm).
- Minimum wall thickness is 6 mm, and that includes the wall around a bore.
- Base plates are at least 10 mm thick.
- Rib thickness = 0.8× the pedestal side-wall thickness, measured from the bore to the outside face.
- Fillet outside vertical corners at R3. Chamfer bores 1 mm.
- Bolt holes go fully through. Keep a clear zone of 2× the hole diameter around each hole, all the way up, for the bolt head and wrench. Nothing may overhang a hole.
- No overhangs anywhere: walls blend straight or tangent into a rounded top (castable and machinable from one side).

## When rules conflict with the request
A dimension the user states explicitly wins. Tell the user which rule it breaks.
Otherwise every rule is met. If your design can't meet one, change the design (a bigger plate, say) until it does.

## Check
After the build, list each rule and the measured value that shows it was met.

## Report
Show the dimensions you chose, which rule drove each one, and any rule you had to break.
