PSX Surfaces 05 - Surface Details & Decals (Free Sampler)
by the_Atr0city - https://the-atr0city.itch.io

8 PS1-style transparent decals.

WHAT'S INSIDE
  decal_128/   decals at 128 x 128 px (use these first)
  decal_256/   the same decals at 256 x 256 px, for big walls and floors
  index.csv    every decal with its group, transparency type and source

Every decal is a PNG with 1-bit transparency, centred on a square and trimmed to its content. Colour is reduced to
a 24-colour palette with 15-bit colour and 4x4 ordered (Bayer) dithering, like PS1 textures.
Two kinds of transparency (see index.csv):
  1-bit cutout     crisp edges: road markings, manholes, graffiti, cracks, leaves, bullet holes
  dithered 1-bit   soft stains (leaks, blood, scorch) use a 4x4 screen-door pattern instead of real alpha, the
                   way PS1 games faked transparency. It needs no alpha blending, so it sorts correctly everywhere.

ENGINE SETUP
  Godot 4:  Decal node (albedo texture) or a quad with a material: Transparency = Alpha Scissor (threshold 0.5),
            Filter = Nearest.
  Unity:    URP Decal Projector, or a quad with an Alpha Clipping material (threshold 0.5). Filter Mode = Point.
  Unreal:   Deferred decal material, Blend Mode = Masked, opacity from the alpha channel. Texture Group = 2D Pixels.
  Blender:  Image Texture, Interpolation = Closest, Alpha into the shader's Alpha, Blend = Alpha Clip / Dithered.

HOW THEY WERE MADE
Leaks, stains, road markings, manholes, leaves, foliage, police tape and the graffiti cluster come from real CC0
decal scans (ambientCG). Rust and grime streaks are CC0 leak scans tinted rust and soot. Cracks, blood, handprints,
bullet holes, scorch, footprints, tire tracks and the graffiti words are drawn by a script. No image-generation AI
was used. The processing was done with AI assistance (Claude), as stated on the itch.io page.

Made to sit on top of PSX Surfaces 01-04 and the PSX Millbrook horror asset packs on the same itch page.

LICENSE: see LICENSE.txt
