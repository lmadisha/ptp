# Assets

- `logo.svg`: full logo.
- `icon-simple.svg`: source of the app icon.

## Rebuilding the app icon

Both targets use one 1024 × 1024 sRGB PNG with no alpha channel. Xcode makes the other sizes.

```bash
qlmanage -t -s 1024 -o /tmp icon-simple.svg   # remove the SVG's clip-path first
magick /tmp/icon-simple.svg.png -background '#0E1726' -alpha remove -alpha off \
  -colorspace sRGB -strip PNG24:AppIcon.png
cp AppIcon.png ../../PTPApp/Assets.xcassets/AppIcon.appiconset/
cp AppIcon.png ../../PTPWatch/Assets.xcassets/AppIcon.appiconset/
```
