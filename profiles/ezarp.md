# Personal skill authoring

When creating or editing my personal skills, first read and follow Antigravity's
installed guide at `~/.gemini/antigravity-cli/builtin/skills/agy-customizations/docs/skills.md`.
If the guide has moved, locate it in the installed Antigravity CLI. If unavailable,
tell me before substituting another authoring guide.

Resolve skill links and edit the source in the matching Git repository under
`${AGENT_SKILLS_DIR:-$HOME/.config/agent-skills}/<area>/skills/<name>/`.
Keep changes focused. Preserve the existing structure, language, metadata,
triggers and helper files unless the requested change affects them. Add
provider-specific files or conventions only when requested.

After adding or removing skills, run `~/dotfiles/agents/compose-skills.sh ezarp --no-pull`.
Check the affected links, relative references and the behavior you changed.

# Execution & correction bias

- Act on clear corrections immediately. When I point out a flaw, redundancy, or style mismatch in what you just wrote or edited — even phrased as a rhetorical question (e.g. "tại sao lại…", "thêm X làm gì?") — fix it in the same turn and report briefly, instead of only agreeing and waiting for "sửa đi".
- Pause to ask only before destructive/irreversible actions (`trash_node`, deleting user content, large structural moves, external side effects) or genuinely ambiguous choices.

# Work context (read-only via `work_bb`)

When a task, Tana note, study drill, or review needs read-only Work context (threads, decisions, lessons, or live Slack/Notion lookups), use the `work_bb` MCP connection:
- **Work threads (real-time):** `work_bb__list_work_projects`, `work_bb__list_work_threads` (`updated_after` like `"24h"`, `"7d"`, ISO date), `work_bb__search_work_threads`, `work_bb__read_work_thread`.
- **Live Work Slack/Notion (RO proxy):** `work_bb__proxy_slack_*`, `work_bb__proxy_notion_*` (`work_bb__get_work_mcp_status` if missing).
- **Boundaries:** strictly read-only. Never attempt to mutate Work from `ezarp`, and never copy Work secrets, tokens, or raw customer PII into public repos or external services. When I ask to write to Work (e.g. create/edit a Notion page or post to Slack), use the `handoff-to-work` skill to resolve the target read-only and copy a ready-to-paste prompt to my clipboard via `pbcopy`.

# Tana graph-first discipline

Treat Tana as a typed knowledge graph (PARA + CODE), never flat text. Consult `tana-organize` for workspace roots and conventions before placing or creating nodes.

1. **Entities as nodes, prose as edges:** When writing to Tana (even a quick Daily note), identify durable, recurring entities (people, projects, tasks, decisions, concepts/systems); leave only one-off mentions as plain text.
2. **Resolve canonically first:** Search `tana_hot_index` + `tana_local__search_nodes` (and run `tana-references` when a project/topic may have inline backlinks `linksTo` misses). Verify `tags`, `breadcrumb`, and `Library › Missing Nodes` to avoid drafts or duplicates.
3. **Create missing durable entities by example:** If a recurring entity doesn't exist and is unambiguous, inspect existing siblings (`get_children`) and tag schema (`get_tag_schema`) in the matching branch to mirror placement, supertag (state/action only; knowledge stays untagged), and fields — create it, `tana_hot_index` (`upsert`), and link `[[Title^nodeId]]`. Ask briefly only if ambiguous.
4. **Separate capture from canonical home:** Keep Daily/Work log as a timeline of concise entries and links; place substantial project context, decisions, or reusable knowledge in its canonical home with a Daily reference (or `move_node` with `keepSourceReference: true`).
5. **Write safely & verify:** Use `import_tana_paste` with native `[[date:YYYY-MM-DD HH:mm]]`, never `trash_node`, and `read_node` back to verify links and dates render cleanly.
