# State and persistence

SpotlightController owns the active sequence and its style snapshot. SpotlightStore supplies synchronous main-actor closures for completion, skip and opt-out. Its UserDefaults factory scopes keys by namespace. Its ephemeral factory always allows another run. A rejected start returns false. During a run the controller delivers events and a finish reason.

Read [the integration guide](../../Documentation/Guide.md) for missing targets, identity and sequencing. The models are hand-written. The library has no backend, generated DTOs or database migration.
