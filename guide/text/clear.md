# Intro

## The human

The human is the person who works with the dude: in this book, that is you. The dude writes the code, runs the commands and reads the files. The human does what the dude cannot do:

- Say what the main thing is, and what comes after it.
- Decide when there is more than one good answer.
- Look at the result and say if it is right.
- Turn what goes wrong two times into a rule, so that it does not go wrong again.

You do not have to know Claude Code well to start. You need a project of your own, a terminal, and work that you know well enough to judge.

## The dude

Two things have the name dude:

- The dude is a Claude Code session with a name, its own notes and its own rules. You talk to it, and it does the work.
- `dude` is a command that you type in the shell. It makes a dude, starts it, stops it and shows you what it uses.

A plain Claude Code session has no name of its own and starts with no notes about its work. A dude keeps both, so you can stop it today and go on with it tomorrow.

You need two things first. The first is Claude Code, installed and logged in. The agent view of Chapter 1 needs a recent version, so bring it up to date:

```
claude update
```

The second is Ruby, 3.3 or newer:

```
ruby -v
```

The Ruby that comes with a Mac is too old. You can install a newer one with Homebrew. If you don't have Homebrew, install it first from https://brew.sh. Then type these in the shell, one at a time:

1. `brew install rbenv`
2. `rbenv init`, and then open a new terminal.
3. `rbenv install -l`, to see the versions. Take the one that starts with 3.4.
4. `rbenv install 3.4.13`, with the number that you took.
5. `rbenv global 3.4.13`, with the same number.
6. `ruby -v`, to see that the new one is in use.

Then install the command:

```
gem install duder
```

The gem has the name `duder`, and the command has the name `dude`.

To remove it, stop the dude, turn off the bar if you turned it on in Chapter 2, and uninstall the gem:

```
dude off
dude bar off
gem uninstall duder
```

This removes the command. The dudes and their files stay.

When you remove the last version of duder on your computer, the uninstall also takes out what the command put in place, and each stopped dude whose files are still as `dude new` made them (next release). A dude with files that you changed stays. Your rules and your sessions stay. In your Claude Code settings, only the lines of `dude` go out, and a copy of the file is made first. Nothing is deleted: it all moves to a temp folder, and you see the path.

## Extreme vibe coding

XP said: code review is good, so pair program all the time. Testing is good, so write tests first. Integration is good, so integrate continuously.

XVC says the same thing about AI: lean into it completely. Take each XP practice and ask what it becomes when AI is fully in the loop. Not adapt it. Not water it down. Run it without the governor.

XP was limited by human execution speed. Every practice was constrained by what a human pair could actually do. AI removes those constraints. XVC isn't a reinvention of XP. It's XP ungoverned.

The Dude is the reference implementation of XVC on Claude Code. Like Rails to Ruby: not the thing itself, but an opinionated layer on top that makes a specific way of building practical.

Most vibe coding is coins thrown at a slot machine: prompt, hope, get something, throw it away, try again. No discipline, no repeatability, no quality floor.

The Dude codifies what actually works so the output is consistent and principled, not lucky.

In XVC, the Dude isn't a tool you prompt. It's the pair. A pair has opinions. A pair pushes back. A pair has a working style you develop together over time.

## The guide

Part 1 has four chapters: Bootstrap, Bar, Rules and Abide. You make one dude in Chapter 1 and use the same one to the end. Do the chapters in order, in your own project, because each one uses what you made before.

There are two places to type:

- The shell is your terminal. A command in this book goes there, if the text does not say something else.
- The session is where you talk to the dude. The text says "in the session" when a line goes there.

A line in the session that starts with `!` runs as a shell command from inside the session. You need it from Chapter 3 on.

You make your dude in Chapter 1 with `dude new`. After that, when you stop for the day, turn it off. The next time, turn it on, and the conversation goes on where it was:

```
dude off
dude on
```

Type both in the shell. With no name, they are for the dude with the name dude.

This book describes duder 0.2.6. What is marked (next release) is not in that version. To see which version you have:

```
gem list duder
```

You can also read this book with a command line beside it (next release). In the shell, go to your project folder and type `dude guide`. The guide opens in your browser. The shell shows its address and how to close it: press Ctrl-C there. The first start needs the internet, because it gets the book. Later, with no connection, it opens the last copy that it saved.

The commands run on your own computer, in the folder where you typed `dude guide`:

- Commands that only show something run at once, for example `dude ls` and `dude eli global`.
- `dude new` and `dude yolo` ask first. Type `y` to go on or `n` to stop.
- The other commands that change something, for example `dude on`, `dude off` and `dude bar on`, do not run there yet. Type them in your own terminal. The same goes for each command that does not start with `dude`, such as `git init`.

When a command does not run in the guide, the guide says so, and nothing changes.

# Part 1: Solo Dude

# Chapter 1: Bootstrap

## Yolo

`dude yolo` opens the agent view of Claude Code with the permission prompts turned off. The agent view is one screen for all your background sessions. The command runs this:

```
claude agents --dangerously-skip-permissions
```

By default, Claude asks before it edits a file or runs most commands. The sessions you start from this view don't ask. They can edit and delete files, install packages and use the network without waiting for you.

Some checks stay on. If your Claude Code settings have deny rules, those still block, and ask rules still ask. Claude can also still stop to ask you a question about the work.

Use it when you want several sessions to work in the background without stopping at every step for your approval.

Anthropic, who make Claude Code, say to use this mode only in a container or a virtual machine. You can follow this guide inside one of them. On your own computer, the risk is the one described here. If you don't want that risk, type `claude agents` wherever the guide says `dude yolo`, and answer the prompts.

Outside a container or a virtual machine, a session can reach what your user account can reach: your other files, your keys and the network. Git can bring back what you committed, but a session can change the `.git` folder too, so push your commits to have a copy somewhere else. The demo folder below has nothing to lose, so it needs no copy.

Run it in a project folder with everything committed, never in your home folder itself; a new folder inside it is fine. This makes the folder `demo` inside the folder where your terminal is, and moves you into it:

```
mkdir demo
cd demo
git init
git commit --allow-empty -m "first commit"
```

The last line makes an empty commit, so there is a point to go back to. An empty folder is enough for now. Then:

```
dude yolo
```

The first time, Claude Code asks if you trust the folder and shows a disclaimer about this mode. Accept both and the agent view opens.

`dude yolo` doesn't change your permission settings. To start sessions with your normal permissions, open the view with `claude agents` instead.

## Agent view

The agent view is part of Claude Code. It shows all your background sessions on one screen, one row for each: what is running, what needs your input and what is done. Use it when you have several separate tasks that Claude can work on without you watching each step.

To start a session, type what you want and press Enter:

```says
write a haiku about rain
```

A new row appears. The session works in the folder where you opened the view.

The rows are in groups. Needs input means that Claude waits for something only you can give. Working means that it is busy. Completed holds the sessions that finished, failed or were stopped. Look at Needs input first.

Move to a row with the arrow keys and press Enter to open the session. It is a normal Claude conversation, and the haiku is in it. Give the session a name and a color, one line at a time:

```
/rename web
/color blue
```

To go back to the rows, press the left arrow when the prompt is empty. The session goes on.

- Space shows the last output of a row without opening it, and you can reply from there.
- Ctrl+S groups the rows by folder. Claude Code remembers the choice.
- Ctrl+X stops a session. Ctrl+X again within two seconds deletes it from the list.
- `?` shows the keys.
- Esc closes the view.

The sessions don't need the view or the terminal. They go on when you close either one. If the computer sleeps, they go on when it wakes. They stop when it shuts down.

Two things to watch for. In a git repository, Claude moves a session to its own copy of the project, a worktree under `.claude/worktrees/`, before it edits files. In a folder without git, all sessions edit the same files, so don't give two of them work on the same file. And each session uses your subscription limit: ten at once use it about ten times as fast as one.

Press Esc now. The next commands are for the shell.

## New dude

A dude is a Claude Code session with a name and files of its own. It runs in the background, and it keeps its conversation when you turn it off and on again. Use one for work that goes on for longer than a single conversation.

In the shell, in your project folder:

```
dude new
```

```
made: dude
```

You gave no name, so this one is called `dude`. It is running now, in the folder where you made it.

A dude starts with the permission prompts turned off, the same as a session from `dude yolo`. What that topic says about containers, your files and your keys is true here too.

The command also makes two files in `.claude/dudes/dude/` in your project. `CLAUDE.md` says who it is: `You are dude.` `CLAUDE.local.md` is for what it must remember, such as its current work and its rules. Claude gets both when the dude is made. They are files, so what is in them stays when a long conversation is cut down to a summary.

To see what you have:

```
dude ls
```

```
  dude
  web
```

The list shows your Claude sessions too. `web` is the session you named in the agent view. It has no files, so it isn't a dude.

To talk to the dude, run `dude yolo`, move to its row and press Enter. Tell it something it can't know:

```says
the release is on Friday
```

Go back with the left arrow, close the view with Esc, and turn the dude off in the shell:

```
dude off
```

```
off: dude
```

This stops the session and keeps the conversation. If the dude is in the middle of some work, you get `failed: dude: busy` and nothing stops. Wait until it is done and run the command again. To start it again:

```
dude on
```

```
on: dude
```

Run `dude yolo`, open its row again and ask when the release is. It knows, because it is the same conversation.

You can make more than one, each with its own name and color:

```
dude new api color blue
```

```
made: api
```

The colors are red, blue, green, yellow, purple, orange, pink and cyan. A command with no name is for the dude called `dude`. For any other, say the name: `dude api off` and `dude api on`. `dude off api` works too.

To change a name:

```
dude api mv backend
```

```
api is backend now
```

The conversation and the color stay, and the two files move to the folder with the new name. Change it back:

```
dude backend mv api
```

```
backend is api now
```

When you don't need a dude any more, remove it:

```
dude rm
```

```
removed: dude
```

There was no name, so this removed `dude`. It turns the dude off and marks it as removed: `dude ls` shows the name struck through. The files and the conversation are kept, so you can bring it back:

```
dude -rm
```

```
back: dude
```

The dude is on again, with its conversation, so you do not need `dude on`.

`dude rm api` and `dude api rm` both remove `api`. Check the name before you press Enter, because the command doesn't ask. Keep `dude` for the next chapters.

# Chapter 2: Bar

This chapter turns on the bar, one line at the bottom of the dude's session. Turn it on now, because Chapter 4 needs it.

## Brain

The brain is the context of a dude: everything Claude has in front of it in this conversation. It has a fixed size. What is not in it, Claude does not know, or has to read again.

The dude bar is a line at the bottom of the session. Its first piece shows how full the brain is. Look at it in a long conversation, and before you start a new job in an old one.

Turn the bar on in the shell:

```
dude bar on
```

```
bar is on
```

If you already have a status line of your own, you get `another status line is there` and nothing changes. To use the dude bar, open `~/.claude/settings.json`, keep a copy of the `statusLine` entry, and delete all of it, from `"statusLine"` to its closing brace, with the comma after it. If it is the last entry, delete the comma before it. Then run the command again.

Open the session of the dude and send a message. The bar is at the bottom:

```
🧠 ██▓▓▓░░░░ 🌞 ████░░░░░ 🌛 ██░░░░░░░ 🐸⁸🎭²
```

If a session that was already running shows no bar, stop the dude with `dude off`, start it with `dude on` and open it again.

After the brain come the sun and the moon, then the models; each has its own topic. The brain has nine blocks:

- Solid: what was there when the session started, such as Claude's own instructions, its tools and your rules.
- Shaded: the conversation, which is your messages, the answers and the files that were read.
- Light: free space.

The color tells you how much is used. Green is up to a third, yellow is up to two thirds, and red is more than that. In the line above five of nine blocks are used, so the brain is yellow.

When Claude runs out of space, it does a compact: it replaces the conversation with a summary and goes on from there. Details that are not in the summary are gone from the brain. When the brain is red, finish the job you are on and do the compact yourself before the next one, so that it does not happen in the middle of a job. Type this in the session:

```
/compact
```

You can also see the bar without opening the session (next release). The first command prints the whole line in the shell, and the second prints only the brain:

```
dude bar
dude bar brain
```

If the dude has not shown a bar yet, you get `no bar yet for dude` (next release).

You can take the brain out of the bar and put it back (next release):

```
dude bar brain off
```

```
brain is off
```

```
dude bar brain on
```

```
brain is on
```

## Sun and moon

A Claude subscription has two usage limits: one for five hours and one for seven days. The sun shows the five hour limit, and the moon shows the seven day limit. Look at them before you start a big job, or when you have several dudes at work.

```
🌞 ████░░░░░ 🌛 ██░░░░░░░
```

The length is how much of the limit you have used. The color compares that with how much of the time has gone by:

- Green: you use the limit more slowly than the time goes by. It will last.
- Yellow: you use it faster than the time goes by, up to twice as fast.
- Red: you use it more than twice as fast.

Say the sun above is at 45 percent. Its color depends on when you look:

- Three hours into the five, it is green.
- Two hours into the five, it is yellow.
- One hour into the five, it is red.

So a long green bar is fine, and a short red bar is a warning. The moon works in the same way over seven days.

At 100 percent the bar is full, and nothing is left until the limit starts again. The color can still be yellow then, or red: it shows the pace, not what is left.

If your company pays by the token on an enterprise plan, the sun is for what you spent today and the moon is for what you spent this month. The blocks show how much that is of a budget. For the moon, the budget is the monthly limit. For the sun, it is what was left of that limit at the start of the day, divided by the days left in the month, today included. duder 0.2.6 counts with a fixed limit of 175 dollars a month. The next version takes the limit of your plan, and if no limit is known, you see dollars and no blocks (next release).

The bar only shows the usage. It does not slow the dude down, and it does not stop it at red. To use less, choose a smaller model in the session. From small to large, they are Haiku, Sonnet, Opus and Fable:

```
/model
```

It opens a list. Pick a model, and the dude goes on with the same conversation.

To take the sun and the moon out of the bar, type this in the shell:

```
dude bar usage off
```

```
usage is off
```

`dude bar usage on` puts them back.

## Models

Claude comes in several models. A small one is quick and uses less of your limit, and a large one is better at hard work. The last piece of the bar shows which models did the work in this session. Look at it when the sun or the moon is red, to see if a large model does work that a small one can do.

```
🐸⁸🎭²
```

Each model has its own sign:

- 🐸 Haiku
- 🎸 Sonnet
- 🎭 Opus
- 🦄 Fable

The small number is the share of the answers in this session, out of ten. Here Haiku gave eight and Opus gave two. The model that is running now has a color behind it. On an enterprise plan you see only the model that is running, with no number.

There are two ways to change who does the work. To change the model of the session, type `/model` in it. To keep the model and give only the small work to another one, ask for a subagent. A subagent is a second Claude with its own model and its own context: it does one job and reports back. Its answers count in the numbers too. Type this in the session:

```says
use a Haiku subagent for the small work
```

To take the models out of the bar, type this in the shell:

```
dude bar models off
```

```
models is off
```

`dude bar models on` puts them back. To turn the whole bar off:

```
dude bar off
```

```
bar is off
```

Your other Claude settings stay as they were. If you took out a status line of your own, `dude bar off` does not put it back. On the day that you stop using the dude bar, add your copy again.

For now, turn the bar on again with `dude bar on` and `dude bar models on`: Chapter 4 uses both.

# Chapter 3: Rules

## Global

The global is the file `~/.claude/CLAUDE.md`. Claude Code reads it at the start of every session, in every project, so all your dudes get the same one. Put a rule there when it is true for all your work and you do not want to type it again in each session.

Open `~/.claude/CLAUDE.md` in your editor. If it is not there, make it with the lines below. If it is there, keep what you have and add them:

```
# Core rules

- run the tests before a commit

# Shortcuts

- tldr: say it again in one line
```

Core rules are for how the work is done. A shortcut is one word that you type in place of a longer request: the word comes first, and what it means comes after the colon.

You can read the file in the shell, without an editor:

```
dude global
```

That prints all of it. To print one section, add its name. A part of the name is enough:

```
dude global short
```

```
# Shortcuts

- tldr: say it again in one line
```

If no section has that name, you get `no section named` and the word that you typed.

A session that is already running has read the file as it was before your change. Stop the dude and start it again in the shell, and it reads the new one. The conversation stays:

```
dude off
```

```
off: dude
```

```
dude on
```

```
on: dude
```

To try the shortcut, open the session, ask for something with a long answer, for example how time zones work, and then type:

```
tldr
```

The dude gives the same answer in one line.

## Local

The local is the file `CLAUDE.local.md` in `.claude/dudes/dude/` of your project. The global is for all your dudes, and the local is for one. It keeps what this dude must not forget: a compact cuts the conversation down to a summary, but the file stays.

It has three sections:

- Riley: the main thing that the dude works on. There is only one.
- Todo: the work that comes after the riley.
- Rules: the rules that are only for this dude.

You do not have to edit the file. Tell the dude in its session what to write:

```says
The main thing is: ship the demo. Write it in your local as the riley.
```

The dude writes it in its own words, so your file can differ a little from this one:

```
## Riley

- riley: ship the demo

## Todo

- readme: add a picture

## Rules

- tests: run them before a push
```

To see what is in the file, type this in the session. The `!` at the start runs the line as a shell command, and it does not go to the dude as a message:

```
! dude local riley
```

```
## Riley

- riley: ship the demo
```

The word after `dude local` is the section that you want to see. With no word after it, `! dude local` prints the whole file. The command works only in a session, because it prints the local of the dude that you are in. In a plain shell you get this:

```
dude local
```

```
failed: no session
```

## Eli

Eli checks the form of your global. It comes with duder, so you have it already. Eli reads `~/.claude/CLAUDE.md` and prints one line for each fault. Claude reads that file in every session, so a long or untidy file takes space in every brain. Run Eli each time after you change the file.

In the shell:

```
dude eli global
```

If there is no fault, it prints nothing.

To see a fault, open the file, go to the line with `tldr`, change the `-` at the start to `*`, save the file and run the command again:

```
~/.claude/CLAUDE.md:7 Shortcuts mark * is not -
```

Each line starts with the file and the line number, then comes the section, if there is one, and then what is wrong. Your line number can differ. Change the `*` back to `-` and run the command one more time. It prints nothing again.

These are the faults that you see most. The file and the line number, which come first in each one, are left out here:

- `lines 208 > 200`: the file is too long.
- `Core rules bullets 8 > 7`: the section has too many rules. Shortcuts can have twenty.
- `Core rules chars 279 > 255`: the rule is too long.
- `Core rules is missing`: the file has no section with that name. Add one. In the next release you do not need it.
- `Music is not a region`: Eli calls a section a region, and it does not know this name. Use one of these: Core rules, KLD is always on, Dudes, Projects, Delegate like a boss (abide), Baby steps, Haiku, Shortcuts, Pro, Perms, Git, Plan mode, Wispr, Compact instructions. Capitals do not matter. In the next release you can use any name.
- `Git link a.md is not there`: in the section Git, a link such as `[x](a.md)` points to a file that does not exist. Correct the name of the file or take the link out.

Eli never changes the file. It checks only the form, and it does not know if a rule is a good one.

# Chapter 4: Abide

## Minion

A minion is a subagent: a second Claude that the dude starts for one job. It has its own brain. It does the job, sends back a short answer and stops. What it read on the way stays out of the brain of the dude.

Use a minion for work that reads a lot and needs little thinking, such as a search in many files, a test run or a long log. The dude keeps its brain free for the decisions, and a small model does the reading.

Make a shortcut for it. In `~/.claude/CLAUDE.md`, add the last line here under Shortcuts:

```
# Shortcuts

- tldr: say it again in one line
- abide: send a minion on haiku for the legwork
```

Check the file with `dude eli global`. Then start the dude again in the shell, so that it reads the new line:

```
dude off
dude on
```

Open the session, look at the brain in the bar, and give the dude a job with the shortcut in front:

```says
abide: find every place where we read an environment variable, and list the file and line
```

The dude starts a minion and tells you when the list is there. Look at the bar again: the brain has grown only a little, and the share of Haiku 🐸 can go up.

A minion does not know your conversation. It gets only the job that the dude writes for it, so a job must be small and clear:

- Say what must come back, in one sentence. If you cannot, cut the job into smaller ones.
- Good: "list each file that reads an environment variable, with the line".
- Bad: "look into the config and improve it". The answer is long, and the dude has to read all of it.

A minion can get lost, and from outside it looks the same as one that works. So with the hooks of this chapter on (the topic Hooks turns them on), a minion has ten minutes for a job (next release). After that, the next time the minion uses a tool, it gets this line. The line goes to the minion, not to you:

```
time is up: report what is done and what is left, then stop
```

The dude sends the next minion, and it must not give it the same job again. If it does, type this in its session:

```says
take what is left, cut it into smaller parts, and send a minion for the first part
```

## Recap

Recap saves your own words before a compact (next release). A compact replaces the conversation with a summary, and a summary can drop something that you asked for. Recap writes what you typed into the local of the dude, and the local is a file, so it stays.

It works in two steps:

1. Just before the compact, `dude recap` takes each message that you typed since the last recap and adds it to the local, word for word, in a section with the name New. The answers of the dude are left out.
2. Just after the compact, the dude is told where its local is and what to do with the new section:

```says
Merge its New section into Todo and Rules, then remove the New section and its heading.
```

After your next message, the dude puts each one where it belongs and removes the New section. The next compact makes a new one.

You do not type `dude recap` yourself. A hook runs it, and the next topic turns the hooks on.

## Hooks

A hook is a command that Claude Code runs by itself at a fixed moment, for example before each use of a tool. A line in CLAUDE.md is a request: Claude follows it most of the time, but not always. A hook runs every time. Use a hook for what must never be forgotten.

All steps of this topic need the next release: with duder 0.2.6 you can read them, but not do them yet.

One command turns on the three hooks of this chapter (next release). In the shell:

```
dude hooks on
```

```
hooks are on
```

They are written in `~/.claude/settings.json`:

- Before a dude or its minion uses a tool, `dude minion` runs. It makes the dude send a minion, and it holds the minion to its ten minutes.
- Before a compact, `dude recap` runs and saves your words.
- After a compact, `dude recap` runs again and tells the dude to merge them.

The first hook does the work of the `abide` shortcut, without the word. When the dude tries to run a command, change a file, search or go to the web itself, the hook stops it, and the dude reads:

```
send the minion
```

When it tries to read a file itself:

```
send the minion, and ask for only what you need
```

When it sends the minion without the model haiku:

```
send the minion with model haiku
```

When it wants to wait for the minion:

```
send the minion in the background
```

When it sends a fork of itself and not a minion:

```
send a haiku minion, not a fork
```

These lines are for the dude. You have nothing to do when you see one. The dude can still read and write its own local. The hook is for all your dudes and their minions, and not for a plain `claude` session.

A dude that is already running gets the hooks after a few seconds. If nothing changes, stop it and start it again.

To see recap work with the hooks on, type this in the session of the dude:

```says
add a picture to the readme
```

Wait for the answer, and then type:

```
/compact
```

When the compact is done, look at the new section:

```
! dude local new
```

```
## New

- the release is on Friday
- ...
- add a picture to the readme
```

This is the first recap of the session, so your messages from Chapter 1 are there too, as you typed them. The three dots stand for the messages in between; on your screen you see all of them. If there is no New section, and the dude has not merged it yet, run `dude hooks on` and do the compact again.

Send the dude another message, so that it does the merge. Then `! dude local new` says that there is no section named new, and `! dude local todo` shows the picture.

To turn the three hooks off, use this in the shell. Hooks that you made yourself stay:

```
dude hooks off
```

```
hooks are off
```
