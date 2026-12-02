# Build and generation

SwiftPM discovers library files in Sources/SpotlightKit and package tests at the path in Package.swift. After changing example targets or their source membership, regenerate with `xcodegen generate -s Example/project.yml` at the package root. The [README](../../README.md#run-the-example-and-tests) lists both Xcode test entry points. The manifest, example specification and test plan are repository inputs. Xcode projects, DerivedData, .build, .swiftpm and xcresult bundles are generated state.

There is no repository-owned linter configuration, pinned tool manager, CI definition or baseline update command. External release gates and translation requirements are unspecified. See the [release checklist](../../Documentation/Releasing.md).
