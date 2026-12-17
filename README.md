# autonomy-bench

A benchmark for how far coding agents (Claude Code, pi) get on a task left
unattended. Each task under `bench/tasks/<T>/` ships a skeleton the agent works in
and a hidden grader it is denied access to; `bench/run` starts an agent on a task,
grades the result, and appends a row to `bench/results/runs.jsonl` (local, not
committed). `bench/parts/` holds optional setting changes ("parts") a run can enable,
and `bench/report` renders the rows as markdown tables.

## Prerequisites

- Linux (x86_64) with Nix flakes enabled. The verifiers and the pi toolchain come from
  the flake's devShell (`nix develop`); nothing is installed globally.
- For `--agent claude`: Claude Code (`claude`) and **`fleet`** on `PATH`. `fleet` is
  `scripts/fleet` from [LITl-l/dotfiles](https://github.com/LITl-l/dotfiles); `bench/run`
  dispatches claude sessions with it and stops early if it is missing.
- For task T5: network access to clone https://github.com/LITl-l/anysteno, and a
  cargo registry at `~/.cargo/registry` (or `BENCH_CARGO_REGISTRY`).

## Quick start

```sh
nix develop                 # the verifiers and agent toolchains
nix flake check             # runs the bench selftest (fixtures only, no agent, no network)
nix develop -c bench/run --agent claude --task T0 --rep 1 --parts none
                            # one run; needs fleet on PATH (see Prerequisites)
nix develop -c bench/report # tables from bench/results/runs.jsonl
```

Flags and environment variables are documented at the top of `bench/run`.

## Where runs live

Each run gets a fresh workspace under `${XDG_CACHE_HOME:-~/.cache}/autonomy-bench/`
(override with `BENCH_WS_ROOT`). The agent is denied the graders and reference
solutions under this checkout and that workspace base; list any other checkout of
this bench in `BENCH_EXTRA_ROOTS` (colon-separated absolute paths) to deny its graders
too.

Results recorded before this layout used different deny roots, so their `--parts none`
settings are not byte-identical to the ones rendered now.

`harness_rev.plugin_rev` in each row is `null` unless `BENCH_PLUGIN_REV` names the
revision of the agent plugin the session ran with.

## License

MIT — see [LICENSE](LICENSE). `bench/trs-v2/` is a vendored copy of
[LITl-l/trs](https://github.com/LITl-l/trs) (MIT); see its README.
