# Intro

## The human

## The dude

There's the dude, who is Claude Code with a name, some notes and a few habits. And there's `dude`, the command you type, which gives him all that.

You need Claude Code, installed, logged in and up to date (`claude update`), because the agent view, the screen we'll work from, needs a recent one. You also need Ruby, 3.3 or newer:

```
ruby -v
```

If you're on a Mac and never touched Ruby, the one that came with it is too old. Get a newer one with rbenv or Homebrew or whatever you already trust, open a new terminal, and run `ruby -v` again. Then:

```
gem install duder
```

The gem is called `duder` and the command is `dude`.

To leave, turn him off and uninstall him:

```
dude off
gem uninstall duder
```

With today's version, 0.2.6, the second line removes only the command. Whatever he put in place stays: the dudes and their files, and the bar from Chapter 2 if it's on, so run `dude bar off` first if you turned it on.

The tidy way out comes in the next release. It's written and it works, but it isn't in 0.2.6, and I mark things like that (next release). With that one he takes his own things with him, along with any dude you made and never wrote anything for. Your settings, your rules and your sessions stay. Nothing gets deleted, either: it all moves to a temp folder, and he prints the path.

## Extreme vibe coding

XP said: code review is good, so pair program all the time. Testing is good, so write tests first. Integration is good, so integrate continuously.

XVC says the same thing about AI: lean into it completely. Take each XP practice and ask what it becomes when AI is fully in the loop. Not adapt it. Not water it down. Run it without the governor.

XP was limited by human execution speed. Every practice was constrained by what a human pair could actually do. AI removes those constraints. XVC isn't a reinvention of XP. It's XP ungoverned.

The Dude is the reference implementation of XVC on Claude Code. Like Rails to Ruby: not the thing itself, but an opinionated layer on top that makes a specific way of building practical.

Most vibe coding is coins thrown at a slot machine: prompt, hope, get something, throw it away, try again. No discipline, no repeatability, no quality floor.

The Dude codifies what actually works so the output is consistent and principled, not lucky.

In XVC, the Dude isn't a tool you prompt. It's the pair. A pair has opinions. A pair pushes back. A pair has a working style you develop together over time.

## The guide

Those are the four chapters of Part 1: Bootstrap, Bar, Rules and Abide. You'll make one dude at the start and keep him until the end, and he'll get better as he goes. Follow along with your own terminal, in order, because later chapters use what you made in the earlier ones.

There are two places to type, and mixing them up is the easiest mistake to make in here. One is the shell, the plain terminal. If I don't say otherwise, that's where a command goes. The other is his session, where you're talking to him, and I'll say "tell him" or "in the session" when I mean that one. A line in the session that starts with `!` is a shell command run from inside the conversation, and you'll need it in Chapter 3.

The first two commands to learn are:

```
dude off
dude on
```

The first turns him off, the second brings him back. There's no name in them, so they're about the dude called dude, and they never touch anybody else. If you mean somebody else, you say who. He doesn't exist yet, so don't type them now. You'll make him in Chapter 1 with `dude new`, and they'll work from then on.

The things marked (next release) aren't in duder 0.2.6, the version this book was written with. Read them, and try them when they arrive. `gem list duder` shows which version you have, and a later one may have them already.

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

Anthropic, who make Claude Code, say to use this mode only in a container or a virtual machine. Outside one, a session can reach what your user account can reach: your other files, your keys and the network. Git can bring back what you committed, but a session can change the `.git` folder too, so push your commits to have a copy somewhere else.

Run it in a project folder with everything committed, never in your home folder. To make a new one:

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

Open its row again and ask when the release is. It knows, because it is the same conversation.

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

If you already have a status line of your own, you get `another status line is there` and nothing changes. To use the dude bar, take out `statusLine` in `~/.claude/settings.json` and run the command again.

Open the session of the dude and send a message. The bar is at the bottom:

```
🧠 ██▓▓▓░░░░ 🌞 ████░░░░░ 🌛 ██░░░░░░░ 🐸⁸🎭²
```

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

If your company pays by the token on an enterprise plan, the sun is what you spent today and the moon is what you spent this month. If no limit is known, you see dollars and no blocks (next release).

The bar only shows the usage. It does not slow the dude down, and it does not stop it at red. To use less, choose a smaller model in the session:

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

Your other Claude settings stay as they were. Turn it on again with `dude bar on` and `dude bar models on`: Chapter 4 uses both.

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

`! dude local` prints the whole file. The command works only in a session, because it prints the local of the dude that you are in. In a plain shell you get this:

```
dude local
```

```
failed: no session
```

## Eli

Eli checks the form of your global. It reads `~/.claude/CLAUDE.md` and prints one line for each fault. Claude reads that file in every session, so a long or untidy file takes space in every brain. Run Eli each time after you change the file.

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

These are the faults that you see most. In each one the file and the line number come first:

- `lines 208 > 200`: the file is too long.
- `Core rules bullets 8 > 7`: the section has too many rules. Shortcuts can have twenty.
- `Core rules chars 279 > 255`: the rule is too long.
- `Core rules is missing`: the file has no section with that name. In the next release you do not need it.
- `Music is not a region`: Eli calls a section a region, and it does not know this name. In the next release you can use any name.
- `Git link a.md is not there`: a rule names a file that does not exist.

Eli never changes the file. It checks only the form, and it does not know if a rule is a good one.

# Chapter 4: Abide

## Minion

It's a subagent: a second Claude. It gets the errand. All that reached his brain was the errand and the answer.

Add a line under Shortcuts, in `~/.claude/CLAUDE.md`:

```
# Shortcuts

- tldr: say it again in one line
- abide: send a minion on haiku for the legwork
```

Run `dude eli global`.

```
dude off
dude on
```

Open his row. Before you type anything, look at the bar and remember it. Then give him something:

```says
abide: find every place where we read an environment variable, and list the file and line
```

You'll see him send somebody. When the list is back, look at the bar again. The brain has hardly moved, and Haiku's number has a reason to go up. If you want to see the other version, ask for the same kind of search without the word, and watch the shaded blocks come in.

The errand is where it goes wrong. "Look into the config and improve it" is bad. The minion wasn't here for the conversation. It'll come back with something large and confident, and now the dude has to read all that, and you've lost what you saved.

So cut the work small. If you can't say in one sentence what should come back, it's not an errand yet.

You'll still get one wrong now and then, and you won't notice, because a minion that's lost looks the same as a minion that's busy. So a minion gets ten minutes for a job (next release). After that, the next time it reaches for anything, it's told:

```
time is up: report what is done and what is left, then stop
```

That's a hook, and the hooks are at the end of this chapter.

Don't send the next one out with the same errand. It'll get lost in the same place. Take what's left and cut a smaller piece off it. XP people called it baby steps: a step so small that it's hard to get wrong, then look where you are, then the next one. And when a step didn't work, you didn't push harder, you took a smaller one.

Picking the next step is what the big model is for.

## Recap

A summary keeps what seems important to whoever writes it.

Minions make the compact come later. It still comes. Recap is for when it does (next release).

Just before the compact, `dude recap` takes what you typed since the last one and puts it in his local, word for word, in a section called New. It takes your words and leaves out what he said, which is most of the volume and which he can work out again. What you said you wanted, he can't work out from anywhere else.

Then the compact happens, the talk becomes a summary, and as he comes back he's told where his local is and what to do with it:

```says
Merge its New section into Todo and Rules, then empty it.
```

So he goes through your sentences one at a time. When he's done, New is empty and the local is short again.

You never type `dude recap` yourself. Something else has to run it.

## Hooks

A line in CLAUDE.md is a request. He'll follow it nearly always, and there's no setting that makes nearly always into always, because he's weighing it against everything else. A hook is a different kind of thing. Claude Code itself runs a command at a certain moment, every time, and nobody has to remember or agree.

Whatever has to happen every time goes in code. Keep the model for the things that need somebody to think.

One command puts in three hooks (next release):

```
dude hooks on
```

```
hooks are on
```

They live in `~/.claude/settings.json`, and it's worth opening it once.

- Before he or a minion uses a tool, `dude minion`. It holds the minion to its ten minutes too.
- Before the compact, `dude recap`.
- After the compact, `dude recap` again, and this time it tells him to merge New.

The first one is the shortcut from before. When he tries to run a command, change a file or look something up himself, he's stopped, and he's told:

```
send the minion
```

Even when he only wants a quick look at one file, he's told:

```
send the minion, and ask for only what you need
```

It's strict about how he sends one, too. If he picks the big model for the errand, he's told:

```
send the minion with model haiku
```

And if he wants to wait until it's back:

```
send the minion in the background
```

His own local is still his, to read and to write in. The hook is for every dude you have, and for their minions. If you open a plain `claude`, it stays out of your way.

The minion runs the commands now, and nobody's asking you about those either. For your files you still have what you had in Chapter 1: a container, or a commit.

He doesn't need a restart this time. In a moment he has them, and nothing on the screen tells you, so wait a little and try it.

That's for the day the hooks arrive, so read this last part now and type it then. Without them, `/compact` still squeezes the talk, but nothing saves your words first. Once they're on, tell him, in his session:

```
wash the car
```

Let him answer whatever he answers. Then type:

```
/compact
```

And when it's done, quickly, before he gets around to it:

```
! dude local new
```

```
## New

- the release is on Friday
- ...
- wash the car
```

There it is, the way you typed it. He may wait for your next message before he empties New, so say something to him, then ask again. Now it's empty, and the car's in his Todo. If you ever want the hooks out, `dude hooks off` takes out those three and leaves any that you put in yourself.
