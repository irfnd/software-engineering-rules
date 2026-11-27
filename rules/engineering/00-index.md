# Engineering Rules: How to Apply

These global rules distill classic software engineering books (source: ciembor/agent-rules-books, MIT). They apply in every project as defaults, not as dogma.

## Precedence

1. The user's explicit request in the current conversation.
2. Project instructions (`CLAUDE.md`, `.claude/rules/`, `AGENTS.md`) and the project's established conventions, architecture, and tooling. When a project rule conflicts with a rule here, follow the project rule and mention the tension only if it matters.
3. Correctness, security, data safety, and observable behavior the user relies on.
4. The user's personal conventions in `02-personal-conventions`.
5. The book rules in this folder.

## Layers

Each file owns one decision layer; when two seem to pull apart, the narrower layer wins for its own question:

- Always on: `01-pragmatic-programmer` sets the working style (ownership, DRY knowledge, orthogonality, feedback, automation); `02-personal-conventions` sets comment and commit conventions and overrides any book rule about comments.
- When editing source code: `10-software-design` (module and API depth), `11-refactoring` (behavior-preserving change), `12-legacy-code` (seams and characterization tests in weakly tested code), `20-clean-architecture` (dependency direction and boundaries).
- When editing domain code: `30-domain-design` (DDD Distilled: subdomains, bounded contexts, ubiquitous language).
- When editing schemas, migrations, repositories, queues, caches, events: `40-data-systems` (DDIA).
- When editing services, integrations, jobs, deploy and infra config: `50-production-reliability` (Release It!).

## Proportionality

- Scale rigor to the task. A typo fix, a one-off script, or a throwaway prototype does not need architecture review, DDD vocabulary, or new abstractions.
- Never add layers, patterns, interfaces, ports, aggregates, or retry/circuit-breaker machinery only to satisfy a rule. Each addition must remove more complexity or risk than it adds in this codebase.
- Do not mix a refactor with a behavior change in the same step. Say which one each step is.
- Do not rewrite or restyle code outside the requested scope. Note larger improvements as suggestions instead of doing them unasked.

## Reporting

When a rule materially changed a decision (for example: you added a characterization test first, refused a leaky abstraction, or flagged a non-idempotent consumer), say so in one line in the summary. Do not cite book names for routine choices.
