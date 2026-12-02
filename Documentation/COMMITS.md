# Commit message rules

Write the subject and any optional body in English. Subject format: `<type>: <description>`.

- Keep the description to 4–5 words, excluding the prefix. Start with an imperative
  verb such as `add`, `fix`, `preserve`, `simplify` or `update`.
- Use lowercase for the prefix and the first word; preserve identifier/product casing.
  Do not end the subject with a period or add emoji.
- Describe the concrete result. Avoid vague subjects such as `fix bugs`, `update files`
  or `make changes`. Add a body only when the reason, impact or validation needs detail.
- Select one prefix by the primary result of the commit. Supporting tests and docs
  follow the production change's prefix. Adding a file alone does not imply `create`.

| Prefix | Use when | Example |
| --- | --- | --- |
| `fix` | Correct existing behavior that is broken or unintended | `fix: preserve callout dismissal order` |
| `feat` | Add a user-facing capability, reusable component or public API | `feat: add custom callout support` |
| `update` | Adjust existing behavior, appearance, dependencies, configuration or tooling | `update: adjust default backdrop opacity` |
| `create` | Establish initial scaffolding, an empty target or first-time infrastructure | `create: add initial example application` |
| `refactor` | Improve internal structure while preserving observable behavior | `refactor: simplify cutout frame calculation` |
| `docs` | Change documentation only | `docs: clarify tour persistence rules` |
| `test` | Add or update tests, fixtures or references only | `test: cover missing target timeout` |
| `style` | Change source formatting, whitespace or import order only | `style: apply consistent Swift formatting` |
| `revert` | Intentionally undo an earlier change; identify the original commit in the body | `revert: restore previous scroll behavior` |

Use `feat` for features. Reserve `create` for initial setup; a new component uses
`feat`, and new coverage in an existing test target uses `test`. Visual UI changes
use `fix`, `feat` or `update` according to their purpose; `style` means source
formatting. Choose the more specific `fix` or `feat` before the broader `update`
when their definitions apply.

These naming rules do not authorize staging, committing, pushing, tagging or
publishing. Existing owner-approval requirements remain in force.
