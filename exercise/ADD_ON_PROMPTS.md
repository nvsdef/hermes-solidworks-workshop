# Add-on prompts — what's safe with part-builder + SolidPilot

Run these after a successful build. Mark each one PASS/FAIL on the model you'll use on the day.

## Tier 1 — one edit, low risk (route 1: modify_dimension)
- "Make the base 15 mm thick."  *(verified)*
- "Change the bore to Ø30."  *(verified — needs the bore dimensioned when it was built)*
- "Make the pedestal 30 mm deep instead of 40."
- "Increase the corner fillets to R6."
- "Make the ribs 6 mm thick."

## Tier 2 — open-ended, good demo (agent chooses)
- "Make it about 15% lighter without changing the bore, the bolt pattern, or breaking the standards."
- "Make it stiffer without adding more than 5% mass."
- "It's aluminium 6061. What does it weigh? Get it under 0.5 kg."

## Tier 3 — new feature (route 2)
- "Add a 3 mm deep counterbore for M8 socket heads on the mounting holes."
- "Add a Ø6 grease hole from the top of the dome down to the bore."
- "Pocket the underside of the base to save weight, keeping 10 mm walls."

## Tier 4 — rebuild (route 3), slower but should work
- "Switch to M10 bolts." (hole size and position follow the standards)
- "Make the base 140 mm long."

## Avoid in the live demo (known SolidPilot gaps)
- Drawings with auto-dimensions: `auto_dimension_drawing` puts every dimension in the wrong view, and none can be moved or deleted.
- Circular patterns: `create_pattern` builds one body while reporting many.
- STL export straight after a build writes a stub file. STEP export is fine.
- Assemblies: placement offsets are unreliable.

## Prompt pattern that works
Goal + constraints + a measurable target:
"Make it lighter" → "Make it ~15% lighter; keep the bore, the bolt pattern and every standard."
