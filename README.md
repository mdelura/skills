# Skills

A collection of my [Agent Skills](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview) for Claude and other compatible agents.

## Structure

Each skill lives in its own folder under `skills/`:

```
skills/
└── my-skill/
    ├── SKILL.md        # required: frontmatter (name, description) + instructions
    ├── scripts/        # optional: helper scripts
    └── references/     # optional: extra docs loaded on demand
```

## Skills

| Skill | Description |
| ----- | ----------- |
| [consider-change](skills/consider-change) | Design-first workflow for features, changes and bug fixes: impact rating, Mermaid summaries, numbered decision rounds, ADR/BDR offers. |

## Installation

Copy a skill folder into your skills directory, for example for Claude Code:

- Personal: `~/.claude/skills/<skill-name>/`
- Project: `.claude/skills/<skill-name>/`

## License

[MIT](LICENSE)
