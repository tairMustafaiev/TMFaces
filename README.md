# TMFaces

Personal watch faces for the Garmin fēnix 8 Pro 47 mm. The faces use native drawing calls and the native watch face editor.

## Start

Prepare the tools as shown in [docs/setup.md](docs/setup.md). Then run these commands in this directory:

```sh
make doctor               # examine the tools
make build FACE=Starter   # build a debug file
make run FACE=Starter     # show the face in the simulator
make test FACE=Starter    # run the unit tests in the simulator
make device FACE=Starter  # build the release file for the watch
make store FACE=Starter   # build the package for the Connect IQ Store
```

To copy the release file to the watch, follow [docs/install.md](docs/install.md). To add a face, follow [docs/new-face.md](docs/new-face.md). To publish a face, follow [docs/store.md](docs/store.md).

## Faces

| Name | Content |
| --- | --- |
| `Starter` | A small template with the time and two data fields. Copy it to make a new face. |
| `Horizon` | The name on the watch and in the store is Digital Horizon. Nine values, a sun arc, a step arc, a battery line, four color themes, and four font styles |

To use a different face in the commands, change the value of `FACE`.

## Structure

| Path | Content |
| --- | --- |
| `faces/` | One project for each watch face |
| `barrels/FaceKit/` | The library that all faces share |
| `docs/` | Setup, installation, battery rules, and the steps to add a face |
| `openspec/` | Specifications and change plans |
