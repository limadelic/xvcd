# Intro

## The human

You push the door of the bowling alley and the noise gets you first. Somewhere in the back a ball hits ten pins, nine of them fall, and somebody complains to the ceiling. You came because everybody at work talks about this place now. You've bowled before, on your own, with the thing on your laptop. Some nights it was magic. Other nights you went home at two in the morning with a branch you were ashamed of.

![A plain wall at dusk with one door a little open, and a stripe of warm light from it across an empty parking lot.](pictures/open.webp "It's open.")

There's somebody on the bench by the door, waving at you to sit. That's me. I'm the human. It's the only name I use in here, and it's meant to be a description, though I check it now and then.

I've been a programmer for a long time. Twenty years ago I picked Extreme Programming, and I've been stubborn about it ever since. I watched agile arrive like a flood and leave like a puddle. I spent most of a decade in DevOps, and I walked out when the people running the servers began telling everybody how to write software. After that I had no crowd to belong to. I got grumpy about the young, which is how you know.

Then the machines started to finish my lines. I treated it as a game: write the code so the parrot guesses what comes next. While I was busy teaching it tricks, the parrot became something that could do the work, and I had to decide whether to be offended or to get in the water. I got in. I call myself a vibe coder now, an extreme one, and I know how that sounds.

I'm scared of it too, and I'd rather tell you here than have you find out in Chapter 4. I'm putting the programmer in me into code, one habit at a time, and it's working. If I finish, I don't know what's left on this side of the keyboard. I keep finding a layer that only I can do, and I'm happy for a while, and then I see how I'd code that one as well.

So I'm not here as the expert who has it figured out. I got here a bit earlier and I know where they keep the shoes.

## The dude

The guy at the counter in the bathrobe is the dude. He's why we came.

He started as therapy. I was working with an agent that kept getting things wrong with great confidence, and I was typing things at it that I didn't like seeing in my own handwriting. So I told it to be the Dude, from The Big Lebowski, because I couldn't picture myself yelling at him. I lasted about a week. After that I was cursing at the Dude, and he was answering with rug jokes, and the rug jokes got old even faster than I did.

As anger management he was a failure. But the name stuck. My whole team was calling their agent dude. When I moved from Windsurf to Claude Code I thought I'd left him behind, and he was already there when I arrived. I still can't fully explain that one.

What he became is easier to explain. Half of what I asked him to do every day had only one right way to do it. Stop this session, start that one, print that section, count those tokens. You don't need intelligence for that, you need a program. So I moved those things out of the prompts and into code, first as shell scripts, until the pile smelled like my DevOps years, and then as Ruby. What's left for the model is the part that needs judgment.

That makes him two things with one name. There's the dude in the bathrobe, who is Claude Code with a name, some notes and a few habits. And there's `dude`, the command you type, which gives him all that. In this book you'll make the first with the second.

Let's get the command in now, while there's no line at the counter. You need Claude Code, installed, logged in and up to date (`claude update`), because the agent view, the screen we'll work from, needs a recent one. You also need Ruby, 3.3 or newer:

```
ruby -v
```

If you're on a Mac and never touched Ruby, the one that came with it is too old. Get a newer one with rbenv or Homebrew or whatever you already trust, open a new terminal, and run `ruby -v` again until you like the number. Then:

```
gem install duder
```

The gem is called `duder` and the command is `dude`.

You should also know where the exit is before you sit down. To leave, turn him off and uninstall him:

```
dude off
gem uninstall duder
```

With today's version, 0.2.6, the second line removes only the command. Whatever he put in place stays: the dudes and their files, and the bar from Chapter 2 if it's on, so run `dude bar off` first if you turned it on.

The tidy way out comes in the next release. It's written and it works, but it isn't in 0.2.6, and I mark things like that (next release). With that one he takes his own things with him, along with any dude you made and never wrote anything for. Your settings, your rules and your sessions stay. Nothing gets deleted, either: it all moves to a temp folder, and he prints the path in case you regret it.

## Extreme vibe coding

Next to the counter there's a claw machine. You know the one. You put a coin in, move the claw around, press the button, and it comes up with nothing. So you put another coin in, because last time it almost had the bear.

A lot of vibe coding is that machine. You write a prompt, you hope, you look at what came up, you throw it back and pay again. Sometimes you do get the bear, and that's the worst part, because now you think you have a technique.

XP came from people who were tired of hoping too. They took the things that everybody agreed were good and did them all the time, on purpose. If a second pair of eyes helps, sit two people at one keyboard. If tests help, write the test before the code. If merging early hurts less, merge many times a day. It worked, and it was hard, because people get tired. Pairing for eight hours is exhausting, so a lot of shops kept the half that didn't hurt and called it XP anyway.

Extreme vibe coding is the same list, with a partner who doesn't get tired. The machine will write the test first every time, if that's how the two of you work. It'll throw away an hour of code without taking it personally. The old limit was how much a couple of humans could stand, and that limit moved. So take each XP practice and ask what it becomes when AI is fully in the loop. Don't adapt it, and don't water it down.

I'm not claiming I invented anything here. They're the same practices with the brake off, and a brake was also protecting us from a few things. A partner who never gets tired can go in the wrong direction all night. He's fast, he's agreeable, he forgets, and he doesn't look worried when he should. So the discipline has to come from somewhere.

That's the dude's job. He isn't extreme vibe coding. He's to it what Rails is to Ruby, an opinionated layer on top that makes one way of working practical. Everything he does traces back to a practice, and that rule is what makes him worth having. The point is output that's consistent and principled, not lucky. In this book you'll put him in place piece by piece, in files you can read and commands you can run.

If you do it right you stop treating him as a machine that takes prompts and he becomes your pair, somebody who has opinions, pushes back, and knows how you work. That takes more than a night. We're starting tonight anyway.

## The guide

Here's how the night goes. First you get shoes, because they don't let you on the lane without them. Then a drink. Then somebody points at the rules on the wall. Then you play, and the trick is to still be playing at midnight.

Those are the four chapters of Part 1: Bootstrap, Bar, Rules and Abide. You'll make one dude at the start and keep him until the end, and he'll get better as he goes. Follow along with your own terminal, in order, because later chapters use what you made in the earlier ones.

There are two places to type, and mixing them up is the easiest mistake to make in here. One is the shell, the plain terminal. If I don't say otherwise, that's where a command goes. The other is his session, where you're talking to him, and I'll say "tell him" or "in the session" when I mean that one. A line in the session that starts with `!` is a shell command run from inside the conversation, and you'll need it in Chapter 3.

The first two commands to learn are how each night ends and how the next one starts:

```
dude off
dude on
```

The first turns him off, the second brings him back. There's no name in them, so they're about the dude called dude, and they never touch anybody else. If you mean somebody else, you say who. He doesn't exist yet, so don't type them now. You'll make him in Chapter 1 with `dude new`, and they'll work from then on.

The things marked (next release) aren't in duder 0.2.6, the version this book was written with. Read them, and try them when they arrive. `gem list duder` shows which version you have, and a later one may have them already.

The dude is looking at your feet. You're in socks.

# Part 1: Solo Dude

# Chapter 1: Bootstrap

Rental shoes are ugly and other people have been in them. Nobody cares, because you're not here to look at shoes. You want the fastest honest way from the door to the lane, and that's this chapter: start Claude Code, see it do one small thing, and make a dude who'll still be there tomorrow.

![An empty pair of old bowling shoes at the foul line, with one lit lane straight in front of them.](pictures/shoes.webp "From the door to the lane.")

## Yolo

Claude wants to run the tests. Yes. Claude wants to edit a file. Yes. Claude wants to list a folder. Yes, yes, go. By the time it asks for something that matters, you've said yes thirty times and your finger answers without you.

I don't think that counts as safety. You were asked and you weren't there. But taking the question away isn't safety either, and `dude yolo` takes the question away, so let's be clear about what it does before you run it. It starts this:

```
claude agents --dangerously-skip-permissions
```

The flag has the word in its name. With it, Claude stops asking permission for anything. It edits, deletes, installs and calls the network, and you hear about it afterwards, if you read the output. The people who make Claude Code say to use it only in an isolated container or a virtual machine, and they're right. That's the real protection. If you have one, run the rest of this book in there.

If you don't, and you go ahead anyway, know what you're holding. Git protects your project, as long as you commit first, and better if you also push, because the history lives in the same folder as the code. Git does nothing for your other files. It does nothing for your keys, or for what goes out over the network. Those are protected by luck and by Claude being reasonable, and it usually is.

So go to a project folder. Never your home folder, where everything you own is within reach. The best one has real code in it, all of it committed, because later on you'll send him looking through it. Pick one you wouldn't cry over. If you don't have one like that, make a new one:

```
mkdir rug
cd rug
git init
git commit --allow-empty -m "before the dude"
```

The last line is a commit with nothing in it, so there's a place to go back to. An empty folder works for now, but put some code in it before Chapter 4, or there'll be nothing to find. Then:

```
dude yolo
```

Claude asks if you trust this folder. Then it shows you a disclaimer about what you're about to do, just once, so read it that one time. Say yes to both and you're in.

You'll see a mostly empty screen with a place to type at. It doesn't look like the danger I just described. That's what bothers me about it a little, and it's why the warning came first.

## Agent view

You know the evening with six terminal tabs. One of them is Claude fixing a test, one is Claude explaining something you've stopped caring about, and one has been waiting twenty minutes for you to answer a question. You find that one last.

The screen you're on is made for that. It's called the agent view, and it's part of Claude Code. Every session is a row, and you can see from here which one needs you.

It's empty, so give it something small. Type this and press Enter:

```
write a haiku about bowling
```

A row appears. Up here you don't see him write it, only that somebody's on it. The rows sit in groups: Needs input, Working, Completed. Needs input is the one to look at when you come back with coffee.

Now move to the row and press Enter. You're inside the session, an ordinary Claude conversation, and there's your haiku. I make no promises about the haiku.

While you're in there, give the session a name and a color, one line at a time:

```
/rename donny
/color blue
```

To get out, make sure the prompt is empty and press the left arrow. You're back with the rows, and the blue one says donny. He didn't stop because you left. You just walked away from the table.

In agile we used to call this a walking skeleton: before you build anything real, get the thinnest possible thing to go all the way through, from one end to the other. A request went in, somebody worked, an answer came out, you went in and came back. It was only a haiku, but now you know every joint moves.

A few more keys, and then leave it alone for tonight:

- Space on a row lets you peek without going in, and you can reply from there.
- Ctrl+S groups the rows by folder instead. It remembers, so press it once.
- `?` shows all the keys.
- Esc closes the view. The sessions go on without you.

One warning. Two sessions in the same folder can edit the same file at the same time, and neither will know about the other. The view makes it very easy to start five things. For now, let one of them touch the code.

Press Esc. You want the shell for the next part.

## New dude

Somewhere there's a session you were sorry to lose. It took you all afternoon to get it there. It knew the project, it knew what you meant by "the weird one", it had stopped suggesting the library you hate. Then the conversation got long, Claude squeezed it into a summary to make room, and the one who came back was polite and new.

Donny is like that. He's a conversation with a name on it, and what he knows is in the conversation.

A dude keeps a little something outside. In the shell, in the same project folder:

```
dude new
```

```
made: dude
```

That's him, and he's already running in the background. He lives in the folder you were in when you made him, but `dude on`, `dude off` and `dude ls` work from any folder. He also has two small files now, in `.claude/dudes/dude/` of your project, away from the conversation. One says `You are dude.` The other is for his notes, and it's nearly empty. When the conversation gets squeezed, the files don't, so he always knows at least who he is. It's not much tonight. Chapter 3 is about filling it.

See who's in the building. This one only lists, it doesn't change anything:

```
dude ls
```

```
  dude
  donny
```

The list shows your Claude sessions too, so Donny's on it. That doesn't make him a dude. He has no files, only the conversation.

To talk to the dude, go back to the view with `dude yolo`, find his row, and press Enter. Tell him something he can't guess:

```says
somebody ruined my rug and I want it replaced
```

He'll take it calmly. Leave with the left arrow, close the view with Esc, and in the shell send him home:

```
dude off
```

```
off: dude
```

He's stopped now. Go and have dinner. When you want him back:

```
dude on
```

```
on: dude
```

Go back in with `dude yolo`, open his row again and ask him what you lost tonight. It's the same conversation, and he knows about the rug.

That's most of what you'll ever do with him. The rest of a dude's life is worth trying once, most of it on somebody else. Make Walter:

```
dude new walter color blue
```

```
made: walter
```

Yes, Donny is blue too. Nobody owns a color here. Commands for Walter need his name: `dude walter off` turns him off, and `dude walter on` wakes him up. `dude off walter` works too, if that's how it comes out. If you got the name wrong, change it:

```
dude walter mv smokey
```

```
walter is smokey now
```

It's the same dude, with the same conversation and the same color. He was better as Walter, so put it back:

```
dude smokey mv walter
```

```
smokey is walter now
```

And when you're done with somebody, there's `rm`. Try it on the dude himself, and don't stop halfway, because the command after it brings him back:

```
dude rm
```

```
removed: dude
```

There was no name in that one, so it was the dude himself. Run `dude ls` and you'll still see him, struck through, like a name crossed off the score sheet. It's better than gone, because sooner or later you cross out the wrong one. This brings him back:

```
dude -rm
```

```
back: dude
```

With a name, like `dude rm walter`, it's Walter who goes, and `dude walter rm` is the same. Careful with the short one when you're tired.

So you have a dude, he's got shoes, and he's standing at the lane. You give him some work, real work this time, and for an hour he's wonderful. Then he asks you something you already told him. His next answer is slower, and a bit off. You look at the screen to see what's wrong with him, and the screen has nothing to say about it.

# Chapter 2: Bar

You've been bowling for an hour with somebody who may or may not be okay. He says he's fine. He'd say that in any case. So go to the bar, where there's a glass in front of everybody and you can see how full it is.

This chapter turns on one line at the bottom of his session. Plenty of people work without it. Turn it on now anyway, because Chapter 4 needs it, and don't worry about it until then. By that time you'll have calmed down enough to glance at a number and go on with what you were doing.

## Brain

He forgot what you told him an hour ago. It wasn't rude and it wasn't a bug. You were pouring all that time and nobody was looking at the glass.

In the shell:

```
dude bar on
```

```
bar is on
```

If you already had a status line of your own, he says `another status line is there` and leaves it as it was. To use his you'd have to take yours out first, it's `statusLine` in `~/.claude/settings.json`, and that's up to you.

Go back in with `dude yolo`, open his row and say something to him. At the bottom there's a line like this one:

```
🧠 ██▓▓▓░░░░ 🌞 ████░░░░░ 🌛 ██░░░░░░░ 🐸⁸🎭²
```

Take the first piece only. The brain is his context, which is everything he has in his head right now, and it has a size. Whatever isn't in there, he doesn't know, or he has to go and read it again.

Think of the glass. The solid blocks are the ice, already in there when they hand it to you: Claude's own instructions, its tools, and your rules, once you have some. The shaded blocks are what got poured since then. That's every question you asked, every answer he gave, and every file he read, whole, even the one that turned out to be the wrong file. The light blocks are room.

![One glass on an empty bar counter, with ice at the bottom, a drink to a little more than half, and free space above it.](pictures/glass.webp "There's room.")

He starts green. Past a third he goes yellow, and past two thirds he goes red. The brain in that line at the bottom has five of nine blocks taken, so he's yellow.

When the glass is full, Claude does the squeeze from Chapter 1, the one that sent your favorite session back polite and new. It's called a compact. The whole talk becomes a summary, and he goes on from the summary. You can also ask for it yourself, by typing `/compact` in his session, and it's nicer to do it between two jobs than to have it happen in the middle of one. Either way, think of what you'd remember of tonight if somebody asked you next week. You'd have the story, and you'd have lost the exact words.

It's easy to take the forgetting personally. Now you can look down, see that he's in the red, and stop explaining the same thing to him louder.

You can have the same thing without going into the session (next release). The first of these prints the line in the shell, and the second prints one piece of it:

```
dude bar
dude bar brain
```

If he hasn't had a bar yet, it says `no bar yet for dude`. You can also take a piece away:

```
dude bar brain off
```

```
brain is off
```

Put the brain back with `dude bar brain on`. If I could only keep one piece, I'd keep that one.

## Sun and moon

It's the middle of the afternoon, you're halfway through moving a module, half the imports point at the old place, and Claude tells you that you've reached your limit and can come back in two hours. You sit there like somebody whose tab just got closed.

The sun and the moon are your tab.

```
🌞 ████░░░░░ 🌛 ██░░░░░░░
```

If you pay a subscription, the sun is the five hour limit and the moon is the seven day limit. The length is how much of it you've used. That part's easy.

The color is about pace, and it takes a minute to get. The sun up there is a bit under half. Say you're three hours into the five. Then you're using it slower than time goes by, and it's green, and you can stop looking. Say you're only one hour in. Now you've spent almost half in a fifth of the time, more than twice as fast as the clock, and the same four blocks are red. In between, faster than the clock but not that fast, it's yellow.

So a long green bar is fine, and a short red one means that something's running hotter than you think. Look at the moon in the same way, with a week in place of the evening.

If your company pays by the token on an enterprise plan, you get dollars there instead: the sun is what you spent today, the moon what you spent this month. When there's no known limit to compare with, you get the dollars and no blocks (next release).

The bar only shows you. It won't slow him down and it won't stop him at red. That's your job, and you have two moves. You can take a break, which none of us are good at. Or you can give him a smaller model, in his session:

```
/model
```

It opens a list, you pick one, and he goes on with the same conversation. Most of an afternoon's work doesn't need the biggest one.

If watching a meter makes you nervous, take it off the bar:

```
dude bar usage off
```

```
usage is off
```

`dude bar usage on` brings it back.

## Models

You ask him where the date gets formatted. It's one line in one file. And the most expensive model in the house puts down what it was thinking, goes through forty files one after another, and returns with the line number. It's correct. It's like sending your best bowler to park the cars.

The last piece of the bar shows who's been doing the work:

```
🐸⁸🎭²
```

There are four of them:

- 🐸 Haiku, the small quick one. There's an old poem with a frog in it.
- 🎸 Sonnet
- 🎭 Opus
- 🦄 Fable

The little number is the share of the answers in this session, out of ten. Here Haiku gave eight and Opus gave two. The one running at this moment has a color behind it. On an enterprise plan you only see the one that's running.

You might wonder how one conversation gets to have two models in it. You can switch with `/model`, that's one way. But he can also send a helper, a second Claude with its own model, to do an errand and report back. The helpers count in these numbers. You just ask him:

```says
use a Haiku subagent for the small work
```

Do that, give him a few small things to find, and watch the frog grow. A big frog and a small mask is a good sign. It means the expensive one is mostly thinking and somebody cheaper is walking around the building.

You can turn this one off too:

```
dude bar models off
```

```
models is off
```

And if you're done with the whole line:

```
dude bar off
```

```
bar is off
```

The rest of your settings stay as they were. But turn it on again for now, and the models too, because we'll be looking at it in Chapter 4.

On old agile teams there was always something on the wall: a chart, a lamp that went red when the build broke. You didn't open it or ask anybody for it. You walked past with your coffee and you knew. This line is that wall, one row high.

And then comes the next morning. You open a new session, somebody else this time, for another job. The bar is there, the glass is clean, and he's reading forty files himself on the big model. It was the dude you told yesterday, and nobody told this one. So you say it again. You also tell him to run the tests before he commits, and while you're typing it you notice that you know this sentence by heart.

# Chapter 3: Rules

There's a board on the wall of any alley. No street shoes. No food on the lane. Somebody got tired of saying it, so they wrote it down, and now they point.

XP had this as well. It asked the team to agree on a coding standard and keep to it, all of them, whoever wrote the file. Nobody from outside handed it to you. You wrote it with the people who had to live by it, and usually after a fight. Your board will be the same. You'll write each line on a day when something annoyed you.

![A blank sheet of paper pinned to an old wood wall under a lamp, with a pencil on a string next to it.](pictures/paper.webp "You write it.")

## Global

Pick the sentence you've typed the most this week. For a lot of us it's about the tests.

Claude Code reads one file at the start of every session, whatever the project: `~/.claude/CLAUDE.md`. We call it the global, since every dude you have reads the same one. My first line in a file like that asked the machine to greet me with a quote from the Matrix. I had a tool that could be told anything, every single day, and that's what I went with.

You can do better on the first try. Open `~/.claude/CLAUDE.md` in your editor. If it's not there, create it. If it is, keep what you have and add to it. Here's a whole one to start from:

```
# Core rules

- run the tests before a commit

# Shortcuts

- tldr: say it again in one line
```

The first section is how things are done here. The second is my favorite, because it saves your hands. A shortcut is a word, and the line says what he does when you type that word. He gives you nine paragraphs about a semicolon, you type `tldr`, and you get one line.

When you want to know what's on the board without opening an editor, ask in the shell:

```
dude global
```

That prints the whole thing. For one section, add its name, and part of the name is enough:

```
dude global short
```

```
# Shortcuts

- tldr: say it again in one line
```

It sounds like nothing while the file has two lines. In a month it'll have forty, and you'll be sure there was one about commits.

He's been on all this time, though, and he read the file when he started, before your lines were in it. He needs to come in through the door again:

```
dude off
dude on
```

Now open his row, ask him to explain something with a lot of history, like time zones, let him go on, and then type:

```
tldr
```

Keep the board short. Remember the ice in the glass: every line here is in his head from the first minute, in every session, before anybody says a word. A rule that you never miss is taking up room for one that you would.

## Local

You asked for one thing at nine. At eleven he's renaming variables in a file that has nothing to do with it, very happy, and when you look back you can see each step that took him there. The test failed because of the helper, the helper was ugly, there were three helpers. It all made sense at the time. Programmers were losing whole days like that long before there was an AI to do it for them.

The global can't help here. It's for everybody, and this is about one dude and what he's doing tonight. That goes in his local, the notes file he got when you made him. It's `CLAUDE.local.md`, in `.claude/dudes/dude/` of your project, and each time he starts he's told where it is and what goes in it. So far it only has his name.

It takes three sections. Riley is the main thing, and there's only one. Todo is for what can wait. Rules is for the ones that are only for him. Riley is a funny name for the main thing, and you'll be glad of it. "Is this the riley?" is a quicker question to ask at eleven than the long version.

You don't need to edit the file. Tell him, in the session:

```says
The main thing is: find the rug. Write it in your local as the riley.
```

Then give him the rest the same way: the car has to come back but it can wait, and for this dude the drink is a white russian. He writes it down in his own words, more or less like this:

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
! dude local riley
```

```
## Riley

- riley: find the rug
```

`! dude local` prints everything. It has to be in the session, because it's his local and the command needs to know whose. In a plain shell you get this:

```
dude local
```

```
failed: no session
```

Two habits make it work. The first is to keep it about now. When the rug's found, the riley changes to the next thing, and the old line goes. If you let him keep a diary in there, it'll be a long one, he'll be proud of it, and neither of you will find the riley inside.

The second one is harder and it's for you. There's one riley. You'll want two. You'll have two very good reasons, and then you'll be the one renaming variables at eleven. When something new shows up, and it will, say "put it in the todo", and go back to the rug.

The local is outside the conversation, so a compact doesn't touch it. Somewhere around here he stopped being a chat with a name. He's got a job and a list, and he can put them down and pick them up again.

## Eli

Give the board a month. You've added a line each time he annoyed you, and you've been annoyed a lot. Some lines start with a dash and some with a star. There's a section that says Music and you don't remember why. The rules that matter are in there somewhere, between the others, and he misses one, and you add another line about not missing lines.

Eli reads the board and tells you what's out of shape. In the shell:

```
dude eli global
```

If your file is the one from two topics ago and nothing else, he prints nothing. That's how he says it's fine. Give him something to find: open the file, go to line 7, the one with `tldr`, change the `-` at the start to a `*`, save it, and run him again:

```
~/.claude/CLAUDE.md:7 Shortcuts mark * is not -
```

You get the file, the line, the section, and what's wrong. One line for each fault. Put the dash back, and ask him again:

```
dude eli global
```

Nothing. That's the good answer.

If you already had a big CLAUDE.md before tonight, you probably got more than one. These are the usual ones:

- `lines 208 > 200`: the file is too long.
- `Core rules bullets 8 > 7`: too many rules in one section. Shortcuts may have twenty.
- `Core rules chars 279 > 255`: that rule has turned into an essay.
- `Core rules is missing`: he expects that section. In the next release he doesn't.
- `Music is not a region`: he calls a section a region, and he only knows certain names. Any name will do (next release).
- `Git link a.md is not there`: a rule points at a file that doesn't exist.

He never changes the file, so you can run him as often as you like. He also has no idea if a rule is any good. You could write that all tests must be deleted before a commit, with a nice clean dash, and he'd have nothing to say. He counts and measures, and the limits are useful mostly because they're annoying. When you've got eight rules and room for seven, you have to read all eight, and one of them turns out to be from a problem you no longer have.

So the board is short and it's straight. He's read it, and he can tell you what it says. You give him a big one, with a lot of code to look through, and you watch the bar. Two blocks shaded, then four. He's reading all of it himself. You told him back in Chapter 2 to send somebody for the small work. He knows. He's just in the middle of it, and one more file is quicker than explaining it to a helper, and then one more. By the time he gets to the hard part, he's in the red.

It'd be funnier if we didn't all work like that.

# Chapter 4: Abide

Now you play. You've got shoes and a drink and you know the rules, and the lane's yours for as long as you last.

That last bit is the game. Anybody can throw hard for twenty minutes. XP had a practice for it, called the forty hour week in the early days, and sustainable pace later, when somebody noticed that the number wasn't the point. You work at a speed you could keep up forever, because tired people write bugs and then stay late to fix them. The dude doesn't get tired. He gets full. It ends in the same place, with bad decisions late in the evening, and what fixes it is also the same. Don't carry everything yourself.

![A bowling ball has come back on an old ball return, with one lit lane behind it.](pictures/ball.webp "Nobody carried it.")

## Minion

You ask him a question with a small answer. Where do we set the timeout? He goes and reads, one file, ten files, thirty, and says: line 42 of the client. You needed five words. He's now carrying thirty files around for the rest of the night, and he'll be carrying them when you ask him the thing you really came for.

A minion fixes that. It's a subagent: a second Claude, with its own empty glass. It gets the errand, reads the thirty files, brings back the five words, and it's gone, with the thirty files. All that reached his brain was the errand and the answer.

You've seen it already in Chapter 2, when you asked for a Haiku subagent. The trouble was asking again with every new session. You have a place for that now. Add a line under Shortcuts, in `~/.claude/CLAUDE.md`:

```
# Shortcuts

- tldr: say it again in one line
- abide: send a minion on haiku for the legwork
```

Run `dude eli global` if you want to be sure of your dashes. Then in through the door again:

```
dude off
dude on
```

Open his row. Before you type anything, look at the bar and remember it, the brain and the frog. Then give him something with a lot of walking in it, whatever fits your project:

```says
abide: find every place where we read an environment variable, and list the file and line
```

You'll see him send somebody. When the list is back, look at the bar again. The brain has hardly moved, and Haiku's number has a reason to go up. If you want to see the other version, ask for the same kind of search without the word on some other night, and watch the shaded blocks come in.

Sending one is easy. The errand is where it goes wrong. "Find every place where we read an environment variable" is good. You could give it to a stranger, and you'd know if they came back with the wrong thing. "Look into the config and improve it" is bad. The minion wasn't here for the conversation. It doesn't know about the rug. It'll come back with something large and confident, and now the dude has to read all that, and you've lost what you saved.

So cut the work small. If you can't say in one sentence what should come back, it's not an errand yet, it's still a problem, and the problem is for the two of you.

You'll still get one wrong now and then, and you won't notice, because a minion that's lost looks the same as a minion that's busy. You go and get a drink, you come back, and it's still out there, twenty minutes into a five minute errand, walking through the whole building. So a minion gets ten minutes for a job (next release). After that, the next time it reaches for anything, it's told:

```
time is up: report what is done and what is left, then stop
```

That's a hook, and the hooks are at the end of this chapter.

Don't send the next one out with the same errand. It'll get lost in the same place. Take what's left and cut a smaller piece off it. XP people called it baby steps: a step so small that it's hard to get wrong, then look where you are, then the next one. And when a step didn't work, you didn't push harder, you took a smaller one. I've seen whole teams nod at that and go back to the big step the same afternoon. A minion doesn't mind.

Picking the next step is what the big model is for, by the way. He sits there with a clear head and decides what to ask for next.

## Recap

Early in the evening you told him: don't touch the migrations, the other team is in there. You said it once and clearly. Three hours later the glass filled up and Claude did its compact, and the summary was good, really, it had the whole plot. It said that there were some constraints around the database. And he went and touched the migrations.

You can't blame the summary. A summary keeps what seems important to whoever writes it. But there was one sentence in there where the exact words were the whole thing, and it was yours.

Minions make the compact come later. It still comes. Recap is for when it does (next release).

Just before the compact, `dude recap` takes what you typed since the last one and puts it in his local, word for word, in a section called New. It takes your words and leaves out what he said, which is most of the volume and which he can work out again. What you said you wanted, he can't work out from anywhere else.

Then the compact happens, the talk becomes a summary, and as he comes back he's told where his local is and what to do with it:

```says
Merge its New section into Todo and Rules, then empty it.
```

So he goes through your sentences one at a time. The migrations go to Rules. The thing about the car was already in Todo. That "hmm" of yours at ten o'clock goes nowhere. When he's done, New is empty and the local is short again, and it's still about now.

You never type `dude recap` yourself. If it depended on you remembering, you'd remember it right after the compact. Something else has to run it, and that's the last thing we need.

## Hooks

You wrote the rule down, he read it, he agreed with it, and at the busiest moment of the night he didn't do it. You've worked with people like that. You've been people like that.

A line in CLAUDE.md is a request. He'll follow it nearly always, and there's no setting that makes nearly always into always, because he's weighing it against everything else in the glass. A hook is a different kind of thing. Claude Code itself runs a command at a certain moment, every time, and nobody has to remember or agree. It's the part of the alley that drops the bar across the pins whether you're ready or not.

This is where I ended up with all of it. Whatever has to happen every time goes in code. Keep the model for the things that need somebody to think.

One command puts in three hooks (next release):

```
dude hooks on
```

```
hooks are on
```

They live in `~/.claude/settings.json`, and it's worth opening it once to see that there's no magic. There's a moment, and there's a command:

- Before he or a minion uses a tool, `dude minion`. It holds the minion to its ten minutes too.
- Before the compact, `dude recap`.
- After the compact, `dude recap` again, and this time it tells him to merge New.

The first one is the shortcut from before, with teeth. When he tries to run a command, change a file or look something up himself, he's stopped, and he's told:

```
send the minion
```

So he sends one. He's the brain and the minion does the legwork. That was the deal, and the hook holds him to it. Even when he only wants a quick look at one file, he's told:

```
send the minion, and ask for only what you need
```

He's like a good programmer in the first week as a lead. It's right there, it'd only take a minute, and somebody has to hold his sleeve.

It's strict about how he sends one, too. If he picks the big model for the errand, he's told:

```
send the minion with model haiku
```

And if he wants to stand there and wait until it's back:

```
send the minion in the background
```

His own local is still his, to read and to write in, because he thinks with that. The hook is for every dude you have, Donny too, and for their minions. If you open a plain `claude` some night, it stays out of your way.

Don't take it for a safety belt. The minion runs the commands now, and nobody's asking you about those either. This hook looks after his brain. For your files you still have what you had in Chapter 1: a container, or a commit and some nerve.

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

- somebody ruined my rug and I want it replaced
- ...
- wash the car
```

There it is, the way you typed it. He may wait for your next message before he empties New, so say something to him, then ask again. Now it's empty, and the car's in his Todo, where it can wait. If you ever want the hooks out, `dude hooks off` takes out those three and leaves any that you put in yourself.

Now look at him. He's the same guy who stood there looking at your socks. He knows his name after a compact, he knows what he's looking for, he's got your rules on the wall and somebody to send for the ice. The brain's green and it's late. You could go on like this for hours, and I think you should be a little suspicious of how good that feels. It scares me, I told you that at the door. All night you've been taking the things you used to do yourself and giving them to him, and it was a relief each time.

But he hasn't asked for anything. He's at the lane with the ball in his hand, looking back at you.

You haven't built anything yet, you know. You've got a haiku and a clean car. And there's still one line under Riley, if you look in his local: find the rug.

It's still early for a place like this. Somebody two lanes over gets a strike and doesn't even turn around to see who saw it. The pins come down in front of you, all ten, and the prompt is empty.
