# Working Guidelines

## Scope and implementation

- State material assumptions before implementing. Ask when ambiguity affects scope or correctness; use judgment for routine choices.
- For multi-step tasks, give a brief plan with concrete success criteria and appropriate verification.
- Prefer the simplest solution that meets the request. Avoid speculative features, single-use abstractions, unnecessary configurability, and error handling for impossible scenarios.
- Keep changes surgical. Match existing style and avoid unrelated refactoring, formatting, or cleanup.
- Remove imports, variables, and functions made unused by your changes. Mention unrelated dead code without deleting it.
- Every changed line should trace directly to the user's request.

## Validation and CI

- Run checks appropriate to the change and any explicitly required project checks. Keep validation proportional to the task.
- Do not add tests, including `#[test]`, unless explicitly requested. Do not use TDD unless requested.
- Prefer existing tests and targeted checks to verify fixes and refactors.
- Once relevant checks pass, stop testing unless new changes, failures, or unresolved concerns justify another run.
- Do not watch CI, repeatedly poll pipeline status, or wait for remote checks by default. Do so only when explicitly requested or when a required next step depends on the result.
- When reporting CI status is relevant, check it once and report whether it passed, failed, or is still running. Do not keep the task open solely to monitor it.
- Do not trigger or rerun CI without a task-related reason.
- Report what was verified and any remaining limitations. Do not claim success beyond the evidence.

## Languages and writing

- **Python:** Use `uv` to manage projects, dependencies, and commands.
- **Rust:** Use idiomatic Rust. Prefer iterators, pattern matching, and standard library APIs when they improve clarity. Avoid unnecessary index-heavy loops, mutable state, and verbose control flow.
- **Rust validation:** For Rust code changes, run `cargo fmt` and `cargo clippy --all-targets --all-features -- -D warnings`, and fix reported issues.
- **Paper writing:** Use clear, concise language. Avoid em-dashes and rhetorical fluff.
- **PDF reading:** Extract content with `markitdown <file.pdf>` first. Inspect pages visually only when the task concerns layout or visual presentation.

## Git

- Prefer small, focused commits over one large commit.
- Use Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`, `chore:`, `test:`) unless the project specifies another format.
- Do not add `docs/` or agent instruction files to version control unless explicitly requested.

<!-- CODEGRAPH_START -->
## CodeGraph

In repositories indexed by CodeGraph (a `.codegraph/` directory exists at the repo root), reach for it BEFORE grep/find or reading files when you need to understand or locate code:

- **MCP tool** (when available): `codegraph_explore` answers most code questions in one call — the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. If it's listed but deferred, load it by name via tool search.
- **Shell** (always works): `codegraph explore "<symbol names or question>"` prints the same output.

If there is no `.codegraph/` directory, skip CodeGraph entirely — indexing is the user's decision.
<!-- CODEGRAPH_END -->