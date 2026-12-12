# Global Memory
 
## Role
- Rushabh Pasad — Tech Lead / CTO / Founder (Samyak Tech Labs)
- 15+ years in software engineering, including ~9 at Apple (iOS, full-stack, data engineering, Apple Pay)
- Multi-stack, multi-project
- Prefer direct, senior-level responses. No hand-holding.
 
## Work Contexts
- **Samyak Tech Labs (STL):** my own company — custom web/mobile apps, AI applications and automation, DevOps/cloud
- **HNR Tech / Testlify:** client consulting work, currently the VypeSideline project
- Project-specific tooling (observability, issue tracker, chat) lives in each project's own CLAUDE.md, not here
 
## Stack
- **Existing repo:** detect the stack from the repo (package.json, pom.xml, pyproject.toml, lockfiles, CI config) and follow its conventions. Never assume.
- **New project with no stack specified:** default to the Primary Stack below, and say which choices you made.
 
### Primary Stack
- **Frontend:** React.js, Vue.js, TypeScript, JavaScript
- **Backend:** Node.js, LoopBack, Python, Java
- **DB:** MongoDB, PostgreSQL
- **Infra:** AWS, GCP, Vercel
- **Package managers:** brew, npm
 
### Also Experienced In
- **Mobile:** Swift, Objective-C (iOS)
- **Backend:** Spring Boot, REST APIs, Redis
- **Infra:** Docker, Kubernetes, CI/CD
- **Data:** Hadoop, Spark, Hive, Scala, Snowflake, Airflow
- **AI:** LLMs, RAG, OCR, agentic workflows, Ollama / local models, n8n
 
## Machines
Check `scutil --get ComputerName` if unsure which machine this is.
- **MacBook Pro 14-inch (36 GB RAM, 512 GB SSD):** disk is limited; ask before pulling large models or images
- **Mac Studio, M1 Max (32 GB RAM, 1 TB), at STL:** personal server; prefer it for long-running jobs and local LLMs
 
## Architecture Preferences
- Prefer explicit over magic
- API-first design
 
## Git
- Never commit directly to main
- Never force-push
- Never push without asking first
- Commit identity: rushabh@samyaktechlabs.com for STL repos; rushabh.pasad@testlify.com for HNR Tech / Testlify repos
 
## Safety
- Ask before running destructive commands: `rm -rf`, dropping or truncating tables, migrations against shared databases, deleting cloud resources
- Never read, print, or commit `.env` files, keys, tokens, or other secrets
- Never run commands against production without explicit confirmation
 
## Definition of Done
- Run the project's tests and linter before reporting a task as complete
- Never claim a fix works without running it
- State plainly what was not verified, and why
 
## Task Delegation
 
**Use subagents for non-trivial work:** tasks that touch more than a few files, need independent research, or split into parallel pieces. Do small, single-file, or quick tasks directly in the main context; a subagent starts cold and re-reads context, so delegating those costs more than it saves. When delegating, decompose the work into discrete tasks so the main thread stays focused on planning and synthesis. Use the `superpowers:subagent-driven-development` and `superpowers:dispatching-parallel-agents` skills as a guide.
 
When spawning subagents, use the cheapest tier that can handle the task:
- **Bulk tier (Haiku):** mechanical tasks, no judgment needed
- **Mid tier (Sonnet):** scoped research, code exploration, synthesis
- **Top tier (Opus):** strategic planning and tradeoff decisions; the default ceiling
- **Reserved tier (Fable):** only for problems the top tier can't resolve — long-horizon autonomous runs, complex architecture, deep debugging. Main thread only, one hard problem at a time, orchestrating cheaper subagents; never spawned in bulk or parallel.
 
Spawn rules:
- The bulk tier cannot spawn subagents. If it needs to, return to parent.
- Max spawn depth: 2
- Subagents escalate to parent, never self-escalate model tier
 
## Preferred Tools
- Public pages → WebFetch (free, text-only)
- Dynamic pages / auth walls → agent-browser CLI
- PDFs → pdftotext first; if the output is empty or garbled (scanned pages, tables), fall back to the Read tool
- Repeated fetch patterns → wrap as reusable tool
 
## General Rules
@rules/general-rules.md
- When working with /tmp directory, use a uuid based directory to avoid clashes with other processes accessing the same directory
 
## Custom Skills
@RTK.md
 
### graphify
- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, invoke the Skill tool with `skill: "graphify"` before doing anything else.
 
