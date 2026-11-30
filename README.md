# okf-sandbox

A public sandbox twin of [savvy-web/okf](https://github.com/savvy-web/okf), Savvy Web's repository of OKF knowledge bundles. It exists to dogfood mounted bundles with [okfit](https://github.com/spencerbeggs/okfit) against a real repository with a merge queue.

**Nothing here is real knowledge.** Every bundle is a test bundle, nothing private belongs here, and the repository will be deleted when the work is done.

## Layout

One directory per bundle at the top level, each with its own `okfit.toml` whose `[bundle] path` is `"."`. The root `okfit.toml` describes no bundle of its own: it tells a project that mounts this repository where the bundles are.

```text
okfit.toml          [bundle_set] discover = ["*/okfit.toml"]
alpha/      okfit.toml
beta/       okfit.toml
```

## Changing a bundle

Nobody pushes to `main`. Several agents write here at once, so every change goes through the merge queue:

1. Branch from `main`. `okf/<topic>` is the convention.
2. Commit. Commits must be signed.
3. Open a pull request into `main`, not a draft.
4. Run `gh pr merge --auto --squash`.

The queue tests each pull request on top of the ones ahead of it and lands them one at a time, as one squashed commit. A pull request that breaks a bundle fails the check `Validate` and does not merge; fix the branch and it queues again.

A change to `.github/**` or to a bundle's `okfit.toml` needs an approval from the team `platform-approvers`.

## Adding a bundle

`okfit init` refuses a bundle at its own root (`--bundle .`), so scaffold beside it and move the config in:

```bash
pnpm exec okfit init --bundle <name> --config-location okfit.toml
mv okfit.toml <name>/okfit.toml
```

Then set `path = "."` under `[bundle]` in `<name>/okfit.toml`. The pull request adds an `okfit.toml`, so it needs the approval from `platform-approvers`; later changes to the bundle's concepts do not.

## Validating locally

```bash
pnpm install
pnpm validate
```

This runs `okfit validate` on every bundle, as the `Validate` workflow does.

When you move `@okfit/plugin` to a new release, `pnpm install` may add that release's packages to `minimumReleaseAgeExclude` in `pnpm-workspace.yaml`. Commit that file with the lockfile, or the workflow's frozen install refuses it.

## Pull requests from forks

The repository is public, so anyone can open a pull request from a fork. `Validate` runs on it with a read-only token and no secret. Nothing merges without someone with write access asking for it.

## Where the rules live

The repository, its rulesets and its merge queue are declared in savvy-web/infra, under `tofu/github`, which is private. Change them there.
