### Dude
A long-running background session with one job.

### Dom
A bounded context with one don.

### Don
The boss of a dom. It belongs to that one dom, and it is forked: a fork takes all of its don and adds one feature.

### Solo
A singleton. There is only one of it, and it has no forks.

### Idol
A prototype. Each dom gets its own clone, which adapts to that dom.

### Fork
A dude that takes all of its don and adds one feature, shown as `don ⑂ fork`.

### Minion
The default sub of a dude. It does the legwork: read, search, run and write.

### Local
The `CLAUDE.local.md` of a dude. It is the current state, not a log.

### Riley
The thing that must stay the main thing.

### Nag
Work that a dude did not do because it wanted a yes.

### Card
An item on the board. Each card here is one page.

### Live
A dude whose session runs now.

### Home
The folder of a dude. Its local is there.

### Filter
A word that narrows a set to fewer dudes.

### Minus word
A word with a leading minus, like -forks. It takes dudes out of a set.

### Roster
The list of every dom and dude. Each dude has one row in it.

### Section
A heading in a local, like Riley, Todo, Rules or Plans.

### Hook
A script that Claude Code runs at a fixed event, like the start of a session.

### Compaction
When the context is full, Claude Code cuts it to a summary.

### Kind
The type of a dude or a file, like don, fork or local. Each kind has its own rules.

### Key
The first words of a row, before the colon. A section uses a key one time.

### Cap
A hard limit, like 10 rows in Todo.

### Wip
The work branch. All work goes on wip, never on main.

### Cukes
The cucumber specs of the dude gem. CI runs them on each push.

### Sub
A subagent. A dude sends it the legwork: each read, edit and run.

### Brief
The prompt a dude gives its sub or a coder: what to do, not how.

### Go
The human's order to start. A go given one time binds every dude.

### Abide
Do the work with no ask. The dude abides.

### Amigo
One of the three amigos, the roles that agree on a feature before the code.

### Wake
A resume of the session of a dude that is not live.

### Twins
Two live sessions with one name.

### Kaizen
A short daily meeting that makes the skill of a dude better.

### DUDE-PUB
The board column of done cards. Each page of this book comes from a card there.
