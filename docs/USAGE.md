# Usage guide

All commands accept `--data FILE` (before the command). Without it the planner uses the
`TRAINPLAN_DATA` environment variable, then `./trainplan.json`. Work on a copy of
`data/sample.json` if you want to try the commands with ready-made data:

~~~bash
cp data/sample.json my-plan.json
export TRAINPLAN_DATA=my-plan.json
~~~

## Commands

| Command | What it does |
|---|---|
| `add-participant NAME [ORG]` | Adds a person, prints their id (P1, P2, ...) |
| `add-session TITLE DATE START END [--venue V] [--capacity N]` | Adds a session (S1, S2, ...). Date is `YYYY-MM-DD`, times are 24-hour `HH:MM`. Default capacity is 20 |
| `enroll P S` | Enrols participant P in session S. Refused if the session is full, the person is already in it, or they are booked in an overlapping session |
| `attend P S` | Marks an enrolled participant as having attended |
| `schedule` | Lists sessions sorted by date and start time with seats used |
| `participants` | Lists participants |
| `conflicts` | Lists sessions that overlap in the same venue |
| `report` | Markdown attendance table with overall rate |
| `report --csv` | CSV roster: one row per enrolment, with an attended yes/no column |
| `version`, `help` | Self-explanatory |

## Exit codes

* `0` success
* `1` a problem with your input (unknown id, full session, bad date, corrupt data file); the message starts with `Error:`
* `2` unknown command

## Example session

~~~text
$ trainplan add-participant "Rima Akter" "Field Team"
Added P1: Rima Akter
$ trainplan add-session "First aid" 2027-04-01 09:00 12:00 --venue Hall --capacity 3
Added S1: First aid on 2027-04-01 09:00-12:00
$ trainplan enroll P1 S1
Enrolled P1 in S1 (2 seats left)
$ trainplan attend P1 S1
Marked P1 as attended in S1
~~~

## Notes on the rules

* Two sessions overlap only if they are on the same date and their time ranges intersect.
  Back-to-back sessions (one ends at 11:00, the next starts at 11:00) are allowed.
* Venue conflicts compare venue names ignoring upper/lower case; sessions with no venue are never reported.
* Ids are never reused within a data file because a new id is always one higher than the current largest.
