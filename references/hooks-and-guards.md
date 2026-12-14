# Oh My Cline — Hooks, Tooling & Guards Mapping

How `oh-my-opencode`'s 25+ hooks, context injectors, and specialized tools map onto Cline:

| `oh-my-opencode` Hook / Tool | `oh-my-cline` Equivalent | Enforcement |
|---|---|---|
| `keyword-detector` (`ulw`, `ultrawork`, `search`) | Trigger table in `SKILL.md` | Prompt-level routing in Phase 0 |
| `todo-continuation-enforcer` | `team_task` + strict 1-`in_progress` discipline | Never finish with pending tasks |
| `ralph-loop` / `ulw-loop` | `workflows.md` + `scripts/loop-state.sh` | `.sisyphus/ralph-loop.local.md` |
| `start-work` + `boulder.json` | Atlas workflow + `scripts/loop-state.sh` | `.sisyphus/boulder.json` |
| `comment-checker` | `scripts/verify.sh` + Hard Block in `SKILL.md` | Diff check & Momus audit |
| `type-suppression-guard` (`as any`, `@ts-ignore`) | `scripts/verify.sh` (`type-suppression-check`) | Fails Verification Gate |
| `empty-catch-guard` | `scripts/verify.sh` (`empty-catch-check`) | Fails Verification Gate |
| `directory-agents-injector` (`AGENTS.md`) | Phase 0 Context Injection rule | Read root-to-target `AGENTS.md` before editing |
| `rules-injector` (`.claude/rules/*.md(c)`) | Phase 0 Context Injection rule | Honor glob-matched & `alwaysApply` rules |
| `prometheus-md-only` | `SKILL.md` `plan` mode & Prometheus lock | Only `.sisyphus/plans/*.md` in plan mode |
| `context7` MCP | Native `context7__resolve-library-id` & `context7__query-docs` | Used by `Librarian` |
| `websearch` / `grep_app` | `fetch_web_content` + `search_codebase` | Used by `Librarian` / `Explore` |
| `playwright` skill | Native `ux_verifier` + `chrome-devtools` skill | Required when UI files change |
| `lsp_*` / `ast_grep_*` | `search_codebase` + `tsc`/`eslint`/compiler diagnostics via `run_commands` | Run full typecheck/lint in `verify.sh` |
| `background_task` / `call_omo_agent` | `team_spawn_teammate` + `team_run_task(runMode: "async")` + `team_await_runs` | Parallel scouts & disjoint workers |
| `session_*` | `team_list_runs`, `team_status`, `team_read_mailbox`, `team_mission_log` | Multi-agent state visibility |
