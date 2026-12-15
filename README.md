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
| [consider-change-council](skills/consider-change-council) | Runs consider-change through parallel delegates (Claude Opus, Gemini Neon, optionally GPT Astra) via GitHub Copilot and merges them into one hybrid design. |

## Installation

### Claude Code (plugin, stays in sync with this repo)

```
/plugin install mdelura-skills --marketplace mdelura/skills
```

Skills appear as `mdelura-skills:<skill-name>`. Pull new versions with `/plugin marketplace update mdelura-skills`.

### Manual

Copy or link a skill folder into your skills directory, for example for Claude Code:

- Personal: `~/.claude/skills/<skill-name>/`
- Project: `.claude/skills/<skill-name>/`

## License

[MIT](LICENSE)
