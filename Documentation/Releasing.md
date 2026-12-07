# Releasing SpotlightKit

## Repository layout

A versioned Swift package is distributed from its own Git repository. Place the package contents at the repository root:

```text
SpotlightKit/
├── Package.swift
├── README.md
├── CHANGELOG.md
├── Sources/SpotlightKit/
├── Example/
│   ├── App/
│   ├── Modules/SpotlightExampleUI/
│   ├── project.yml
│   └── Tests/
│       ├── SpotlightUnitTests/
│       ├── SpotlightHostingTests/
│       ├── SpotlightUITests/
│       └── TestPlans/
└── Documentation/
```

`Package.swift` must be at the root of the repository being added as a remote dependency. Publish only the package contents and documentation. Generated Xcode projects, build products, simulator logs, local IDE state, and enclosing workspace files are excluded by `.gitignore`.

The package remote is [kkkkkkkkkkkksd/SpotlightKit](https://github.com/kkkkkkkkkkkksd/SpotlightKit). The project uses the `main` branch during development. See the README for the current license status.

## Version rules

Use semantic tags in `MAJOR.MINOR.PATCH` form:

| Change | After 1.0 | Before 1.0 |
| --- | --- | --- |
| Compatible fix | Patch release | Patch release |
| Compatible new API | Minor release | Minor release |
| Breaking API change | Major release | Minor release, explicitly documented |

During `0.x`, prefer a next-minor or exact dependency requirement. After a stable `1.0`, a next-major requirement is appropriate when compatible updates are desired.

```swift
// Updates within 0.0.x
.package(url: "https://github.com/kkkkkkkkkkkksd/SpotlightKit.git", .upToNextMinor(from: "0.0.2"))

// Reproducible selection of one published version
.package(url: "https://github.com/kkkkkkkkkkkksd/SpotlightKit.git", exact: "0.0.2")

// Once a stable 1.0.0 actually exists: compatible updates below 2.0.0
.package(url: "https://github.com/kkkkkkkkkkkksd/SpotlightKit.git", from: "1.0.0")
```

SwiftPM resolves versions from semantic Git tags. See the [official dependency documentation](https://docs.swift.org/swiftpm/documentation/packagemanagerdocs/addingdependencies/).

## Cut a release

For each subsequent release, use a new version and tag the reviewed release commit:

```sh
# Verify the repository and working tree before creating a tag.
git remote -v
git status --short
git tag --list

# Set version to the intended new tag before running these commands.
: "${version:?Set version to a new semantic version}"
git tag -a "$version" -m "SpotlightKit $version"
git push origin "$version"
```

Ensure the release commit is also present on the intended remote branch. Do not move an already published tag; issue a new version for a correction.

## Checklist

- [ ] The package is at the standalone repository root.
- [ ] The distribution license is selected and its file is included.
- [ ] README repository URLs and installation versions match the intended release.
- [ ] `Unreleased` changes are moved into a dated version entry in `CHANGELOG.md`.
- [ ] Package unit tests and example hosted/UI tests pass on the supported baseline.
- [ ] The example builds without any enclosing application or private dependencies.
- [ ] Documentation links and screenshots work from a clean checkout.
- [ ] Documentation and assets contain no client names, private URLs, credentials, or account data.
- [ ] The release commit and annotated tag are pushed to the package remote.
- [ ] A separate consumer resolves the published tag and imports `SpotlightKit`.

## Package versions versus tour versions

A package tag versions the library API. A scenario ID versions application-owned guidance. These are independent:

```swift
SpotlightSequence(id: "workspace.introduction.v1") {
    SpotlightStep(target: Target.workspace, message: "Your workspace")
}
```

The same namespace and scenario ID retain their recorded progress when the application or package is updated, as long as the local defaults remain available. Use a new scenario ID to deliberately replay revised guidance.
