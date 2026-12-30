# Set up the workspace

These steps prepare a Mac to build the watch faces. Do them one time.

## Install the tools

1. Make sure that Java 11 or later is available: `java -version`.
2. Install the Garmin SDK Manager: `brew install --cask connectiq-sdk-manager`.
3. Open `/Applications/SdkManager.app`.
4. Accept the Garmin license agreement and sign in with your Garmin account.
5. Download SDK 9.3.1 and make it the current SDK.
6. In the Devices tab, download the files for each watch model of the face. To see the device IDs, run `make help FACE=Horizon`.
7. Install the `garmin.monkey-c` extension in VS Code. VS Code offers it when you open this directory.

## Make a developer key

The compiler signs each build with your developer key. Keep the key outside this repository.

If `~/.garmin/developer_key.der` does not exist, run these commands:

```sh
umask 077
mkdir -p ~/.garmin
openssl genrsa -out ~/.garmin/developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -nocrypt \
  -in ~/.garmin/developer_key.pem -out ~/.garmin/developer_key.der
```

If you lose the key, you cannot update an app that you published with it. Keep a backup in a safe place.

To use a different key file, set the `CIQ_DEVELOPER_KEY` variable.

To build in VS Code, set `monkeyC.developerKeyPath` in your user settings to the full path of the key. Do not put the path in `.vscode/settings.json`, because that file is in the repository.

## Examine the result

Run `make doctor FACE=Horizon`. The command shows `OK` for each tool, or it shows the corrective action.

If the compiler does not operate with your default Java, set `JAVA_HOME` to a different Java installation.

## Fix a simulator that does not respond

Sometimes the simulator stops after several runs, and `make test` shows `No test result after 60 seconds`. Close the simulator and run the command again. The command starts a new simulator.
