# homebrew-tap

The Homebrew tap for every `coilyco` CLI. One tap to add, and each
tool installs by name from there. macOS and Linux.

## Install

The tap name predates the move into the `coilyco` org, so brew cannot resolve the
URL from it. Spell it out once:

```sh
brew tap coilyco-flight-deck/tap https://github.com/coilyco/homebrew-tap
```

Then install whichever tools you want:

```sh
brew install coilyco-flight-deck/tap/umbra
brew install coilyco-flight-deck/tap/agent-compose
brew install coilyco-flight-deck/tap/aos
```

`brew upgrade` picks up new versions once an upstream release lands its bump
here. Windows users take the same tools from the sibling
[scoop-bucket](https://github.com/coilyco/scoop-bucket).

## What is in the tap

- [`umbra`](Formula/umbra.rb) - generates a standalone guarded CLI from KDL
  policy plus a committed lock, with no hand-written Go. From
  [umbra](https://github.com/coilyco/umbra). Installed as
  `specgen` before the driver took its framework's name.
- [`agent-compose`](Formula/agent-compose.rb) - composes the role, doctrine,
  and skill context an agent harness loads. Also installs `acompose`. From
  [treehouse-servers](https://github.com/coilyco/treehouse-servers), which is private.
- [`aos`](Formula/aos.rb) - the agent runtime composition root. Also installs
  `aoscompose` and `aosward`. From
  [agentic-os](https://github.com/coilyco/agentic-os).

Every formula downloads and checksum-verifies a tagged release binary. None
builds from source, so no toolchain is required to install.

## How a version bump lands here

An upstream repo cuts a tag, and its own release pipeline commits the matching
formula to this repo's `main`, with fresh release-asset URLs and per-platform
checksums. `agent-compose` is still bumped by hand
([build notes](docs/homebrew-build.md)). Once the bump lands, `brew upgrade` sees it.

This tap holds no release pipeline. It is only ever the write target for the
upstream ones, so an agent working here does not hand-edit a version pin to
race ahead of the pipeline. Install and test logic in a formula is owned here
and is fine to edit.

## Commands

Dev verbs live in the [`justfile`](justfile). Run `just` alone to list them,
and `just audit` to run `brew audit --strict` across the tap.

## See also

- [AGENTS.md](AGENTS.md) - agent-facing operating rules.
- [docs/FEATURES.md](docs/FEATURES.md) - inventory of what ships today.
- [docs/homebrew-build.md](docs/homebrew-build.md) - build-time notes (GOPROXY bypass).
- [.ward/ward.yaml](.ward/ward.yaml) - catalog metadata only.
