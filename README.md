# autonomy-bench

A benchmark for how far coding agents (Claude Code, pi) get on a task left
unattended. Each task under `bench/tasks/<T>/` ships a skeleton the agent works in
and a hidden grader it is denied access to; `bench/run` starts an agent on a task,
grades the result, and appends a row to `bench/results/`. `bench/parts/` holds the
setting changes ("parts") under trial, and `bench/results/decisions.jsonl` records
which were adopted or rejected and on what evidence.

Split out of [LITl-l/dotfiles](https://github.com/LITl-l/dotfiles) at
`dc49388e4e35` without history; the history up to the split lives there under
`autonomy/`.

## Running

Linux (x86_64) with Nix flakes enabled.

```sh
nix develop                 # the verifiers and agent toolchains; nothing is installed globally
nix flake check             # runs the bench selftest (fixtures only, no agent, no network)
nix develop -c bench/run --agent claude --task T0 --rep 1 --parts none
                            # one run; flags and env are documented at the top of bench/run
```

## Limits of a fresh clone

- **T5 does not run.** It is a "repo" task: its workspace is a clone of the source
  repository named in `bench/tasks/T5/repo.json`, which is a local path on the
  machine the bench was built on. Point `src` at your own copy to run it.
- **`plugin_rev` is `null`.** Each results row records the revision of the agent
  plugin that lives in the dotfiles repo; outside that checkout there is no such
  plugin, so the field is `null`. It is kept so that rows stay comparable with the
  ones recorded before the split.

## License

MIT — see [LICENSE](LICENSE).
