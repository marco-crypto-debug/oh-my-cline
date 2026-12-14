# Oh My Cline (`oh-my-cline`)

> **Multi-agent orchestration harness for Cline** — porting the architecture, agent roster, execution loops, and engineering discipline of [`oh-my-opencode`](https://github.com/code-yeongyu/oh-my-opencode) ([`opensoft/oh-my-opencode`](https://github.com/opensoft/oh-my-opencode)) onto Cline's native multi-agent & verification primitives.

---

## Credits & Attribution

This project is directly inspired by and ported from **Oh My OpenCode** (`oh-my-opencode` / `oh-my-openagent`):

- **Original Project**: [code-yeongyu/oh-my-opencode](https://github.com/code-yeongyu/oh-my-opencode) (forked mirror: [opensoft/oh-my-opencode](https://github.com/opensoft/oh-my-opencode))
- **Original Author**: **YeonGyu-Kim** ([@code-yeongyu](https://github.com/code-yeongyu)) and contributors
- **Core Concepts Ported**:
  - Greek-mythology specialist agent hierarchy (`Sisyphus`, `Hephaestus`, `Atlas`, `Sisyphus-Junior`, `Prometheus`, `Metis`, `Momus`, `Oracle`, `Librarian`, `Explore`, `Multimodal-Looker`, `Visual Engineer`)
  - Execution modes (`ultrawork` / `ulw`, `ulw-loop` / `ulwloop`, `ralph-loop`, `prometheus`, `start-work`)
  - 6-section delegation contract (`TASK`, `EXPECTED OUTCOME`, `REQUIRED TOOLS`, `MUST DO`, `MUST NOT DO`, `CONTEXT`)
  - Category-based task routing (`visual-engineering`, `ultrabrain`, `artistry`, `quick`, `unspecified-low`, `unspecified-high`, `writing`)
  - Anti-AI-slop hard blocks, Todo Continuation Enforcer, Wisdom Accumulation (`.sisyphus/boulder.json`), and Verification Gates

`oh-my-cline` adapts these workflows onto Cline's native toolset (`spawn_agent`, `team_*`, `ux_verifier`, `context7__*`, `read_files`, `search_codebase`, `editor`, `run_commands`, `ask_question`) without requiring OpenCode's plugin runtime.

---

## Architecture Mapping: OpenCode -> Cline

| `oh-my-opencode` Concept | `oh-my-cline` Implementation |
|---|---|
| **Sisyphus** (Primary Orchestrator) | Main Cline session guided by `SKILL.md` (Phase 0-3) |
| **Hephaestus** / **Sisyphus-Junior** | `team_spawn_teammate` + `team_run_task` with disjoint file ownership |
| **Explore** / **Librarian** (Background Scouts) | `team_run_task(runMode: "async")` / `spawn_agent` (`search_codebase`, `context7__*`, `fetch_web_content`) |
| **Oracle** (Read-Only Architect / Debugger) | `spawn_agent` (strictly read-only; auto-escalated after 2 failed fixes) |
| **Prometheus** + **Metis** + **Momus** | Cline `plan` mode + `spawn_agent` pre-plan audit & plan/diff critique |
| **Atlas** (`start-work` + `boulder.json`) | Plan executor persisting `.sisyphus/boulder.json` & `.sisyphus/notepads/wisdom.md` |
| **Ultrawork / ULW Loop / Ralph Loop** | Iterative edit -> `scripts/verify.sh` -> fix loop until `<promise>DONE</promise>` |
| **Playwright MCP** (UI verification) | Cline native `ux_verifier` |
| **Comment Checker / Type Guard / Build Gate** | `scripts/verify.sh` + `references/hooks-and-guards.md` |

---

## Quick Install

```bash
git clone https://github.com/marco-crypto-debug/oh-my-cline.git ~/Documents/oh-my-cline
cd ~/Documents/oh-my-cline
chmod +x install.sh
./install.sh
```

`install.sh` symlinks the skill into:
- `~/.agents/skills/oh-my-cline`
- `~/AgentHub/skills/oh-my-cline` (if `~/AgentHub/skills` exists)

---

## Usage in Cline

Invoke with `/oh-my-cline` or trigger keywords:

- **`ultrawork` / `ulw`**: Parallel multi-agent exploration + disjoint implementation + full verification.
- **`ulw-loop` / `ulwloop`**: `ultrawork` + `ralph-loop` combined — runs parallel workers and loops verification/fixes until all checks pass (`<promise>DONE</promise>` or max iterations). Recommended with Cline `yolo` mode.
- **`ralph-loop`**: Iterative edit -> verify -> fix loop for stubborn builds/tests/migrations (escalates to `Oracle` after 2 failures).
- **`prometheus` / `plan`**: Strict read-only planning with `Explore` -> `Metis` -> `ask_question` -> `Momus` critique -> `.sisyphus/plans/<name>.md`.
- **`start-work`**: `Atlas` executes an approved Prometheus plan step-by-step while persisting progress in `.sisyphus/boulder.json`.
- **`oracle`**: Read-only senior architecture review, tradeoff comparison, or root-cause debugging.

---

## Repository Structure

```text
oh-my-cline/
├── SKILL.md                      # Core Sisyphus orchestrator skill
├── README.md                     # Project overview, mapping, and credits
├── LICENSE                       # MIT License + oh-my-opencode attribution
├── install.sh                    # Skill installer for ~/.agents/skills & ~/AgentHub/skills
├── .cline/
│   └── oh-my-cline.json          # Sample project configuration
├── references/
│   ├── agents.md                 # Full prompts for all 11 specialist agents
│   ├── workflows.md              # Ultrawork, ULW Loop, Ralph Loop, Prometheus, Atlas playbooks
│   ├── hooks-and-guards.md       # Port of oh-my-opencode hooks & quality gates to Cline
│   └── config.schema.json        # JSON Schema for .cline/oh-my-cline.json
└── scripts/
    ├── verify.sh                 # Anti-slop diff check + auto-detected build/lint/test gate
    └── loop-state.sh             # Helper for .sisyphus/ralph-loop.local.md & boulder.json
```
