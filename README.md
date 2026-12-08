# pillpuck

**Tap to log: Taken?**

A parametric 3D-printable puck for round pill bottles with an NFC tag inside. Put the bottle in it (or slip it over the lid), tap your phone after taking your meds, and let your phone or smart home keep track.

![pillpuck with NFC tag](images/photo_tag.jpg)

| On the bottle | Empty | Renders |
|---|---|---|
| ![on bottle](images/photo_on_bottle.jpg) | ![empty](images/photo_empty.jpg) | ![renders](images/overview.png) |

**Customize and print it on MakerWorld:** [makerworld.com/en/models/3776293](https://makerworld.com/en/models/3776293)

## Features

- Fits any round bottle: diameter, clearance, height and wall are adjustable
- Two modes: **base** (bottle stands in it) or **cap** (slips over the lid)
- NFC pocket for standard sticker tags (NTAG213/215, 25 mm by default)
  - `open`: pocket in the floor, the bottle covers the tag, no print pause
  - `embedded`: closed pocket, insert the tag during a print pause
- Label on the side wall (default "Taken?", any text or none)
- Symbol: capsule, pill or none, raised or engraved
- No brand names or drug names on the part, so it stays discreet on a shelf

## Bill of materials

| Part | Qty | Notes |
|---|---|---|
| NFC sticker tag, 25 mm, NTAG213/215 | 1 | [Bambu Lab NFC Tag Sticker XD001](https://eu.store.bambulab.com/products/nfc-tag-sticker) or [generic tags on Amazon](https://link.amazon/B0dj5cAQH). Up to 0.6 mm thick for the default pocket |
| PLA or PETG filament | ~15 g | For both plates; print profile in `examples/` uses PETG on an H2D |

Thicker tags (e.g. Bambu XD002 with adhesive) need a deeper pocket: raise `nfc_depth`.

## Quick start

1. Measure the outer diameter of your bottle (or lid for cap mode) with calipers.
2. Open `pillpuck.scad` in [OpenSCAD](https://openscad.org) or the MakerWorld Parametric Model Maker.
3. Set `bottle_diameter`, pick `mode`, adjust the label, export STL.
4. Print, put in the NFC tag, done.

## Presets

`pillpuck.json` holds ready-made parameter sets (OpenSCAD: Customizer panel, dropdown at the top):

| Preset | Fits |
|---|---|
| Base 40 mm bottle | Bottle with 40 mm body, stands in the puck |
| Cap 39 mm lid (12 mm high) | Push-and-turn child-proof lid, 39 mm × 12 mm, rim 9 mm so it stays clear of the bottle |

Ready STLs for both are in `examples/`, plus `pillpuck_base_cap_H2D.3mf`, a Bambu Studio project with both plates (H2D, PETG). Measure your own bottle anyway, sizes vary.

In cap mode a snug fit lets you push and turn the lid through the cap, a loose one means you take the cap off first. Tune `clearance` to taste.

## Parameters

| Parameter | Default | Notes |
|---|---|---|
| `bottle_diameter` | 40 | Outer diameter of the bottle or lid in mm |
| `clearance` | 0.3 | Gap all around, raise if too tight |
| `mode` | base | `base` or `cap` |
| `rim_height` | 12 | Side wall height above the floor |
| `wall` | 2.4 | Side wall thickness |
| `floor_thickness` | 2.4 | Must fit the NFC pocket |
| `chamfer` | 0.8 | Edge chamfer |
| `nfc_diameter` | 25 | Tag diameter |
| `nfc_depth` | 0.6 | Tag thickness incl. room |
| `nfc_mount` | open | `open` or `embedded` |
| `nfc_bottom_skin` | 0.6 | Material below an embedded tag |
| `label` | Taken? | Empty string for no text |
| `icon` | capsule | `capsule`, `pill`, `none` |
| `text_size` | 0 | 0 = automatic |
| `font` | Liberation Sans:style=Bold | Any installed font |
| `label_style` | raised | `raised` or `engraved` |
| `label_depth` | 0.6 | Height or depth of label and symbol |
| `cap_top_icon` | true | Engraved symbol on the top in cap mode |

## Printing

- Print floor down, no supports needed in either mode.
- PLA or PETG, 0.2 mm layers, 3 walls.
- Embedded tag: in your slicer add a pause at the first layer above `nfc_bottom_skin + nfc_depth` (default: 1.2 mm), drop the tag in, resume. Avoid metal-backed tags, they don't read through plastic well.
- Label in a second color: use a filament change at the layer where the label starts, or paint it.

## NFC ideas

Write the tag with any NFC app (e.g. NFC Tools) or use it directly:

- **Home Assistant:** scan the tag in the companion app, trigger an automation on `tag_scanned`, e.g. set an `input_datetime` "last taken" and send a reminder if it wasn't scanned by a certain time.
- **iOS Shortcuts / Android Tasker:** personal automation on NFC tag, log to a note, calendar or spreadsheet.
- **No smart home:** write a URL to a simple log form.

## Notes

This is a convenience tool, not a medical device. Don't rely on it as the only way to track your medication.

Check `clearance` with a short test print first, bottle diameters vary between manufacturers and batches.

## License

[CC BY-NC-SA 4.0](LICENSE) © 3DJupp. Remix and share freely, non-commercial, same license.
