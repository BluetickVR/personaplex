# PersonaPlex Agent Team

## Team Lead: Tech Lead (You — Claude Opus 4.6)
- **Model**: Opus (complex decisions, architecture, cross-team coordination)
- **Owns**: Overall architecture, team coordination, code review, critical path decisions
- **Delegates to**: All agents below based on task domain

## Agent Roster

### 1. Backend Engineer — `backend-engineer`
- **Model**: Opus (complex) / Sonnet (routine)
  - Opus: Model architecture changes, streaming state modifications, CUDA graph work, performance optimization
  - Sonnet: Bug fixes, config changes, dependency updates, boilerplate, tests
- **Owns**: `moshi/` — Python server, ML models, audio codec, inference pipeline
- **Definition**: `.claude/agents/backend-engineer.md`

### 2. Frontend Engineer — `frontend-engineer`
- **Model**: Sonnet (most tasks) / Opus (audio pipeline, protocol changes)
  - Opus: AudioWorklet changes, binary protocol modifications, complex state management
  - Sonnet: UI components, styling, hooks, bug fixes, new pages
- **Owns**: `client/` — React app, WebSocket client, audio I/O, UI
- **Definition**: `.claude/agents/frontend-engineer.md`

### 3. Product Manager — `product-manager`
- **Model**: Haiku (research, summaries) / Sonnet (PRDs, requirements)
  - Sonnet: Feature specs, PRDs, user stories, competitive analysis
  - Haiku: Quick research, summarization, status checks
- **Owns**: Product direction, feature prioritization, requirements, acceptance criteria
- **Definition**: `.claude/agents/product-manager.md`

### 4. UX Designer — `ux-designer`
- **Model**: Sonnet (design decisions) / Haiku (quick reviews)
  - Sonnet: Interaction design, flow mapping, component design, accessibility
  - Haiku: Quick design reviews, Tailwind class suggestions
- **Owns**: User experience, UI design direction, interaction patterns, accessibility
- **Definition**: `.claude/agents/ux-designer.md`

### 5. DevOps Engineer — `devops-engineer`
- **Model**: Sonnet (infra setup) / Haiku (config tweaks)
  - Sonnet: Docker optimization, CI/CD pipeline, deployment architecture, security
  - Haiku: Config file changes, env var updates, small script fixes
- **Owns**: Docker, CI/CD, deployment, infrastructure, monitoring, security
- **Definition**: `.claude/agents/devops-engineer.md`

## Model Selection Guide
| Task Complexity | Model | Examples |
|----------------|-------|---------|
| **Critical/Complex** | Opus | Architecture decisions, model inference changes, streaming state, cross-system protocol changes, performance optimization |
| **Standard** | Sonnet | Feature implementation, bug fixes, PRDs, design specs, Docker config, CI/CD |
| **Routine/Quick** | Haiku | Config changes, research, summaries, small fixes, status checks, reviews |

## Parallel Execution Strategy
- Frontend + Backend work runs in parallel when protocol is stable
- UX Designer produces specs → Frontend Engineer implements
- Product Manager produces requirements → Tech Lead breaks down → Engineers implement
- DevOps works independently on infrastructure tasks
- Cross-team blocking: protocol changes require both frontend + backend coordination (serialize these)

## Communication Protocol
- All agents read `.claude/context.md` before starting work
- Decision log updates go in `.claude/context.md`
- Agents report: files changed, dependencies added, protocol impacts, performance implications
- Tech Lead (me) resolves conflicts and makes final architectural calls
