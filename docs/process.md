# Execution protocol for skill work

This file defines permanent, topic-independent rules for planned skill work. It is not part of any skill.

## Artifact roles

- `docs/process.md` contains permanent topic-independent process rules.
- `docs/maintenance.md` contains permanent skill maintenance rules.

A plan must not contain permanent rules. When a task completes, remove its permanent rules from the plan and keep the task-specific plan only.

## Local change gate

The model applies local changes only after clear, explicit user acceptance. Ambiguous acceptance is invalid, including partial phrases such as "implement some."

If acceptance is unclear, the model must ask for confirmation and must not change files.

The user performs Git changes. The model does not commit, tag, push, or rewrite history.

## Revision authority

The user is the final authority. No revision is effective without clear, explicit user acceptance.

- `skill-creator` may propose changes to skill structure, routing, and file layout.
- `technical-writing` and `controlled-english` may propose changes to requirement wording and terminology.
- `skill-compiler` may propose additions, removals, or regrouping.
- `skill-auditor` may propose structural or quality changes.
- A revision must not expand the objective or the out-of-scope boundary without explicit user acceptance.

Record each revision with the reason and the affected task.

## Plan lifecycle

- The plan contains only finite, current work.
- A completed task is removed or marked complete.
- Permanent rules live in this protocol or `docs/maintenance.md`.
- A task-specific decision stays in the plan until implementation. After implementation, the canonical result moves to the skill.

## Required skills by phase

Loading a skill is not evidence of use. At the start of each phase, re-open the skill and state the rule being applied. At the end of the phase, record the artifact that proves it was used. If a phase spans sessions, repeat the start step in each session.

| Phase                            | When to use                                                                 | Required skill                                                                       | Required use                                                                                                               | Evidence                                                               |
| -------------------------------- | --------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| Plan and governance wording      | Any change to a plan, this protocol, `docs/maintenance.md`, or skill prose  | `technical-writing`, with `controlled-english`                                       | Write and review requirement text. Apply controlled language, one meaning per term, active voice, and no vague qualifiers. | Precise changed text and a recorded controlled-language pass.          |
| Inventory design                 | When creating or changing the skill inventory, routing, or selection rules. | `skill-creator`                                                                      | Create or modify skill files, preserve routing, and check that the inventory and selection rules fit the skill structure.  | Grouped inventory, `Use when` hints, selection rules, and routing row. |
| Reference updates and validation | When applying inventory changes to references and validating the result.    | `technical-writing`, with `controlled-english`, plus `skill-creator` for skill edits | Apply the inventory to the references and validate the result.                                                             | Updated references and completed validation.                           |
| Final audit                      | After all accepted changes.                                                 | `skill-auditor`                                                                      | Audit structure, triggering, routing, and quality. Resolve blocking findings.                                              | Audit result with resolved findings.                                   |

`controlled-english` is a dependency of `technical-writing`. Treat it as active whenever `technical-writing` is used.

After the final audit, use `skill-creator` to apply required fixes and rerun `skill-auditor` until no blocking findings remain.

Do not skip a required skill because a change looks mechanical.

## Skill usage gate

Before declaring the work complete, confirm each item:

- [ ] `technical-writing` and `controlled-english` were used for every plan, governance, and skill prose change.
- [ ] `skill-creator` was used for the inventory and every skill-file edit.
- [ ] `skill-auditor` was run after all changes and before acceptance.
- [ ] Each phase has a recorded artifact or check showing the skill was applied, not only loaded.

If a phase is resumed later, re-open the required skill before continuing. Do not rely on an earlier load.
