# Add a new watch face

Each face is one directory in `faces/`. The `Makefile` finds a new face without a change. These steps use the name `MyFace` as an example.

1. Copy the Starter face: `cp -R faces/Starter faces/MyFace`.
2. Make a new application ID: `uuidgen | tr 'A-Z' 'a-z'`.
3. In `faces/MyFace/manifest.xml`, replace the value of `id` in `iq:application` with the new ID.
4. In `faces/MyFace/resources/strings/strings.xml`, change `AppName` to the name of the new face.
5. Build the face: `make build FACE=MyFace`.

If two faces have the same application ID, the watch cannot install them together.

## Add a watch model

1. Add the device ID to `iq:products` in `faces/MyFace/manifest.xml`.
2. If the ID is not in `barrels/FaceKit/manifest.xml`, add it there also.
3. Build the face for all of its models: `make build-all FACE=MyFace`.
4. Run the tests for the new model, for example `make test FACE=MyFace DEVICE=venu445mm`.

The watch must have the native watch face editor. Garmin lists these watches in the documentation of `WatchFaceConfig`.

A successful build does not prove that the face operates on the watch. Some watches do not have each drawing command, and the compiler does not report this. Thus, write a test that draws the complete face, such as `faceDrawsWithoutAnError` in `faces/Horizon/tests/HorizonViewTest.mc`.

If the watch has a different display size, it can also need a different launcher icon. The directory `faces/Horizon/resources-round-390x390` is an example.

## Change the design

- `source/StarterView.mc` contains the drawing code, the positions, and the font names.
- `defaults()` in the same file contains the default data types and the default accent color. The library supplies no default values.
- `resources/watchface-config.xml` contains the options of the native editor. A style ID in this file is an index in `STYLE_FONTS`.
- `resources/drawables/launcher_icon.png` is the icon, with 65 x 65 pixels.

Obey the drawing rules in [battery.md](battery.md).

## Change the shared library

The library is in `barrels/FaceKit/`. All faces use it, so build and test each face after a change.

If you add a module, add its annotation in two places. The first place is `barrels/FaceKit/manifest.xml`. The second place is the `base.FaceKit.annotations` line in the `monkey.jungle` file of each face. Without the second entry, the compiler does not find the module.

Run one build at a time, because parallel builds of the library can fail.
