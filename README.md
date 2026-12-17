# aiops-extensions

Shared aiops agents, abilities and team conventions, for all teams in one place.

Each team keeps its own work in its own folder, and every team can see and use what the others have made. This repository works on trust between teams: sharing matters more than locking things down. Anyone in the `est-aiops` organisation can add to any folder.

## Layout

```
common/                 shared by all teams
  agents/               agent definitions (*.md)
  abilities/            abilities (one folder each, with ability.md)
  conventions/          conventions that apply to every team
cps/                    the CPS team
  agents/
  abilities/
  conventions/
allies/                 the Allies team
  ...
```

Each team folder uses the same layout. Add a folder for a new team when it has its first agent, ability or conventions file.

The `agents/` and `abilities/` folders use the same format as the built-in agents and abilities of aiops (`aiops-agent/src/aiops/shared/agents/` and `.../abilities/`), so a file can move between aiops and this repository unchanged.

## What is here

| Folder | What | Notes |
|---|---|---|
| `common/agents/review.md` | `review` agent | Reviews a code change against the common and team review conventions. |
| `common/conventions/review.md` | Common review conventions | Apply to every team. |
| `cps/agents/cps-standup-report-ext.md` | `cps-standup-report-ext` agent | Daily CPS performance standup report. Test copy of the built-in `cps-standup-report`. |
| `cps/abilities/cps_standup_ext/` | `cps_standup_ext` ability | Collects the standup data from Nordix Jenkins. Test copy of the built-in `cps_standup`. |
| `cps/conventions/review.md` | CPS review conventions | Taken from the CPS repository's `AGENTS.md` and `.kiro/skills/`. |

## Conventions and the review agent

There is one `review` agent for all teams, in `common/`. What differs per team is the conventions, not the agent:

1. The agent applies `common/conventions/review.md` to every review.
2. It adds `<team>/conventions/review.md` for the team that owns the code. Where the two disagree, the team's conventions win.

To change how your team's code is reviewed, edit your team's `conventions/review.md`. You do not need to change the agent.

How aiops gives the agent the right team's conventions is part of loading this repository into aiops (Jira AI-37). Until then the agent asks which team owns the code and reads or asks for that team's file.

## Using this repository in aiops

Not yet. aiops does not load this repository yet; that work is Jira AI-37. The CPS standup agent and ability are also still built into aiops. While the repository route is being built, the copies here end in `-ext` / `_ext` so both versions load side by side; the suffix goes once the built-in copies are removed.

The plan: the repository is set once in the common `aiops.toml`, aiops downloads it into the `.aiops` workspace, and all teams' agents appear in aiops next to the built-in ones, in a "Community" tab. Each user chooses which agents they see with their personal roster (Jira AI-39).

## Adding something

1. Put it in your team's folder, or in `common/` if every team can use it.
2. Agent names and ability names must be unique across the whole repository and must not match a built-in aiops agent or ability. Prefix team-specific names with the team, for example `cps-standup-report`.
3. Never add secrets, passwords, tokens, internal host names or customer data. This repository is public.
4. Check that your files load (see below), then push.

Changes go straight to `main`. There are no automated quality checks on contributions yet; they are planned for later.

## Checking that files load

From a checkout of the aiops repository, with its Python environment active, run this in the root of this repository for each folder you changed (here `cps`):

```bash
python3 -c "
from pathlib import Path
from aiops.shared.agent_loader import load_agents
from aiops.shared.ability_loader import load_abilities
print('agents:', sorted(load_agents(Path('cps/agents'))))
print('abilities:', sorted(load_abilities(Path('cps/abilities'))))
"
```

Every agent and ability in the folder must appear in the output. A file that is missing from the output has an error: aiops skips it.

## Background

This repository comes from a whiteboard session on extending aiops so that teams can own their agents and abilities instead of having them built into aiops. Jira epic AI-35.
