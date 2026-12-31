# ⚙️ CI Overview

## 🚦 PR Gate

Every PR runs one pipeline, [`ci.yml`](ci.yml). Branch protection on `main` requires `check-results`, which fails when any job failed or was cancelled, and `validate-title`. A path-filtered job that did not run counts as passed, so it is required exactly when it applies. See [gate-prs-with-a-single-check-results-job](../../docs/decisions/gate-prs-with-a-single-check-results-job.md). A PR may merge while behind `main`, and Renovate rebases only on conflict, see [rebase-renovate-branches-only-on-conflict](../../docs/decisions/rebase-renovate-branches-only-on-conflict.md).

```mermaid
flowchart LR
    pr([PR push]) --> dc[detect-changes]
    pr --> pc[pre-commit]
    dc -->|cmd/scadm, scadm.json| it[integration-tests]
    dc -->|scadm, scadfmt sources| mt[mutation-tests]
    dc -->|cmd/scadfmt, scadm.json| sf[scadfmt-tests]
    dc -->|setup-openscad action| so[test-setup-openscad]
    dc -->|models, scadm| vm[validate-models]
    dc -->|site, configurator, models| web[web]
    pr -->|Renovate OpenSCAD nightly| ag[scadfmt-agent]
    pc & it & mt & sf & so & vm & web & ag --> cr{{check-results}}
    cr -->|green| merge([merge / Renovate automerge])
    pr2([PR push or title edit]) --> title[validate-title] -->|green| merge
```

Each box inside the gate is a workflow file called through `workflow_call`. Its path filter lives in `detect-changes`, not in the file. `validate-title` stays outside: it must rerun on title edits, and rerunning the whole gate on every PR edit (Renovate rewrites PR bodies constantly) is too costly.

### 🌐 Network Resilience

A mirror or DNS outage on the runner fails every job that downloads at that moment. Two measures narrow that:

- `setup-openscad` installs its system packages from cached `.deb` files, see [System package cache](../actions/setup-openscad/README.md#system-package-cache).
- Every other apt call retries a failed download five times (`Acquire::Retries`). That covers Playwright's system dependencies in `web.yml`, which Playwright installs through apt itself.

Runner images are pinned (`ubuntu-26.04`, `windows-2025`) and Renovate proposes the next release. GitHub still refreshes a pinned image about weekly; the pin fixes the OS release only. The `os` matrix in [`integration-tests.yml`](integration-tests.yml) is outside Renovate's reach and is bumped by hand.

### ➕ Adding a PR Job

1. Give the workflow an `on: workflow_call` trigger, no `pull_request` paths of its own.
2. Add a filter to `detect-changes` in `ci.yml` if it only runs for some paths.
3. Call it from `ci.yml` with the permissions it needs.
4. Add it to the `needs` of `check-results`. A job missing there is not required.

## 📋 Workflows

| Workflow | Triggers | Does |
|---|---|---|
| [`ci.yml`](ci.yml) | PR | Runs the PR gate above |
| [`pre-commit.yml`](pre-commit.yml) | `ci.yml`, push to `main` | All pre-commit hooks: linters, unit tests, flatten validation |
| [`validate-pr-title.yml`](validate-pr-title.yml) | PR, incl. title edits | Conventional Commits title, since PRs are squash-merged. Required directly |
| [`integration-tests.yml`](integration-tests.yml) | `ci.yml` | `scadm` CLI integration tests on ubuntu and windows. See [TESTING.md](../../TESTING.md#integration-tests) |
| [`mutation-tests.yml`](mutation-tests.yml) | `ci.yml`, Monday 03:00 UTC, manual | `mutmut` on changed `scadm` and `scadfmt` functions per PR, one PR comment with a section per package; weekly full run per package to Discord and its badge. See [TESTING.md](../../TESTING.md#mutation-testing) |
| [`scadfmt-tests.yml`](scadfmt-tests.yml) | `ci.yml` | `scadfmt` integration tests against the pinned OpenSCAD (canary, and same AST for formatting-only `.scad` changes) and unit tests on windows; Linux unit tests run in pre-commit. See [TESTING.md](../../TESTING.md#scadfmt-tests) |
| [`scadfmt-agent.yml`](scadfmt-agent.yml) | `ci.yml`, Renovate OpenSCAD nightly PR only | When OpenSCAD's grammar changed, a Claude agent adapts scadfmt; the workflow tests and pushes its patch, then `human-review` waits for approval. See [below](#-scadfmt-agent-setup) |
| [`scadfmt-e2e.yml`](scadfmt-e2e.yml) | `scadfmt-e2e` label | Probes the scadfmt agent flow end to end on any PR. Not part of the gate. See [below](#-scadfmt-agent-setup) |
| [`test-setup-openscad.yml`](test-setup-openscad.yml) | `ci.yml` | Input matrix of the `setup-openscad` composite action and its [system package cache](../actions/setup-openscad/README.md#system-package-cache) |
| [`validate-models.yml`](validate-models.yml) | `ci.yml` | Renders every model with OpenSCAD and runs the [crate checks](../../models/crates/README.md#-testing) |
| [`web.yml`](web.yml) | `ci.yml`, push to `main`, `e2e-probe-failure` label | Configurator and site lint, tests, build and Playwright E2E |
| [`preview.yml`](preview.yml) | PR, `deploy-preview` label | Publishes a site preview at `/preview/pr-<number>/`. Not part of the gate |
| [`pages.yml`](pages.yml) | Push to `main`, manual | Deploys homeracker.org with all live previews |
| [`release-please.yml`](release-please.yml) | Push to `main` | Opens and updates release PRs from Conventional Commits |
| [`automerge-release.yml`](automerge-release.yml) | Monday 06:00 UTC, manual | Merges the open release PR, which cuts the release |
| [`publish-scadm.yml`](publish-scadm.yml) | `scadm-v*` release, manual | Publishes `scadm` to PyPI |
| [`publish-scadfmt.yml`](publish-scadfmt.yml) | `scadfmt-v*` release, manual | Publishes `scadfmt` to PyPI |
| [`coverage-badge.yml`](coverage-badge.yml) | Push to `main` touching `cmd/scadm` or `cmd/scadfmt`, manual | Publishes the `scadm` and `scadfmt` coverage badges |

## 🔑 GitHub App Setup

The release and automerge workflows need a GitHub App, because pushes and PRs made with the default `GITHUB_TOKEN` do not start further workflows. The app needs:

- Contents: Read & Write
- Pull Requests: Read & Write

Both workflows request exactly these two via `permission-*` inputs. A permission added to the app later also needs its matching input in both workflows.

Repository secrets:

1. `RELEASES_APP_ID`: the GitHub App ID
2. `RELEASES_APP_PRIVATE_KEY`: the GitHub App private key

## 🤖 scadfmt Agent Setup

[`scadfmt-agent.yml`](scadfmt-agent.yml) keeps scadfmt in step with the OpenSCAD nightly. See [agent-adapts-scadfmt-to-openscad-nightly](../../docs/decisions/agent-adapts-scadfmt-to-openscad-nightly.md).

```mermaid
flowchart LR
    pr([Renovate nightly PR]) --> gate{grammar changed?}
    gate -->|no| ok([automerge])
    gate -->|yes| agent[agent, read-only] --> verify[verify, no token: allowlist, tests]
    verify -->|no change| ok
    verify -->|red| human([comment: take over])
    verify -->|green| push[publish: push as scadfmt-agent] --> review[human-review environment] -->|approved| ok
```

It needs, once:

1. Repository secret `CLAUDE_CODE_OAUTH_TOKEN` from `claude setup-token` (Claude Pro or Max). Renew it when it expires.
2. Environment `scadfmt-review` (Settings → Environments) with you as required reviewer. Without it, `human-review` passes on its own.
3. A GitHub App of its own for the agent, separate from the releases app, so each credential can be rotated or revoked alone. Only an app push starts CI on the agent's commit. Install it on this repo only, with one permission: Contents: Read & Write, and no webhook. Store it as the organisation secrets `KELLERLAB_AGENT_APP_ID` (the app's client ID) and `KELLERLAB_AGENT_SECRET_KEY` (its private key), shared with this repo.
4. Org secret `DISCORD_USER_ID_KELLERVATER` with the maintainer's Discord user ID. A failed run then pings them in the CI channel through `DISCORD_CI_WEBHOOK_URL`, next to the PR comment. Without it, the message names `@kellervater` without a ping.

### 🧪 E2E Probe

The agent path only runs on a Renovate PR with a grammar change. To test it on any PR from this repo, add the `scadfmt-e2e` label. [`scadfmt-e2e.yml`](scadfmt-e2e.yml) then runs the whole flow in probe mode:

- **Gate:** the current nightly against itself must skip. The current one against `PROBE_OLD_NIGHTLY` must start the agent.
- **Adapt, verify, publish:** [`probe-break.sh`](../../cmd/scadfmt/nightly/probe-break.sh) first breaks scadfmt for Unicode identifiers, which OpenSCAD added after that nightly. The agent must fix it, or the probe fails.
- **Push:** to a throwaway `scadfmt-e2e/<run id>` branch with the agent app, deleted right after. The PR's own branch stays untouched, and `human-review` is skipped.

claude-code-action runs the agent with `.claude/` from `main`, so a PR cannot change the agent's instructions, and the probe always tests the skill on `main`. Each run is one real agent run. Re-add the label to run it again. When `probe-break.sh` fails because the tokenizer changed, point it and `PROBE_OLD_NIGHTLY` at a newer grammar change.

### 🐞 Debugging the Agent

The agent's conversation never goes to the job log or an artifact: this repo is public, and tool results can hold the job's token. Debug in this order:

1. **Handover comment:** it quotes the agent's `summary.md`, which the agent keeps current as a progress log, so it shows how far the agent got.
2. **`adapt` job log:** the result block at the end shows `num_turns`, `duration_ms`, cost and `permission_denials_count`. Turns close to `--max-turns` or many denials point at the prompt or the Bash allowlist.
3. **Full conversation, locally:** replay the run on Linux or WSL with your own Claude Code login, so the transcript stays on your machine:

   ```bash
   git worktree add /tmp/scadfmt-debug origin/main && cd /tmp/scadfmt-debug
   scadm install
   pip install -e cmd/scadfmt -r requirements.txt
   cmd/scadfmt/nightly/probe-break.sh      # probe only: break scadfmt like the probe does
   OLD_NIGHTLY=2026.08.05 cmd/scadfmt/nightly/grammar-diff.sh HEAD /tmp/scadfmt-adapt
   APPIMAGE_EXTRACT_AND_RUN=1 claude -p "$(cat prompt.txt)" --model claude-sonnet-5 --max-turns 100 \
     --add-dir /tmp/scadfmt-adapt --allowedTools "<the list from scadfmt-agent.yml>" \
     --output-format stream-json --verbose > /tmp/scadfmt-debug.jsonl
   ```

   `prompt.txt` holds the `prompt` of the `Adapt scadfmt` step with its expressions filled in. Without `probe-break.sh` and `OLD_NIGHTLY`, run `grammar-diff.sh` on the Renovate branch against `origin/main` to replay a real run. Each line of the `.jsonl` is one message or tool result, including the denied commands.

## 📚 References

- [Camunda Infrastructure Actions](https://github.com/camunda/infra-global-github-actions/tree/main/teams/infra/pull-request)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [Release Please](https://github.com/googleapis/release-please)
- [claude-code-action](https://github.com/anthropics/claude-code-action)
