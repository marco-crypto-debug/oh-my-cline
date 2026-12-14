# Oh My Cline — Execution Playbooks

Detailed Cline tool workflows porting all `oh-my-opencode` execution modes.

---

## 1. Ultrawork (`ultrawork` / `ulw`)

Use for complex multi-file features, refactors, or end-to-end delivery in `act`/`yolo` mode.

1. **Phase 0 (Skill & Context Gate)**:
   - Invoke matching skills via `skills` (`tdd`, `typescript-best-practices`, `impeccable`, etc.).
   - Read `AGENTS.md`, `.claude/rules/`, `package.json` / `Cargo.toml` / `pyproject.toml`, and `.cline/oh-my-cline.json`.
2. **Phase 1 (Parallel Discovery)**:
   - Spawn 2-5 read-only scouts (`Explore`, `Librarian`) via `team_spawn_teammate` + `team_run_task(runMode: "async")`.
   - Collect outputs with `team_await_runs()`.
3. **Phase 2 (Task Graph & Disjoint File Ownership)**:
   - Create atomic tasks with `team_task(action: "create", title, description, dependsOn)`.
   - Partition files strictly: never assign two parallel workers to edit the same file.
   - Use the **6-section delegation contract** (`TASK`, `EXPECTED OUTCOME`, `REQUIRED TOOLS`, `MUST DO`, `MUST NOT DO`, `CONTEXT`).
4. **Phase 3 (Parallel Implementation)**:
   - Spawn `Hephaestus` / `Visual Engineer` / `Sisyphus-Junior` via `team_spawn_teammate` and dispatch slices via `team_run_task(runMode: "async", taskId)`.
   - Collect via `team_await_runs()` and mark `team_task(action: "complete")`.
5. **Phase 4 (Verification Gate)**:
   - Run `bash scripts/verify.sh <project_dir>` (or project `typecheck`, `lint`, `test`, `build`).
   - If UI files changed, run `ux_verifier`.
   - If `requireMomusReview: true`, run `Momus` (`spawn_agent`) on `git diff`.
6. **Phase 5 (Cleanup)**:
   - `team_shutdown_teammate` for all workers, then `team_cleanup()`.

---

## 2. ULW Loop (`ulw-loop` / `ulwloop`) & Ralph Loop (`ralph-loop`)

Port of `oh-my-opencode`'s `ralph-loop` & `ulw-loop` hooks:
- **`ralph-loop`**: Iterative single-lane self-correction loop (edit -> verify -> fix) for stubborn builds, test suites, or migrations.
- **`ulw-loop` / `ulwloop`**: `ultrawork` + `ralph-loop` combined — triggers full parallel multi-agent execution on every iteration until all checks pass.

### State Persistence (`.sisyphus/ralph-loop.local.md`)
Use `scripts/loop-state.sh`:
```bash
bash scripts/loop-state.sh init "<goal>" --max-iterations 25 --ultrawork true --promise DONE
bash scripts/loop-state.sh status
bash scripts/loop-state.sh step
bash scripts/loop-state.sh done
```

### Loop Rules
1. Recommended: run in Cline **`yolo` mode** so test/build verification commands do not block on manual approval.
2. Each iteration:
   - Execute implementation/fix (`ulw-loop` uses parallel `team_*` workers; `ralph-loop` edits focused files directly).
   - Run `bash scripts/verify.sh <project_dir>` + any task-specific tests.
   - **If PASS**: run `scripts/loop-state.sh done` and output `<promise>DONE</promise>`.
   - **If FAIL (attempt 1-2)**: read full error output, increment iteration (`scripts/loop-state.sh step`), fix root cause, and re-verify.
   - **If FAIL (attempt >= 3 on same error)**: STOP editing and escalate to `Oracle` (`spawn_agent`, read-only) before applying the next fix.
   - **If `iteration >= max_iterations`**: stop cleanly, report remaining blockers and state in `.sisyphus/ralph-loop.local.md`.

---

## 3. Prometheus (`prometheus` / `plan` mode)

Strict read-only 3-stage quality chain: **Metis -> Prometheus -> Momus**.

1. **Explore**: Run parallel `search_codebase` + `read_files` (or `Explore` via `spawn_agent`).
2. **Metis Pre-Audit**: Call `spawn_agent` with the `Metis` prompt to uncover hidden assumptions, coupling, and acceptance criteria.
3. **Clarify if Blocking**: Call `ask_question` once (2-5 concrete options + recommendation) only if ambiguity blocks design.
4. **Draft Plan**: Write `.sisyphus/plans/<plan-name>.md` incrementally (skeleton first, 2-4 tasks per edit) with executable agent-verifiable QA steps.
5. **Momus Critique**: Call `spawn_agent` with the `Momus` prompt; iterate until verdict is `PASS`.

---

## 4. Atlas (`start-work` + `boulder.json` + Wisdom Notepad)

Executes a saved Prometheus plan across sessions without losing context:

1. Initialize/read `.sisyphus/boulder.json` via `scripts/loop-state.sh boulder-init <plan_path>`.
2. Maintain `.sisyphus/notepads/wisdom.md` with discovered invariants, gotchas, and patterns.
3. Loop over pending plan tasks:
   - Mark task `in_progress` in `boulder.json`.
   - Execute directly (if `quick`) or delegate to `Hephaestus` / `Visual Engineer`.
   - Verify with `scripts/verify.sh` / `ux_verifier`.
   - Mark task `completed` in `boulder.json` and append reusable lessons to `.sisyphus/notepads/wisdom.md`.

---

## 5. Oracle Escalation (`oracle`)

Trigger explicitly on `oracle` OR automatically after **2 failed fix attempts**:
1. Collect exact failing command, stderr/stack trace, and attempted diffs.
2. Call `spawn_agent` with `Oracle` system prompt (read-only). Never cancel Oracle mid-flight.
3. Apply Oracle's minimal recommended fix, then re-run the exact reproduction command.
