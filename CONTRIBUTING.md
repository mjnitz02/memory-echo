# Contributing

MemoryEcho is a personal, single-maintainer project built for exactly one user.
It's open source in case the approach helps someone, but it isn't seeking to grow
into a general-purpose product. That shapes how contributions are handled:

- **Bug reports and ideas are welcome** via [issues](https://github.com/mjnitz02/FocusEcho/issues).
- **PRs may be declined** if they don't fit the design guardrails — even if they're
  well made. Please open an issue to discuss anything non-trivial first.

## Design guardrails (non-negotiable)

These override "nice to have." See [`docs/PLAN.md`](docs/PLAN.md) for the full rationale.

1. **Capture is the #1 surface** — any friction loses the thought.
2. **Get out of the way** — anti-engagement is a feature.
3. **No settings screen** — tunables live in code (`Tuning`), never as user knobs.
4. **No hierarchy, no calendar** — one pool; "today, loosely tomorrow."
5. **Prioritization is derived**, never a manual picker.

## Development

Everything runs through [Task](https://taskfile.dev) (see [`README.md`](README.md) for the full list):

```sh
task install              # Task, prek and the pinned lint tools (needs uv)
task pre-commit-install   # git hooks: lint, format and secret scan on commit

task test-unit            # the CI gate
task lint                 # SwiftLint + SwiftFormat, rewriting files
task check                # what the CI lint job runs
```

## Before you open a PR

- `task test-unit` passes.
- `task check` passes (the pre-commit hook covers most of it).
- Keep changes focused; match the style of the surrounding code.
- Fill in the PR template.

## Environment

- macOS on **Apple Silicon** (no Intel/Rosetta support), Xcode 26+, an iOS 26.5 simulator.

## License

By contributing, you agree your contributions are licensed under the
[MIT License](LICENSE).
