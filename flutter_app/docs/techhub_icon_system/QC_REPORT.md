# TechHub+ icon system - QC report

1. SVG validity: 414 files parsed, 0 invalid.
2. Safe boundary / padding (>=3 px of 96 on every side): 104 icons checked, 0 issues.
3. Visual duplicates (pixel-identical): none.
4. Optical size: extents range 56-88 of 96 px; icons under 54 px extent (flag): none.
5. Stroke consistency: all UI icons use 1.75 px stroke on a 24 px grid with round caps/joins (0 exceptions).
6. 24 px legibility: icons with fewer than 25 solid pixels: none (see contact_sheets/legibility_24px.png).
7. Transparent backgrounds: opaque corner pixels in 0 of 400 sampled icon PNGs.
8. Adaptive launcher safe zone: foreground 432px, 66dp circle radius 132px, pixels outside circle: 0.
9. Monochrome themed layer: pixels outside safe circle: 0.
10. Notification icons are pure white + alpha (mdpi 24 px to xxxhdpi 96 px).
11. Logo recognisability: three-facet cube with amber plus survives to 16 px (teal nodes are dropped below 64 px); see contact_sheets/final_logo_small_sizes.png.
12. Dark theme: UI icons ship as currentColor SVG plus pre-tinted PNGs (light #243B80/#4263EB, dark #D6DEFF/#8DA2FF).
13. Google sign-in is a neutral placeholder glyph; use Google's official sign-in asset in production (branding rules).
