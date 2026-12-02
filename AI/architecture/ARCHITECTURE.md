# Targets

SpotlightKit is a SwiftPM library for iOS 16 and later. Core owns the tour lifecycle, persistence boundary and layout. Model defines sequences, steps and shapes. Config holds behavior and appearance. View bridges SwiftUI anchors, window geometry and UIKit presentation.

The Example app creates a window and imports SpotlightExampleUI. That module depends on the local SpotlightKit package and owns the sample screen, preset and step content. The package has no dependency on either example target. See the [package manifest](../../Package.swift) and [example project specification](../../Example/project.yml).
