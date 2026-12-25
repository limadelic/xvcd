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

That's him, on my tape. Type it in your own terminal and there's one that's yours. Not me, I come with the page.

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

To talk to him, go back to the view with `dude yolo`, find his row, and press Enter. Tell him something he can't guess:

```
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

Open his row again and ask him what you lost tonight. It's the same conversation, and he knows about the rug. Reload this page and ask me. I got nothing.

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
