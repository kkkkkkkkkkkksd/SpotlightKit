# State and persistence

SpotlightController owns the active sequence and its style snapshot. SpotlightStore supplies synchronous main-actor closures for completion, skip and opt-out. Optional per-step progress and screen stages use SpotlightCheckpointStore to save a step ID when the tip opens or when the user advances, according to SpotlightProgressMode. The UserDefaults factory scopes checkpoints and outcomes by namespace. The ephemeral store shares checkpoints in memory across controllers using that store instance and allows replay after completion or skip. A rejected start returns false. During a run the controller delivers events and a finish reason.

Read [the integration guide](../../Documentation/Guide.md) for missing targets, identity and sequencing. The models are hand-written. The library has no backend, generated DTOs or database migration.
