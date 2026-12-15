# Refraction model

Glassy's glass shader parameter tuning follows the rounded-rect SDF
refraction model from Kyant0/AndroidLiquidGlass
(https://github.com/Kyant0/AndroidLiquidGlass), Apache License 2.0:
refraction concentrated in an edge band (refractionHeight), displacement
following a circular profile (circleMap), gradient direction from the
rounded-rect SDF, optional chromatic dispersion at the rim.

Glassy's GLSL implementation is its own (GNOME Shell / Cogl); no Kotlin
or AGSL code is copied. Parameter mapping: displacement_scale ~
refractionAmount, profile_shape_n ~ circleMap profile, chroma_strength
~ dispersion, glass-lens-inward ~ depthEffect.
