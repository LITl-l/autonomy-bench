{
  description = "autonomy-bench: how far coding agents get unattended, graded by hidden graders";

  inputs = {
    # Pinned revs: a toolchain bump changes what the graders measure, so it is a
    # deliberate edit here, never a side effect of `nix flake update`.
    nixpkgs.url = "github:nixos/nixpkgs/9de57ddbd4f8f6001f08020a2db0187e2e499888";
    # pi-coding-agent, the second agent the bench drives.
    pi.url = "github:lukasl-dev/pi.nix/5eef1a0661f54a09e6befda59e57f26875566dcc";
  };

  outputs = { self, nixpkgs, pi, ... }:
    let
      # The bench drives bwrap, util-linux and a Linux sandbox: Linux only.
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [ pi.overlays.default ];
      };
    in
    {
      # The bench selftest drives fixtures through the real run -> grade ->
      # record -> report path. It needs only the bench's own runtime, not
      # the agent toolchains in the devShell, so the check stays cheap.
      # patchShebangs: the sandbox has no /usr/bin/env, and the graders exec
      # each solution's `./run` directly, as they would an agent's.
      # runCommandCC: the T4 reference is C and is built by the selftest.
      checks.${system}.bench-selftest = pkgs.runCommandCC "bench-selftest"
        {
          src = ./bench;
          nativeBuildInputs = [ pkgs.jq pkgs.util-linux ];
        } ''
        mkdir source
        cp -R "$src" source/bench
        chmod -R u+w source
        patchShebangs source/bench
        cd source
        bash bench/selftest
        touch "$out"
      '';

      # The only place the bench's verifiers and the agents' toolchains exist:
      # the bench assumes no global python or node.
      devShells.${system}.default = pkgs.mkShell {
        name = "autonomy-bench";
        packages = with pkgs; [
          jq
          z3
          hyperfine
          bubblewrap
          # Claude Code's Bash sandbox (bench part P0) needs socat beside bwrap on Linux.
          socat
          coreutils
          util-linux
          (python3.withPackages (p: [ p.z3-solver p.pyyaml p.jsonschema p.hypothesis ]))
          go
          rustc
          cargo
          # The T4 grader's formatter/linter verdicts; without one on PATH the
          # verdict for that language is null (gofmt and go vet ship with go).
          rustfmt
          clippy
          ruff
          shfmt
          shellcheck
          nodejs
          gcc
          llama-cpp
          # The second agent the bench drives (bench/llm/llm pi-run).
          pi-coding-agent
        ];
      };

      formatter.${system} = pkgs.nixpkgs-fmt;
    };
}
