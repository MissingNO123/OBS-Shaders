# OBS Shaders
Shaders that can be used with the [obs-shaderfilter](https://github.com/exeldro/obs-shaderfilter) plugin.

Most of these are made for personal use so they might not work the way you expect them to

## RoundedCorners

Rounds the corners of a source. That's it.
<details>
  <summary>Details</summary>

  Change the corner roundness and edge softness from filter parameters.

  I got so incredibly pissed off seeing a vibecoded shader that doesn't work and that was my whole motivation to just write the thing from scratch because it's so incredibly easy to do without AI.  
</details>

## Shrink

Scene transition that shrinks/grows the scene from a specified position/size to another specified position/size
<details>
  <summary>Details</summary>

  Looks really cool when transitioning from a full-screen scene to one that has that scene as a PiP window. Coordinates are in pixel values which you can get from the source's transform (Ctrl+E)

  Change the `uniform float2 uv_size = float2(2560, 1440);` at the top of the file to your canvas resolution. I'll find a way to fix that some day.
</details>