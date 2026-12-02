# Example screen

There is one screen in [SpotlightExampleUI](../../Example/Modules/SpotlightExampleUI/SpotlightExampleView.swift). Its state, controls, private helpers and style preset live together. The public initializer lets the separate example app create it. The screen owns a controller through @Spotlight and starts a sequence from a button. It declares targets and attaches the presentation modifier to a common ancestor. No screen factory registration is required.
