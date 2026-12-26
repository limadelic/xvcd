# Intro

## The human

## The dude

- the dude: Claude Code with a name, some notes and a few habits
- `dude`: the command you type, which gives him all that

You need Claude Code, installed, logged in and up to date (`claude update`), because the agent view needs a recent one. You also need Ruby, 3.3 or newer. This goes in your own terminal:

```
you$ ruby -v
```

The Ruby that comes with a Mac is too old. Get a newer one with rbenv or Homebrew or whatever you already trust, open a new terminal, and ask again.

Then:

```
you$ gem install duder
```

The gem is `duder`. The command is `dude`.

This is how you leave.

Don't type it tonight:

```
you$ dude off
you$ gem uninstall duder
```

With today's version, 0.2.6, the second line removes only the command. What it put in place stays: the dudes and their files, and the bar from Chapter 2 if it's on. If you turned the bar on, run `dude bar off` first.

The tidy way out comes in the next release (next release). It's written and it works, but it isn't in 0.2.6. With that one the gem takes its own things with it, along with any dude you made and never wrote anything for. Your settings, your rules and your sessions stay. Nothing gets deleted: it all moves to a temp folder, and the command prints the path.

## Extreme vibe coding

## The guide

That's Part 1: Bootstrap, Bar, Rules and Abide. You make one dude at the start and keep him until the end. Go in order, because the later chapters use what you made in the earlier ones.

The front of the line tells you which one:

- `dude:~$` is this prompt.
- `you$` is your own terminal, on your own machine.
- `>` is his session, where you talk to him. A line there that starts with `!` is a shell command run from inside the conversation. You'll need it in Chapter 3.

You don't type the front, only what comes after it.

It takes the words of the book, like `ls`, `cat` and `next`, and it takes `dude` and `claude`. On xvcd.org those two are tapes: you type the line, and you see what came back. For it to happen to you, type the same line in your own terminal.

`ls` shows you the book. `dude ls` shows you the dudes.

```
dude off
dude on
```

There's no name in them, so they're about the dude called dude, and they never touch anybody else. For somebody else, you say who. Yours doesn't exist yet, so don't type them now. You make him in Chapter 1 with `dude new`.

What's marked (next release) isn't in duder 0.2.6, the version this book was written with. `gem list duder`, in your own terminal, shows which one you have. A later one may have it already.

```
dude:~$ next
```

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
mkdir rug
cd rug
git init
git commit --allow-empty -m "before the dude"
```

The last line makes an empty commit, so there is a point to go back to. An empty folder is enough for now. Then:

```
dude yolo
```

The first time, Claude Code asks if you trust the folder and shows a disclaimer about this mode. Accept both and the agent view opens.

`dude yolo` doesn't change your permission settings. To start sessions with your normal permissions, open the view with `claude agents` instead.

## Agent view

It comes with Claude Code. Each session gets a row, and one look tells you who needs you.

Yours has no rows yet. Start with something small. In the view, type this and press Enter:

```
> write a haiku about bowling
```

The rows sit in groups: Needs input, Working, Completed.

Move to the row and press Enter. Now you're inside the session, an ordinary Claude conversation, and there's your haiku.

While you're in there, give the session a name and a color, one line at a time:

```
> /rename donny
> /color blue
```

To get out, make sure the prompt is empty and press the left arrow. You're back with the rows, and the blue one says donny. And he didn't stop because you left.

A few more keys:

- Space on a row lets you peek without going in, and you can reply from there.
- Ctrl+S groups the rows by folder instead. It remembers, so press it once.
- `?` shows all the keys.
- Esc closes the view. The sessions go on without you.

Two sessions in the same folder can edit the same file at the same time, and neither knows about the other. For now, let one of them touch the code.

Press Esc.

## New dude

In the same project folder:

```
dude:~$ dude new
made: dude
```

Type it in your own terminal and there's one that's yours, already running in the background.

He lives in the folder you were in when you made him, but `dude on`, `dude off` and `dude ls` work from any folder. He has two small files, in `.claude/dudes/dude/` of your project, away from the conversation. One says `You are dude.` The other is for his notes, and it's nearly empty. When the conversation gets squeezed, the files don't, so he always knows at least who he is. Chapter 3 is about filling them in.

This one only lists, it doesn't change anything:

```
dude:~$ dude ls
  dude
```

```
you$ dude ls
  dude
  donny
```

It lists your Claude sessions too, so Donny's on it. That doesn't make him a dude. He has no files, only the conversation.

To talk to the dude, go back to the view with `dude yolo`, find his row, and press Enter.

Leave with the left arrow, close the view with Esc:

```
dude:~$ dude off
off: dude
```

He's stopped now.

When you want him back:

```
dude:~$ dude on
on: dude
```

Go back in with `dude yolo`, open his row again.

Make Walter:

```
dude:~$ dude new walter color blue
made: walter
```

Nobody owns a color here. Commands for Walter need his name: `dude walter off` turns him off, and `dude walter on` wakes him up. `dude off walter` works too.

If you got the name wrong, change it:

```
dude:~$ dude walter mv smokey
walter is smokey now
```

It's the same dude, with the same conversation and the same color.

```
dude:~$ dude smokey mv walter
smokey is walter now
```

And when you're done with somebody:

```
dude:~$ dude rm
removed: dude
```

There was no name in that one, so it was the dude himself.

Run `dude ls` and you'll still see him, struck through. This brings him back:

```
dude:~$ dude -rm
back: dude
```

With a name, like `dude rm walter`, it's Walter who goes, and `dude walter rm` is the same. Careful with the short one.

```
dude:~$ next
```

# Chapter 2: Bar

This chapter turns on one line at the bottom of his session. Turn it on, because Chapter 4 needs it.

## Brain

```
dude:~$ dude bar on
bar is on
```

If that was a tape, type it in your own terminal too, or there'll be nothing at the bottom to look at.

If you already had a status line of your own, it says `another status line is there` and leaves yours alone. To use this one you'd have to take yours out first. It's `statusLine` in `~/.claude/settings.json`.

Go back in with `dude yolo`, open his row and say something to him. Look at the bottom:

```
🧠 ██▓▓▓░░░░ 🌞 ████░░░░░ 🌛 ██░░░░░░░ 🐸⁸🎭²
```

Take the first piece only. The brain is his context, everything he has in his head right now, and it has a size. What isn't in there he doesn't know, or he has to go and read it again.

- **Solid blocks:** Claude's own instructions, its tools, and your rules, once you have some.
- **Shaded blocks:** Every question you asked, every answer he gave, every file he read, whole.
- **Light blocks:** room.

He starts green. Past a third he's yellow, past two thirds he's red.

When full, Claude squeezes the talk.

It's called a compact. The whole talk becomes a summary, and he goes on from the summary. You can ask for it yourself, in his session:

```
> /compact
```

You can have the line without going into the session (next release). This one prints all of it in the shell:

```
dude:~$ dude bar
```

And this one prints one piece of it, here the brain:

```
dude:~$ dude bar brain
```

If he hasn't had a bar yet, it says `no bar yet for dude`. You can also take a piece away:

```
dude:~$ dude bar brain off
brain is off
```

Put the brain back with `dude bar brain on`.

## Sun and moon

The sun and the moon are the tab:

```
🌞 ████░░░░░ 🌛 ██░░░░░░░
```

On a subscription, the sun is the five hour limit and the moon is the seven day limit. The length is how much of it you've used.

The color is about pace. That sun is a bit under half:

- **You're three hours into the five:** you use it slower than time goes by. Green.
- **You're one hour in:** almost half is gone in a fifth of the time, more than twice as fast as the clock. The same four blocks are red.
- **In between:** faster than the clock, but not that fast. Yellow.

So a long green bar is fine, and a short red one means something runs hotter than you think. The moon works the same way, with a week in place of the evening.

If your company pays by the token on an enterprise plan, you get dollars there: the sun is what you spent today, the moon what you spent this month. With no known limit to compare with, you get the dollars and no blocks (next release).

The bar only shows you. It won't slow him down and it won't stop him at red. Give him a smaller model, in his session:

```
> /model
```

It opens a list, you pick one, and he goes on with the same conversation.

Take it off the bar:

```
dude:~$ dude bar usage off
usage is off
```

`dude bar usage on` brings it back.

## Models

The last piece of the bar shows who's been doing the work:

```
🐸⁸🎭²
```

There are four of them:

- 🐸 Haiku, the small quick one.
- 🎸 Sonnet
- 🎭 Opus
- 🦄 Fable

The little number is the share of the answers in this session, out of ten. The one running right now has a color behind it. On an enterprise plan you only see the one that's running.

You can switch with `/model`. Or he sends a helper, a second Claude with its own model, to do an errand and report back, and the helpers count in these numbers.

This one goes off too:

```
dude:~$ dude bar models off
models is off
```

And the whole line:

```
dude:~$ dude bar off
bar is off
```

The rest of your settings stay as they were. Now turn it on again, and the models too.

```
dude:~$ next
```

# Chapter 3: Rules

## Global

Claude Code reads one file at the start of every session, whatever the project: `~/.claude/CLAUDE.md`. We call it the global, since every dude you have reads the same one.

Open `~/.claude/CLAUDE.md`. If it's not there, create it. If it is, keep what you have and add to it. Here's a whole one to start from:

```
# Core rules

- run the tests before a commit

# Shortcuts

- tldr: say it again in one line
```

The first section is how things are done here. A shortcut is a word, and the line says what he does when you type that word.

This prints the whole thing:

```
dude:~$ dude global
# Core rules

- run the tests before a commit

# Shortcuts

- tldr: say it again in one line
```

For one section, add its name. Part of the name is enough:

```
dude:~$ dude global short
# Shortcuts

- tldr: say it again in one line
```

He read the file when he started, before your lines were in it. So he has to come in again:

```
dude:~$ dude off
dude:~$ dude on
```

If that was a tape, type both in your own terminal too, or he still hasn't read a word of it.

Open his row and ask him to explain something with a lot of history, like time zones. Let him go on. Then:

```
> tldr
```

One line.

Every line is in his head from the first minute, in every session.

## Local

His local, the notes file he got when you made him: `CLAUDE.local.md`, in `.claude/dudes/dude/` of your project. Each time he starts he's told where it is and what goes in it. So far it only has his name.

It takes three sections:

- **Riley:** the main thing. There's only one.
- **Todo:** what can wait.
- **Rules:** the ones that are only for him.

You don't need to edit the file.

He writes it down in his own words, more or less like this:

```
## Riley

- riley: find the rug

## Todo

- car: get it back

## Rules

- drink: white russian
```

To check what he really wrote, ask from inside his session, with `!` in front, so that it runs as a command and doesn't go to him as talk:

```
> ! dude local riley
## Riley

- riley: find the rug
```

`! dude local` prints everything. It has to be in the session, because it's his local and the command needs to know whose.

```
dude:~$ dude local riley
failed: no session
```

Two habits make it work:

- **Keep it about now.** When the rug's found, the riley changes to the next thing, and the old line goes.
- **One riley.**

The local is outside the conversation, so a compact doesn't touch it.

## Eli

Eli tells you what's out of shape:

```
dude:~$ dude eli global
```

If your file is the one from two topics ago and nothing else, he prints nothing. That's how he says it's fine.

Open the file, go to line 7, the one with `tldr`, change the `-` at the start to a `*`, save it, and run him again:

```
dude:~$ dude eli global
~/.claude/CLAUDE.md:7 Shortcuts mark * is not -
```

The file, the line, the section, and what's wrong. One line for each fault. Put the dash back, and ask him again:

```
dude:~$ dude eli global
```

Nothing. That's the good answer.

These are the usual ones:

- `lines 208 > 200`: the file is too long.
- `Core rules bullets 8 > 7`: too many rules in one section. Shortcuts may have twenty.
- `Core rules chars 279 > 255`: that rule has turned into an essay.
- `Core rules is missing`: he expects that section. In the next release he doesn't.
- `Music is not a region`: he calls a section a region, and he only knows certain names. Any name will do (next release).
- `Git link a.md is not there`: a rule points at a file that doesn't exist.

He never changes the file, so run him as often as you like. He also has no idea if a rule is any good. He counts and he measures.

```
dude:~$ next
```

# Chapter 4: Abide

## Minion

It's a subagent: a second Claude. All that reached his brain was the errand and the answer.

Add a line under Shortcuts, in `~/.claude/CLAUDE.md`, in your editor:

```
# Shortcuts

- tldr: say it again in one line
- abide: send a minion on haiku for the legwork
```

Run `dude eli global` if you want to be sure of your dashes.

```
dude:~$ dude off
dude:~$ dude on
```

After a tape, type both in your own terminal too. Then open his row.

Cut the work small. If you can't say in one sentence what should come back, it's not an errand yet.

A minion gets ten minutes for a job (next release). Then, the next time it reaches for something, a hook tells it that the time is up:

```
time is up: report what is done and what is left, then stop
```

Don't send the next one out on the same errand. Cut a smaller piece off what's left, and give that to somebody new. And when a step doesn't work, the next one gets smaller.

## Recap

Minions make the compact come later. It still comes. Recap is for when it does (next release).

Just before the compact, `dude recap` takes what you typed since the last one and puts it in his local, word for word, in a section called New. It leaves out what he said, which is most of the volume, and he can work that out again. What you said you wanted, he can't work out from anywhere else.

Then the compact happens, the talk becomes a summary, and as he comes back he's told where his local is and what to do with it.

So he goes through your sentences one at a time. When he's done, New is empty, and the local is short again and about now.

You never type `dude recap` yourself. Something else has to run it.

## Hooks

A line in CLAUDE.md is a request. A hook is a different kind of thing. Claude Code itself runs a command at a certain moment, every time, and nobody has to remember or agree.

What has to happen every time goes in code. The model is for the things that need somebody to think.

One command puts in three hooks (next release):

```
dude:~$ dude hooks on
hooks are on
```

They live in `~/.claude/settings.json`. There's a moment, and there's a command:

- Before a dude or his minion uses a tool, `dude minion`. It holds him to the minion, and the minion to its ten minutes.
- Before the compact, `dude recap`.
- After the compact, `dude recap` again, and this time it tells him to merge New.

When he tries to run a command, change a file, search your code, or look something up on the web, he's stopped, and he's told:

```
send the minion
```

When it's one of your files he wants to read, he's told a bit more:

```
send the minion, and ask for only what you need
```

If he sends the big model on a small errand, he's stopped again:

```
send the minion with model haiku
```

And if he wants to stand at the door until it's back:

```
send the minion in the background
```

He doesn't get one quick look at your code for himself. His own local he can still read and write himself. The hook holds every dude you have, Donny too, and the minions they send. A plain `claude` it leaves alone.

It's not a safety belt. The minion runs the commands now, and nobody's asking you about those either. This hook looks after his brain. For your files you still have what you had in Chapter 1: a container, or a commit.

In a moment he has them, and nothing on the screen tells you, so wait a little and try it.

Without them, `/compact` still squeezes the talk, but nothing saves your words first. Once they're on, tell him, in his session:

```
> wash the car
```

```
> /compact
```

And when it's done, quickly, before he gets around to it:

```
> ! dude local new
## New

- somebody ruined my rug and I want it replaced
- ...
- wash the car
```

He may wait for your next message before he empties New, so say something to him, then ask again. Now it's empty, and the car's in his Todo, where it can wait. If you ever want the hooks out, `dude hooks off` takes out those three and leaves any that you put in yourself.

```
dude:~$ 
```
