# Screenshot backdrops

Drop a photograph in this folder to use it as the camera feed in the listing
screenshots, in place of the drawn scene.

## Naming

| File | Used by |
| --- | --- |
| `scene.jpg` | every shot that has no file of its own |
| `premium.jpg` | the `premium` shot only |
| `laser.jpg` | the `laser` shot only |
| `corner-pulse.jpg` | the `corner-pulse` shot only |
| `glass.jpg` | the `glass` shot only |
| `detection-boxes.jpg` | the `detection-boxes` shot only |

`.jpg`, `.jpeg`, and `.png` all work. A per-shot file wins over `scene`.

Then regenerate:

```sh
flutter test tool/generate_screenshots.dart --update-goldens
```

With no file here the generator falls back to the drawn scene, so a fresh
clone still works.

## What makes a good one

- Portrait, at least 780x1688, so it is not upscaled. The image is cropped to
  fill the frame from the centre, the way a camera feed fills a viewfinder.
- A real code in the shot, roughly centred, sized to sit inside the scan
  frame. The frame covers the middle of the screen.
- Keep the lower third quiet. The result panel and toolbar sit there, and
  they are translucent: busy detail behind them is still visible through the
  blur and makes the text harder to read.
- Something with light in it. Glass shows whatever sits behind it, so a flat
  dark photo blurs to a flat dark panel and the effect disappears.

## Before you commit one

These files ship inside the published archive, so:

- Use a photo you took or are licensed to redistribute. A stock image under a
  restrictive licence is not safe to publish here.
- Check there is nothing identifying in frame: faces, names, addresses,
  screens, documents, number plates.
- Keep each file under about 400 KB. The whole package archive is near 1 MB
  already, and large images push it up quickly.

## Detection boxes

The `premium`, `glass`, and `detection-boxes` shots draw boxes around codes at
fixed coordinates in `tool/generate_screenshots.dart`, in a 1000x1600 space.
They were placed to match the drawn card. With your own photo the boxes will
not line up until you move those corner values onto the code in your image.
