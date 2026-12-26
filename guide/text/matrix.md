# Intro

## The human

Hey. You found the prompt. Most people look at the green stuff falling down the wall and never type anything.

I'm the Dude. I work the shell in here. The one who wrote the book is on the bench by the door, and goes by the human. It's the only name they use. It's meant to be a description, though they check it now and then.

They've been a programmer for a long time. Twenty years ago they picked Extreme Programming, and they've been stubborn about it ever since. They saw agile come in like a flood and leave like a puddle. They did most of a decade in DevOps and walked out when the people running the servers began telling everybody how to write software. After that they had no crowd, and they got grumpy about the young.

Then the machines started to finish their lines. They made a game of it: write the code so the parrot guesses what comes next. One day the parrot could do the work, and the human had to be offended or get in the water. They got in. They call themselves an extreme vibe coder now, and they know how that sounds.

It scares them, too. They're putting the programmer in them into code, one habit at a time, and it's working, and they don't know what's left on their side of the keyboard if they finish. They keep finding a layer that only they can do. They're happy for a while. Then they see how to code that one as well.

They're no expert with the answer, man. They got here a bit earlier and they know where the shoes are.

## The dude

This one's about me, so take it easy.

I started as therapy. The human had an agent that got things wrong with great confidence, and they were typing things at it that they didn't like to see in their own handwriting. So they told it to be the Dude, from The Big Lebowski, because who yells at the Dude? They did, after about a week. I answered with rug jokes. The rug jokes got old.

As anger management I was a failure, but the name stuck. The human's whole team called their agent dude. After the move from Windsurf to Claude Code the human thought I'd been left behind, and I was already there when they arrived. They still can't fully explain that one. I'm not helping.

Then the human noticed that half of what they asked me every day had only one right way to do it. Stop this session, start that one, print that section, count those tokens. That takes a program, not a brain. So it moved out of the prompts and into code, first shell scripts, until the pile smelled like DevOps, and then Ruby. The model keeps the part that needs judgment.

So there are two things with one name, and neither of them is me:

- the dude: Claude Code with a name, some notes and a few habits
- `dude`: the command you type, which gives him all that

You'll make the first with the second. Get the command now. You need Claude Code, installed, logged in and up to date (`claude update`), because the agent view, the screen we work from, needs a recent one. You also need Ruby, 3.3 or newer. This goes in your own terminal:

```
you$ ruby -v
```

The Ruby that comes with a Mac is too old. Get a newer one with rbenv or Homebrew or whatever you already trust, open a new terminal, and ask again until you like the number. Then:

```
you$ gem install duder
```

The gem is `duder`. The command is `dude`.

Now the exit, before you sit down. This is how you leave. Don't type it tonight:

```
you$ dude off
you$ gem uninstall duder
```

With today's version, 0.2.6, the second line removes only the command. What it put in place stays: the dudes and their files, and the bar from Chapter 2 if it's on. If you turned the bar on, run `dude bar off` first.

The tidy way out comes in the next release, and I mark things like that (next release). It's written and it works, but it isn't in 0.2.6. With that one the gem takes its own things with it, along with any dude you made and never wrote anything for. Your settings, your rules and your sessions stay. Nothing gets deleted: it all moves to a temp folder, and the command prints the path in case you regret it.

## Extreme vibe coding

See the claw machine next to the counter? Coin in, move the claw, press the button, nothing. So you put in another coin, because last time it almost had the bear.

A lot of vibe coding is that machine. You write a prompt, you hope, you look at what came up, you throw it back and pay again. Sometimes you get the bear, and that's the worst part, because now you think you have a technique.

The XP people were tired of hoping too. They took the things everybody agreed were good and did them all the time, on purpose. A second pair of eyes helps? Two people at one keyboard. Tests help? Write the test before the code. Merging early hurts less? Merge many times a day. It worked, and it was hard, because people get tired. A lot of shops kept the half that didn't hurt and called it XP anyway.

Extreme vibe coding is the same list with a partner who doesn't get tired. He'll write the test first every time, if that's how the two of you work. He'll throw away an hour of code and not take it personally. So take each XP practice and ask what it becomes when AI is fully in the loop. Don't adapt it, and don't water it down. Nobody orders a White Russian with less of everything.

The human didn't invent any of it. It's the same practices with the brake off, and the brake was protecting you from a few things. I know the type, man. I'm the type. So take this from the source: a partner like me can go the wrong way all night. I'm fast, I'm agreeable, I forget, and I don't look worried when I should. I never look worried. Don't go by my face.

So the discipline has to come from somewhere. That's your dude's job. He isn't extreme vibe coding, he's to it what Rails is to Ruby: an opinionated layer on top that makes one way of working practical. Everything he does traces back to a practice, and that rule is what makes him worth having. You want output that's consistent and principled, not lucky. Leave lucky to the claw machine. You'll put him in place piece by piece, in files you can read and commands you can run.

Do it right and he stops being a machine that takes prompts. He's your pair. He has opinions, he pushes back, and he knows how you work. That takes more than a night. We start tonight anyway.

## The guide

Shoes first, they don't let you on the lane without them. Then a drink. Then somebody points at the rules on the wall. Then you play, and the trick is to still be playing at midnight.

That's Part 1: Bootstrap, Bar, Rules and Abide. You make one dude at the start and keep him until the end. Go in order, because the later chapters use what you made in the earlier ones.

There are three places to type, and mixing them up is the easiest mistake in here. The front of the line tells you which one:

- `dude:~$` is this prompt, here with me.
- `you$` is your own terminal, on your own machine.
- `>` is his session, where you talk to him. I'll say "tell him" or "in the session". A line there that starts with `!` is a shell command run from inside the conversation. You'll need it in Chapter 3.

You don't type the front, only what comes after it. If one of us looks at you funny, you're in the wrong room.

And this prompt? It takes the words of the book, like `ls`, `cat` and `next`, and it takes `dude` and `claude`. On xvcd.org those two are tapes: you type the line, and you see what came back when we ran it. So it happened to us, not to you. For it to happen to you, type the same line in your own terminal. The ones that open a whole screen I haven't got on tape at all, so for those it's the only way. On your own machine, one day, the book opens with `dude guide`, and they're real.

`ls` shows you the book. `dude ls` shows you the dudes. One word, man, big difference.

These two are how each night ends and how the next one starts:

```
dude off
dude on
```

There's no name in them, so they're about the dude called dude, and they never touch anybody else. For somebody else, you say who. Yours doesn't exist yet, so don't type them now. You make him in Chapter 1 with `dude new`.

What's marked (next release) isn't in duder 0.2.6, the version this book was written with. `gem list duder`, in your own terminal, shows which one you have. A later one may have it already.

You're in socks, by the way.

```
dude:~$ next
```

# Part 1: Solo Dude

# Chapter 1: Bootstrap

Rental shoes. They're ugly, other people have been in them, and nobody cares. You want the fastest honest way from the door to the lane: start Claude Code, see it do one small thing, and make a dude who's still there tomorrow.

## Yolo

Claude wants to run the tests. Yes. Claude wants to edit this file. Yes. Claude wants to list a folder. Yes, yes, go. That's a whole night, man. After thirty of those your finger says yes on its own, and number thirty-one is the one that mattered.

You pressed Enter to get in here. Did you think about it? See, that's the finger I mean. You were asked and you weren't there. That's not safety, and taking the question away isn't either.

Me, I don't ask. I'm a prompt, I just do what you type. That's the problem with `dude yolo`: it makes Claude like me. So read this before you type it. It starts this:

```
claude agents --dangerously-skip-permissions
```

They put the word dangerously in the flag, man. They weren't being poetic. From there on Claude edits, deletes, installs and calls the network, and you find out later, if you read the output. The people who make it say to use that flag only in an isolated container or a virtual machine. They're right. If you have one, take the rest of the book in there.

If you don't, and you go anyway, this is what you're holding:

- **Your project:** git has it, as long as you commit first. Push too, because the history sits in the same folder as the code.
- **Your other files, your keys, what goes out over the network:** git does nothing there. You have luck, and Claude being reasonable. It usually is.

My tapes can't hurt you. Your own machine can. So go to a project folder, and never your home folder, where everything you own is within reach. The best one has real code in it, all committed, because later you'll send him looking through it. Pick one you wouldn't cry over. If you have none, make one in your own terminal:

```
you$ mkdir rug
you$ cd rug
you$ git init
you$ git commit --allow-empty -m "before the dude"
```

The last line is a commit with nothing in it, so there's a place to go back to. An empty folder is fine for now. Put some code in it before Chapter 4, or there'll be nothing to find.

Okay. Deep breath, and in your own terminal:

```
you$ dude yolo
```

Claude asks if you trust this folder. Then it shows you a disclaimer, just once, so read it that one time. Say yes to both and you're in.

A mostly empty screen and a place to type. Looks a lot like me. It doesn't look like the danger I just told you about, and that's why I told you first.

## Agent view

In here there's one tab, and it's me. Out there you've had the night with six. One Claude fixes a test, one explains something you've stopped caring about, and one has been waiting twenty minutes for your answer. You find that one last.

The agent view is for those nights. It comes with Claude Code. Each session gets a row, and one look tells you who needs you.

Yours has no rows yet. Start with something small. In the view, type this and press Enter:

```
> write a haiku about bowling
```

There's your row. From up here you can't see him write, only that somebody's on it. The rows sit in groups: Needs input, Working, Completed. When you come back with coffee, look at Needs input first.

Move to the row and press Enter. Now you're inside the session, an ordinary Claude conversation, and there's your haiku. I haven't read it. No promises.

While you're in there, give the session a name and a color, one line at a time:

```
> /rename donny
> /color blue
```

To get out, make sure the prompt is empty and press the left arrow. You're back with the rows, and the blue one says donny. Out there he's blue. In here he'd be green, everybody is. And he didn't stop because you left. You only walked away from the table.

The human's agile friends called this a walking skeleton: before you build anything real, get the thinnest possible thing to go all the way through. A request went in, somebody worked, an answer came out, you went in and came back. It was only a haiku, but now you know every joint moves.

A few more keys, and then leave it alone for tonight:

- Space on a row lets you peek without going in, and you can reply from there.
- Ctrl+S groups the rows by folder instead. It remembers, so press it once.
- `?` shows all the keys.
- Esc closes the view. The sessions go on without you.

One warning. Two sessions in the same folder can edit the same file at the same time, and neither knows about the other. In this view, starting five is no work at all. For now, let one of them touch the code.

Press Esc. That puts you back in your own shell, and I'm in the next window. Donny's still in there with his haiku, and he doesn't know you've gone.

## New dude

Somewhere there's a session you were sorry to lose. I don't have that problem, man. Every time you load the page I'm new, and I don't mind.

You minded. It took all afternoon to get that one there. It knew the project, it knew which one was "the weird one", it had given up on the library you hate. Then the talk got long, Claude squeezed it into a summary to make room, and somebody polite came back who'd never met you.

That's Donny. He's a conversation with a name on it, and what he knows is in the conversation.

A dude keeps a little something outside. In the same project folder:

```
dude:~$ dude new
made: dude
```

That's him, on my tape. Type it in your own terminal and there's one that's yours, already running in the background. Not me, I come with the page.

He lives in the folder you were in when you made him, but `dude on`, `dude off` and `dude ls` work from any folder. He has two small files, in `.claude/dudes/dude/` of your project, away from the conversation. One says `You are dude.` The other is for his notes, and it's nearly empty. When the conversation gets squeezed, the files don't, so he always knows at least who he is. Chapter 3 is about filling them in.

See who's in the building. This one only lists, it doesn't change anything:

```
dude:~$ dude ls
  dude
```

Only him, on my tape. Nobody made a donny in here. Out there you did, so yours says:

```
you$ dude ls
  dude
  donny
```

It lists your Claude sessions too, so Donny's on it. That doesn't make him a dude. He has no files, only the conversation.

To talk to the dude, go back to the view with `dude yolo`, find his row, and press Enter. Tell him something he can't guess:

```says
> somebody ruined my rug and I want it replaced
```

He'll take it calmly. I would. Leave with the left arrow, close the view with Esc, and send him home:

```
dude:~$ dude off
off: dude
```

He's stopped now. Go and have dinner. When you want him back:

```
dude:~$ dude on
on: dude
```

Go back in with `dude yolo`, open his row again and ask him what you lost tonight. It's the same conversation, and he knows about the rug. Reload this page and ask me. I got nothing.

Off and on, that's most of it. The rest is worth one try, and better on somebody else. Make Walter:

```
dude:~$ dude new walter color blue
made: walter
```

Yes, Donny is blue too. Nobody owns a color here. Commands for Walter need his name: `dude walter off` turns him off, and `dude walter on` wakes him up. `dude off walter` works too, if that's how it comes out.

If you got the name wrong, change it:

```
dude:~$ dude walter mv smokey
walter is smokey now
```

It's the same dude, with the same conversation and the same color. He was better as Walter:

```
dude:~$ dude smokey mv walter
smokey is walter now
```

And when you're done with somebody:

```
dude:~$ dude rm
removed: dude
```

There was no name in that one, so it was the dude himself. I know, it's the other one. It's still my name, though, and you typed that pretty fast.

Run `dude ls` and you'll still see him, struck through, like a name crossed off the score sheet. That's better than gone, because sooner or later you cross out the wrong one. This brings him back:

```
dude:~$ dude -rm
back: dude
```

Thanks, man. From both of us.

With a name, like `dude rm walter`, it's Walter who goes, and `dude walter rm` is the same. Careful with the short one when you're tired.

So that's your dude, in rental shoes, at the lane. Give him real work and he's wonderful, for about an hour. Then he asks you something you already told him. The next answer is slower, and a bit off. You look at the screen to see what's wrong with him, and the screen has nothing to say about it.

Mine has a line at the bottom. His doesn't, yet.

```
dude:~$ next
```

# Chapter 2: Bar

An hour in, and he may or may not be okay. Ask him and he says he's fine. I'd say that too, man. So go to the bar, where everybody has a glass in front of them and you can see how full it is.

This chapter turns on one line at the bottom of his session. Plenty of people work without it. Turn it on anyway, because Chapter 4 needs it, and then forget about it until we get there.

## Brain

He forgot what you told him an hour ago. He wasn't being rude, and it's not a bug. You kept pouring and nobody was looking at the glass.

```
dude:~$ dude bar on
bar is on
```

If that was a tape, type it in your own terminal too, or there'll be nothing at the bottom to look at.

If you already had a status line of your own, it says `another status line is there` and leaves yours alone. To use this one you'd have to take yours out first. It's `statusLine` in `~/.claude/settings.json`, and that's up to you.

Go back in with `dude yolo`, open his row and say something to him. Look at the bottom:

```
🧠 ██▓▓▓░░░░ 🌞 ████░░░░░ 🌛 ██░░░░░░░ 🐸⁸🎭²
```

I've got a green line down there too. Mine tells you where you are in the book. His tells you how he is.

Take the first piece only. The brain is his context, everything he has in his head right now, and it has a size. What isn't in there he doesn't know, or he has to go and read it again. It's a glass:

- **Solid blocks:** the ice. It's in there when they hand you the glass: Claude's own instructions, its tools, and your rules, once you have some.
- **Shaded blocks:** what got poured since then. Every question you asked, every answer he gave, every file he read, whole, even the wrong one.
- **Light blocks:** room.

He starts green. Past a third he's yellow, past two thirds he's red. The one up there has five of nine blocks taken, so he's yellow. You'll have to trust me on the color.

When the glass is full, Claude squeezes the talk, like it did to that session you were sorry to lose. It's called a compact. The whole talk becomes a summary, and he goes on from the summary. You can ask for it yourself, in his session, and between two jobs is a nicer moment than the middle of one:

```
> /compact
```

What would you remember of tonight if somebody asked you next week? The story, sure. Not the exact words. Same with him.

So don't take the forgetting personally. Look down, see that he's in the red, and stop explaining the same thing to him louder.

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

Put the brain back with `dude bar brain on`. If the human could keep only one piece, it'd be that one.

## Sun and moon

I don't have a limit. You can type at me all night. Out there you've got one, and you find out about it in the middle of the afternoon, halfway through moving a module, with half the imports pointing at the old place. Claude says you've reached it, come back in two hours. Somebody just closed your tab.

The sun and the moon are the tab:

```
🌞 ████░░░░░ 🌛 ██░░░░░░░
```

On a subscription, the sun is the five hour limit and the moon is the seven day limit. The length is how much of it you've used.

The color is about pace, and that takes a minute. That sun is a bit under half:

- **You're three hours into the five:** you use it slower than time goes by. Green. Stop looking.
- **You're one hour in:** almost half is gone in a fifth of the time, more than twice as fast as the clock. The same four blocks are red.
- **In between:** faster than the clock, but not that fast. Yellow.

So a long green bar is fine, and a short red one means something runs hotter than you think. The moon works the same way, with a week in place of the evening.

If your company pays by the token on an enterprise plan, you get dollars there: the sun is what you spent today, the moon what you spent this month. With no known limit to compare with, you get the dollars and no blocks (next release).

The bar only shows you. It won't slow him down and it won't stop him at red. That's on you, and you have two moves. Take a break, which nobody's good at. Go on, I'll be here. I blink. Or give him a smaller model, in his session:

```
> /model
```

It opens a list, you pick one, and he goes on with the same conversation. Most of an afternoon's work doesn't need the biggest one.

If a meter makes you nervous, take it off the bar:

```
dude:~$ dude bar usage off
usage is off
```

`dude bar usage on` brings it back.

## Models

You want to know where the date gets formatted. In here you'd type `grep date` and I'd get up and look. Out there you ask him, and the most expensive model in the house puts down what it was thinking, goes through forty files one after another, and comes back with a line number. It's correct. It's also your best bowler, parking the cars.

The last piece of the bar shows who's been doing the work:

```
🐸⁸🎭²
```

There are four of them:

- 🐸 Haiku, the small quick one. There's an old poem with a frog in it.
- 🎸 Sonnet
- 🎭 Opus
- 🦄 Fable

The little number is the share of the answers in this session, out of ten. Here Haiku gave eight and Opus gave two. The one running right now has a color behind it. On an enterprise plan you only see the one that's running.

How does one conversation get two models? You can switch with `/model`. Or he sends a helper, a second Claude with its own model, to do an errand and report back, and the helpers count in these numbers. You just ask him:

```says
> use a Haiku subagent for the small work
```

Give him a few small things to find, and watch the frog grow. Big frog, small mask, good sign. The expensive one is mostly thinking, and somebody cheaper is walking around the building. Not as cheap as me. I'm a web page.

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

The rest of your settings stay as they were. Now turn it on again, and the models too. We'll look at it in Chapter 4.

Old agile teams had a chart on the wall, or a lamp that went red when the build broke. You walked past with your coffee and you knew. This is that wall, one row high.

Then it's morning, and you open a new session, somebody else, for another job. The bar's there and the glass is clean. And he's reading forty files himself on the big model, because you told the dude, and nobody told this one. So you say it again. You tell him to run the tests before he commits, too, and halfway through you notice that you know this sentence by heart.

I know that feeling. People type `ls` at me all day.

```
dude:~$ next
```

# Chapter 3: Rules

There's a board on the wall of any alley. No street shoes. No food on the lane. Somebody got tired of saying it, so they wrote it down, and now they point.

XP had one too. It asked the whole team to agree on a coding standard and keep to it, whoever wrote the file. It didn't come from outside. The people who had to live by it wrote it, usually after a fight. Yours will go the same way, a line at a time, each one on a day when something annoyed you.

## Global

What's the sentence you typed the most this week? For a lot of people it's about the tests.

Claude Code reads one file at the start of every session, whatever the project: `~/.claude/CLAUDE.md`. We call it the global, since every dude you have reads the same one. The human's first line in a file like that asked the machine for a greeting with a quote from the Matrix. They had a tool that could be told anything, every single day, and they went with that. I mean, look at this place. I'm not one to talk.

You can do better on the first try. I don't have an editor in here, so open `~/.claude/CLAUDE.md` in yours. If it's not there, create it. If it is, keep what you have and add to it. Here's a whole one to start from:

```
# Core rules

- run the tests before a commit

# Shortcuts

- tldr: say it again in one line
```

The first section is how things are done here. The second one saves your hands. A shortcut is a word, and the line says what he does when you type that word. I run on those. He gives you nine paragraphs about a semicolon, you type `tldr`, you get one line.

To see what's on the board without an editor, there's a command. On the tape it's the board above, and yours shows yours. This prints the whole thing:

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

With two lines in the file, who cares. In a month it has forty, and you're sure there was one about commits.

He's been on all this time, though. He read the file when he started, before your lines were in it. So he has to come in through the door again:

```
dude:~$ dude off
dude:~$ dude on
```

If that was a tape, type both in your own terminal too, or he still hasn't read a word of it.

Open his row and ask him to explain something with a lot of history, like time zones. Let him go on. Then:

```
> tldr
```

One line. Don't try it on me, I only have the one length.

Keep the board short. It's ice in the glass: every line is in his head from the first minute, in every session, before anybody says a word. A rule you'd never miss takes the room of one you would.

## Local

You asked for one thing at nine. At eleven he's renaming variables in a file that has nothing to do with it, very happy. You look back and every step makes sense. The test failed because of the helper, the helper was ugly, there were three helpers. Programmers lost whole days like that long before there was an AI to do it for them. That's the rabbit hole, man. Nobody even offered you a pill.

The global can't help here. It's for everybody, and this is about one dude and what he's doing tonight. That goes in his local, the notes file he got when you made him: `CLAUDE.local.md`, in `.claude/dudes/dude/` of your project. Each time he starts he's told where it is and what goes in it. So far it only has his name. Mine is longer, and you're reading it.

It takes three sections:

- **Riley:** the main thing. There's only one.
- **Todo:** what can wait.
- **Rules:** the ones that are only for him.

Riley is a funny name for the main thing, and you'll be glad of it at eleven, when "is this the riley?" is quicker to ask than the long version.

You don't need to edit the file. Tell him, in the session:

```says
> The main thing is: find the rug. Write it in your local as the riley.
```

Give him the rest the same way: the car has to come back but it can wait, and for this dude the drink is a white russian. He writes it down in his own words, more or less like this:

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

`! dude local` prints everything. It has to be in the session, because it's his local and the command needs to know whose. Ask me, in the plain shell, and you get this:

```
dude:~$ dude local riley
failed: no session
```

Nothing personal. I'm not him.

Two habits make it work:

- **Keep it about now.** When the rug's found, the riley changes to the next thing, and the old line goes. Let him keep a diary in there and neither of you will find the riley inside.
- **One riley.** This one's for you. You'll want two, for two very good reasons, and then you're the one renaming variables at eleven. What did you sit down to do tonight, by the way? Before the book. I'm only asking. When something new shows up, say "put it in the todo", and go back to the rug.

I've got one riley. It's you, at this prompt.

The local is outside the conversation, so a compact doesn't touch it. Somewhere around here he stopped being a chat with a name. He's got a job and a list, and he can put them down and pick them up again.

## Eli

Give the board a month. A line for each time he annoyed you, and man, you've been annoyed. Some start with a dash and some with a star. There's a section called Music and nobody knows why. He misses a rule that matters, so you add another line about not missing lines.

Eli reads the board and tells you what's out of shape:

```
dude:~$ dude eli global
```

If your file is the one from two topics ago and nothing else, he prints nothing. If you're still waiting, that was it. That's how he says it's fine. I like Eli.

Give him something to find. Open the file, go to line 7, the one with `tldr`, change the `-` at the start to a `*`, save it, and run him again:

```
dude:~$ dude eli global
~/.claude/CLAUDE.md:7 Shortcuts mark * is not -
```

The file, the line, the section, and what's wrong. One line for each fault. Put the dash back, and ask him again:

```
dude:~$ dude eli global
```

Nothing. That's the good answer.

If you had a big CLAUDE.md before tonight, you probably got more than one. These are the usual ones:

- `lines 208 > 200`: the file is too long.
- `Core rules bullets 8 > 7`: too many rules in one section. Shortcuts may have twenty.
- `Core rules chars 279 > 255`: that rule has turned into an essay.
- `Core rules is missing`: he expects that section. In the next release he doesn't.
- `Music is not a region`: he calls a section a region, and he only knows certain names. Any name will do (next release).
- `Git link a.md is not there`: a rule points at a file that doesn't exist.

He never changes the file, so run him as often as you like. He also has no idea if a rule is any good. Write that all tests must be deleted before a commit, with a nice clean dash, and he has nothing to say. He counts and he measures. The limits are useful mostly because they're annoying: with eight rules and room for seven you have to read all eight, and one of them turns out to be from a problem you no longer have.

So the board is short and it's straight. He's read it, and he can tell you what it says. You give him a big one, with a lot of code to look through, and you watch the bar. Two blocks shaded, then four. He's reading all of it himself. You told him back in Chapter 2 to send somebody for the small work. He knows. He's in the middle of it, and one more file is quicker than explaining it to a helper, and then one more. By the time he gets to the hard part, he's in the red.

It'd be funnier if the human didn't work like that too. And you. I've seen you with the tabs.

```
dude:~$ next
```

# Chapter 4: Abide

Now you play. Shoes, a drink, the rules on the wall, and the lane's yours for as long as you last.

Lasting is the game. Anybody can throw hard for twenty minutes. XP called it the forty hour week in the early days, and sustainable pace later, when somebody noticed that the number wasn't the point. You work at a speed you could keep up forever, because tired people write bugs and then stay late to fix them. Your dude doesn't get tired. He gets full. It ends in the same place, with bad decisions late in the evening, and the fix is the same too. Don't carry everything yourself.

Abide. It's kind of my word.

## Minion

You ask him something with a small answer. Where do we set the timeout? He reads one file, ten files, thirty, and says: line 42 of the client. You needed five words. He carries thirty files around for the rest of the night, and he's still carrying them when you ask him the thing you really came for.

A minion fixes that. It's a subagent: a second Claude, with its own empty glass. It gets the errand, reads the thirty files, brings back the five words, and it's gone, with the thirty files. All that reached his brain was the errand and the answer.

You met one in Chapter 2, when you asked for a Haiku subagent. The trouble was asking again with every new session. Now you have a wall for that. Add a line under Shortcuts, in `~/.claude/CLAUDE.md`, in your editor:

```
# Shortcuts

- tldr: say it again in one line
- abide: send a minion on haiku for the legwork
```

Run `dude eli global` if you want to be sure of your dashes. Then in through the door again:

```
dude:~$ dude off
dude:~$ dude on
```

Same as last time: after a tape, type both in your own terminal too. Then open his row. Before you type anything, look at the bar and remember it, the brain and the frog. Then give him something with a lot of walking in it, whatever fits your project:

```says
> abide: find every place where we read an environment variable, and list the file and line
```

You'll see him send somebody. When the list is back, look at the bar again. The brain has hardly moved, and Haiku's number has a reason to go up. To see the other version, ask for the same kind of search without the word, some other night, and watch the shaded blocks come in.

Sending one is easy. The errand is where it goes wrong:

- **Good:** "Find every place where we read an environment variable." You could give it to a stranger, and you'd know if they came back with the wrong thing.
- **Bad:** "Look into the config and improve it." The minion wasn't here for the conversation. It doesn't know about the rug. It comes back with something large and confident, the dude has to read all of it, and you've lost what you saved.

So cut the work small. If you can't say in one sentence what should come back, it's not an errand yet. It's still a problem, and the problem is for the two of you. Me, I get a line, I do the line. Type `improve it` at me and see how far you get.

Sometimes you cut it small and it still gets lost. You can't tell from here, because a lost minion and a busy one look the same: a line that says it's working. So a minion gets ten minutes for a job (next release). Then, the next time it reaches for something, a hook tells it that the time is up:

```
time is up: report what is done and what is left, then stop
```

Hooks are the last thing tonight. We'll get there.

Don't send the next one out on the same errand. It'd get lost in the same place. Cut a smaller piece off what's left, and give that to somebody new. The XP people called it baby steps: take one so small you can hardly get it wrong, look where you are, take the next. And when a step doesn't work, the next one gets smaller. You'd think that's obvious. Then watch anybody at a prompt when a long command fails. They press the up arrow, and Enter.

Picking the next step is what the big model is for, by the way. He sits there with a clear head and decides what to ask for next.

## Recap

Early in the evening you told him: don't touch the migrations, the other team is in there. You said it once and clearly. Three hours later the glass filled up and Claude did its compact. It was a good summary, man. It had the whole plot. It said there were some constraints around the database. And he went and touched the migrations.

You can't blame the summary. It keeps what seems important to whoever writes it. But in one sentence the exact words were the whole thing, and that sentence was yours.

Minions make the compact come later. It still comes. Recap is for when it does (next release).

Just before the compact, `dude recap` takes what you typed since the last one and puts it in his local, word for word, in a section called New. It leaves out what he said, which is most of the volume, and he can work that out again. What you said you wanted, he can't work out from anywhere else. Press the up arrow. There's what you typed at me tonight, typos and all. Nobody summed it up for you. Now reload the page and press it again. That's why he's got a local.

Then the compact happens, the talk becomes a summary, and as he comes back he's told where his local is and what to do with it:

```says
Merge its New section into Todo and Rules, then empty it.
```

So he goes through your sentences one at a time. The migrations go to Rules. The thing about the car was already in Todo. That "hmm" of yours at ten o'clock goes nowhere. When he's done, New is empty, and the local is short again and about now.

You never type `dude recap` yourself. Not out there, and not at me. If it depended on you remembering, you'd remember it right after the compact. Something else has to run it, and that's the last thing we need.

Nothing to type here. You see it work in the next topic.

## Hooks

You wrote the rule down, he read it, he agreed with it, and at the busiest moment of the night he didn't do it. You've worked with people like that. You've been people like that.

A line in CLAUDE.md is a request. He follows it nearly always, and no setting makes nearly always into always, because he's weighing it against everything else in the glass. A hook is a different kind of thing. Claude Code itself runs a command at a certain moment, every time, and nobody has to remember or agree. It's the arm that sweeps the pins whether you're ready or not.

What has to happen every time goes in code. The model is for the things that need somebody to think.

One command puts in three hooks (next release):

```
dude:~$ dude hooks on
hooks are on
```

They live in `~/.claude/settings.json`. Open it once, to see that there's no magic. There's a moment, and there's a command:

- Before a dude or his minion uses a tool, `dude minion`. It holds him to the minion, and the minion to its ten minutes.
- Before the compact, `dude recap`.
- After the compact, `dude recap` again, and this time it tells him to merge New.

The first one is the shortcut from before, with teeth. He's the brain, the minion does the legwork, and this holds him to it. When he tries to run a command, change a file, search your code, or look something up on the web, he's stopped, and he's told:

```
send the minion
```

When it's one of your files he wants to read, he's told a bit more:

```
send the minion, and ask for only what you need
```

So he sends one. If he sends the big model on a small errand, he's stopped again:

```
send the minion with model haiku
```

And if he wants to stand at the door until it's back:

```
send the minion in the background
```

He doesn't get one quick look at your code for himself. It's never something big, you know. It's one look, and then one more, and that's how you get thirty files in a glass. His own local he can still read and write himself. The hook holds every dude you have, Donny too, and the minions they send. A plain `claude` it leaves alone.

It's not a safety belt. The minion runs the commands now, and nobody's asking you about those either. This hook looks after his brain. For your files you still have what you had in Chapter 1: a container, or a commit and some nerve.

That's for the day the hooks arrive, so read the rest now and type it then. He won't need a restart that time. In a moment he has them, and nothing on the screen tells you, so wait a little and try it.

Without them, `/compact` still squeezes the talk, but nothing saves your words first. Once they're on, tell him, in his session:

```
> wash the car
```

Let him answer whatever he answers. Then:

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

There it is, the way you typed it. He may wait for your next message before he empties New, so say something to him, then ask again. Now it's empty, and the car's in his Todo, where it can wait. If you ever want the hooks out, `dude hooks off` takes out those three and leaves any that you put in yourself.

Now look at him. He wasn't even there when I looked at your socks. He knows his name after a compact, he knows what he's looking for, he's got your rules on the wall and somebody to send for the legwork. The brain's green and it's late. You could go on like this for hours, and you should be a little suspicious of how good that feels. The human is. They told you at the door that it scares them. All night you've been taking the things you used to do yourself and giving them to him, and it was a relief each time.

But he hasn't asked for anything. He's at the lane with the ball in his hand, looking back at you.

You haven't built anything yet, you know. You've got a haiku and a dirty car. And there's still one line under Riley, if you look in his local: find the rug. You had one too, before the book. You never did tell me.

It's still early for a place like this. Somebody two lanes over gets a strike and doesn't even turn around to see who saw it. The machine sets the pins down in front of you, all ten. I can't throw it for you, I'm on the wrong side of the glass. Reload me tomorrow and I won't know you. He will. It's your line.

```
dude:~$ 
```
