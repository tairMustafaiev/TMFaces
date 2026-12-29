# Commands for all watch faces. Select a face with FACE=<directory name in faces/>.

SDK_VERSION := 9.3.1
DEVICE      := fenix8pro47mm
FACE        ?= Starter
TEST_TIMEOUT ?= 60

CIQ_DEVELOPER_KEY ?= $(HOME)/.garmin/developer_key.der
CIQ_HOME := $(HOME)/Library/Application Support/Garmin/ConnectIQ
SDK      := $(shell cat "$(CIQ_HOME)/current-sdk.cfg" 2>/dev/null)

ifdef JAVA_HOME
export PATH := $(JAVA_HOME)/bin:$(PATH)
endif

FACES    := $(notdir $(patsubst %/monkey.jungle,%,$(wildcard faces/*/monkey.jungle)))
JUNGLE   := faces/$(FACE)/monkey.jungle
MONKEYC   = "$(SDK)/bin/monkeyc" -d $(DEVICE) -f $(JUNGLE) -y "$(CIQ_DEVELOPER_KEY)" -w

.PHONY: help doctor face-exists build run test device store simulator clean

help:
	@echo "make doctor               examine the toolchain"
	@echo "make build  FACE=Starter  build a debug file"
	@echo "make run    FACE=Starter  show the face in the simulator"
	@echo "make test   FACE=Starter  run the library tests and the face tests"
	@echo "make device FACE=Starter  build the release file for the watch"
	@echo "make store  FACE=Starter  build the package for the Connect IQ Store"
	@echo "make clean                delete the build output"
	@echo "Faces: $(FACES)"

doctor:
	@fail=0; \
	bad() { echo "MISSING  $$1"; echo "         $$2"; fail=1; }; \
	java=$$(java -version 2>&1 | sed -n '1s/[^"]*"\([0-9]*\).*/\1/p'); \
	if [ "$${java:-0}" -ge 11 ]; then echo "OK       Java $$java"; \
	else bad "Java 11 or later" "Install Java, or set JAVA_HOME to a Java 11+ installation."; fi; \
	sdk=$$("$(SDK)/bin/monkeyc" --version 2>/dev/null | sed -n 's/.*version: *\([0-9.]*[0-9]\).*/\1/p'); \
	if [ "$$sdk" = "$(SDK_VERSION)" ]; then echo "OK       Connect IQ SDK $$sdk"; \
	else bad "Connect IQ SDK $(SDK_VERSION) (found: $${sdk:-none})" "Open SdkManager.app, download SDK $(SDK_VERSION), and make it the current SDK."; fi; \
	if [ -d "$(CIQ_HOME)/Devices/$(DEVICE)" ]; then echo "OK       Device files $(DEVICE)"; \
	else bad "Device files $(DEVICE)" "Open SdkManager.app, select the Devices tab, and download fenix 8 Pro 47mm."; fi; \
	if [ -r "$(CIQ_DEVELOPER_KEY)" ]; then echo "OK       Developer key $(CIQ_DEVELOPER_KEY)"; \
	else bad "Developer key $(CIQ_DEVELOPER_KEY)" "Make a key as shown in docs/setup.md, or set CIQ_DEVELOPER_KEY."; fi; \
	exit $$fail

face-exists:
	@if [ ! -f "$(JUNGLE)" ]; then \
	  echo "There is no face with the name '$(FACE)'. Available faces: $(FACES)"; exit 1; fi

build: face-exists
	@mkdir -p build
	$(MONKEYC) -o build/$(FACE).prg

device: face-exists
	@mkdir -p build/device
	$(MONKEYC) -r -O 2p -o build/device/$(FACE).prg
	@echo "Copy build/device/$(FACE).prg to GARMIN/APPS on the watch."

# The package contains a build for each product in the manifest, so there is no -d option.
store: face-exists
	@mkdir -p build/store
	"$(SDK)/bin/monkeyc" -e -r -O 2p -f $(JUNGLE) -y "$(CIQ_DEVELOPER_KEY)" -w -o build/store/$(FACE).iq
	@echo "Upload build/store/$(FACE).iq to the Connect IQ Store."

simulator:
	@pgrep -f "ConnectIQ.app/Contents/MacOS/simulator" >/dev/null || { "$(SDK)/bin/connectiq"; sleep 5; }

# monkeydo stays connected while the face runs, so it runs in the foreground. Stop it with Ctrl-C.
run: build simulator
	"$(SDK)/bin/monkeydo" build/$(FACE).prg $(DEVICE)

# The test build of a face includes the tests of the library. barreltest cannot build the
# library, because it does not permit ComplicationSubscriber.
# monkeydo exits with 1 for a pass and for a failure, so only the PASSED summary counts.
# On a timeout, perl stops the process group, because monkeydo starts a separate Java process.
test: face-exists simulator
	@mkdir -p build/test
	$(MONKEYC) -t -o build/test/$(FACE).prg
	@perl -e '$$t = shift; $$p = fork; if (!$$p) { setpgrp; exec @ARGV } \
	  $$SIG{ALRM} = sub { kill "KILL", -$$p; print "No test result after $$t seconds.\n" }; \
	  alarm $$t; waitpid $$p, 0' $(TEST_TIMEOUT) \
	  "$(SDK)/bin/monkeydo" build/test/$(FACE).prg $(DEVICE) -t > build/test/$(FACE).log 2>&1; \
	cat build/test/$(FACE).log; \
	grep -q '^PASSED (' build/test/$(FACE).log || { \
	  echo "The tests failed. If there is no test result, close the simulator and try again."; exit 1; }

clean:
	rm -rf build
