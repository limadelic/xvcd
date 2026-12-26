# The Dude's Guide to Extreme Vibe Coding

by: the human

---

# Intro

## The human

This book exists because I was cursing at a parrot.

I seldom curse. I want that on the record early, because the parrot has a different record. The parrot is what I called the AI back when all it did was squawk. First it squawked poems and songs, and I ignored it. Then it squawked code, and I started playing games with it, writing a line in such a way that the bird would have to squawk the next one. I thought I was training a parrot. You can guess who was on the perch.

Then it got hands. It could open files and run things, and I gave it the first global rule of my life: greet me with a quote from the Matrix. A machine with every line of that movie at its disposal, and more often than not it picked the same one. *What is the Matrix?* You sit down to fix a form with a broken button, and before you've touched the coffee the computer wants to know what reality is.

That was a good month. Then the honeymoon ended, and if you've worked with one of these things you know how it ends. You ask for a door. It paints one on the wall. It's a beautiful door, there's a little shadow under the handle, and it tells you the door is production ready. You walk into the wall. You're absolutely right, it says, and paints a window.

So I cursed. I cursed at a text box, alone, with feeling, and I was ashamed of myself. And since I couldn't fix the bird and I couldn't fix me, I changed the bird's name. I told it to be the Dude, from *The Big Lebowski*, because who can get mad at the Dude, man?

```
days without cursing: 7
```

A whole week! Then somebody peed on the rug, as somebody always does.

```
days without cursing: 0
```

As therapy, the Dude was a flop. As anything else, he wouldn't leave. I changed tools and he came along to the new one, same bathrobe. My team started calling theirs Dude too. I'd invented a guy so I'd stop yelling at a computer, and now he was in other people's computers, and that should've worried me more than it did.

Since then I've been moving pieces of myself into him. Every time I catch myself doing a thing the same way twice, I turn it into code and hand it over, and then it's his. It's a wonderful way to work, and there's a catch you'll have spotted. Every piece that works is a piece I don't do anymore. One of these nights I'll run out of pieces, look at what's left in the mirror, and ask it: so what would I use you for?

I used to end on that question, because I didn't have the answer. I've got one now. It's in Chapter 4. I can't show it to you here, because you haven't typed it yet.

I'm the human, by the way. That's the whole name, there's no photo on the back. It isn't a very exclusive title. You've got it too, and at the rate things are going, I'd hang on to it.

![On a rainy night, a man in a trench coat stands just inside the door of the bowling alley and studies his road map, a White Russian already in his other hand, while a friend holds the door and the Dude looks on, hands in the pockets of his bathrobe.](pictures/door.webp "You only came in to ask for directions.")

## The dude

So who is he?

He's Claude Code with a name, a memory, and the habit of coming back. That's the clear answer. You can give it at parties, depending on the parties.

![In a red booth at the bowling alley, the Dude sits in his bathrobe with a milk carton at his side and a White Russian in front of him, and the friends on either side of him don't look up from their cards.](pictures/robe.webp "He's back.")

The longer one is that he's two things in one bathrobe. Some of what a programmer does is mush: read this, figure out what they meant, find a nicer way to say it. A machine that talks is good at mush. The rest isn't mush at all. Start this, stop that, count those, always do B after A. If you leave that part to a machine that talks, it'll do B after A nine times, and the tenth time it'll tell you a wonderful story about B.

So the mush goes to the Dude, and everything that can be code is code. The code comes in a Ruby gem, and the gem goes in like this.

You need Claude Code, installed, logged in and up to date. Run `claude update` even if you're sure, because the agent view, where we'll be spending the evening, needs a recent one. You need Ruby 3.3 or newer:

```
$ ruby -v
```

If you're on a Mac and never touched it, the number will be too low. Your Mac comes with a Ruby the way a hotel room comes with a Bible: it's been there a while, and nobody's counting on you to use it. Get a newer one from wherever you get your Rubies. Then:

```
$ gem install duder
```

The gem is `duder`. The command is `dude`. You do the paperwork once with the long name, and then you never have to be that formal again.

That's it, he's in. Now let me show you the way out, because I don't trust a place until I've seen the exit:

```
$ dude off
$ gem uninstall duder
```

Two tenants move out of the same apartment, and in the morning you open the door.

The first one's today's gem, 0.2.6. He left his key on the counter, and the key's the `dude` command, and it's the only thing that's gone. The dudes are still on the couch, with their files. If you've turned the bar on, it's still glowing away in the empty kitchen, so run `dude bar off` first, while there's somebody around to reach the switch.

The second one's the next release, and I'll explain those words in a minute. He packs a box: his own things, and the dudes you never wrote anything for. Your settings, your rules and your conversations he leaves where they are. He deletes none of it, either. The box goes to a temp folder, and he prints the path on his way out.

So there you are in a clean apartment, with an address in your hand, and I'll warn you, it's the second one you miss.

## Extreme vibe coding

There's a slot machine in every bowling alley, somewhere near the toilets. You know the guy who's on it. He puts in a coin and pulls. Nothing. Coin, pull, nothing. Coin, pull, three cherries, and he turns around with his arms up to see who was watching.

Prompt, hope, throw it away, prompt again. That's how most of the world vibe codes, and when it comes up cherries they put it online. I've got nothing against the guy. Give anybody a handful of coins and a free evening, and they're the guy. But don't ask him how he did it, and don't ask him to do it again on Monday with a customer looking.

Now, there was a bunch of programmers, back before the slot machine, who had a simple and slightly unhinged idea. If a thing is good, do it all the time. Code review is good? Then review every line as it's typed, two people, one keyboard, and call it pairing. Testing's good? Test before there's anything to test. Integration's good? Integrate until it's boring. They found all the knobs on the machine and turned them up until they came off in their hands. They called it Extreme Programming, XP for short, and most people who heard about it said it was a lovely idea and went back to their meetings.

I didn't go back. I picked XP twenty years ago and I've never found a reason to pick again.

But there was always a governor on the engine, and it was us. Two people can pair all day for about a day. Then somebody has a dentist, and somebody has feelings. The knobs went to ten, and we got them to six on a good Thursday.

The bird doesn't have a dentist.

So that's extreme vibe coding. It's the same knobs, with the governor off. You take each XP practice and ask what it turns into when there's an AI in it from the first minute to the last. You don't adapt it, and you don't water it down until it's fit for a meeting. I'm not inventing anything here. I'm taking the most demanding thing I know about making software and doing it with a partner who doesn't get tired, or doesn't get tired *the way we do*, and hold that thought until we get to the bar.

The Dude isn't extreme vibe coding, any more than Rails is Ruby. He's to it what Rails is to Ruby, a layer of strong opinions on top, so that one way of working gets practical. Everything he does goes back to something those programmers did, and he hasn't got a knob for anything else. That's a limit, and it's why he's worth having. What you're after is work that comes out right on Monday too, with the customer looking, on principle and not on cherries.

He's a partner, too, that's the part the slot machine guy is missing. A slot machine has no opinion of you. A pair has opinions, a pair pushes back, and over time the two of you end up with a way of working that neither one had before. You wouldn't put a coin in him. You'd get him a drink.

![At an old slot machine, a man in a grey suit points at his three cherries and looks over at the next table, where the Dude and a friend touch glasses and don't notice.](pictures/coin.webp "Three cherries. Nobody saw.")

They tell me programming is dead. Well, I was a natural-born programmer, and I feel fine. I like the new name. Vibe coder. You can laugh, it's a funny name. Now put *extreme* in front of it, tie your shoes, and see who's laughing.

## The guide

We're going bowling.

Specifically, we're going to a place whose sign lost its first letter and its last one, so it says OWLIN, in pink, over a parking lot. The regulars call it the Owlin. You'll go through it the way you go through any alley. First the shoes, then a drink, then somebody explains the rules at you, and then you play. That's four chapters, and we'll call it Part 1.

![On a bench in the bowling alley, a friend looks up the rules in a red book, a finger on the page, while the Dude, one bowling shoe on and the other in his lap, drinks his White Russian through a straw.](pictures/socks.webp "He's on step one.")

Each chapter has three topics, and each topic is one ball. Four times three is twelve. A perfect game of bowling, the thing people have framed over the bar, is twelve strikes in a row and not one ball more. I'm choosing to call that a plan.

**The job.** You're going to build the Dude. He starts with nothing, not even a bathrobe. By the end he'll have a name, a meter, some manners, and help. He also had a rug once. It really tied the room together. It's gone, and he doesn't know that yet, because nobody's told him. That part's going to be up to you.

**The dollar and the arrow.** When a line starts with `$`, you type it in your shell. When it starts with `>`, you type it to Claude: to the Dude in his session, usually, or to whoever's there. Don't type the dollar or the arrow. Somebody always types the dollar.

```
$ this is for the computer
> this is for the dude
```

**Last call.** Learn these two before any others, because they're how every night at the Owlin ends, and how the next one starts:

```
$ dude off
$ dude on
```

Off, he goes home. On, he's back. There's no name in there, so it's the Dude you mean, and nobody else in the place looks up. Don't type them yet, though. He doesn't exist. You'll make him in Chapter 1, with `dude new`, and until then you're turning off the lights on nobody.

**Next release.** You'll see those words by some of the commands. They're built and tested, but they aren't in duder 0.2.6, which is what I had when I wrote this. You know how your ball goes in the hole at the far end, and there's a rumble under the floor, and you stand there with your hand out? It's in the rumble. `gem list duder` shows which one you've got, and if yours is later, the ball may be up already.

**What's true.** I made up the alley and everybody who drinks in it. I didn't make up the commands. When the book says he prints a thing, he prints that thing. What he *says* is another matter, since he's a machine that talks, so your Dude will find his own words. If yours turns out funnier than mine, keep it to yourself.

**That line at the bottom.** From now on, every topic ends with some little blocks and a score. Never mind it for now. It's like the oil light in a car. I'll tell you what it means right after I've made you ignore it for a whole chapter.

Bring socks.

---

# Part 1: Solo Dude

# Chapter 1: Bootstrap

You walk in, and before you've even seen a lane there's a man behind a counter who wants your shoes.

Think about how strange that is. You've known this man for four seconds. He takes the shoes you came in with, the good ones, and he gives you a pair that's been worn by nine hundred strangers, in three colors that were never meant to meet. He sprays something in them while you watch. And you put them on! You do it every time, because the floor in there is different, and your own shoes are wrong for it.

Look at the soles before you tie them. In a proper pair, one shoe slides and the other one stops. The left one's smooth, if you're right-handed, so you can glide up to the line. The right one's rubber, so you don't go over it. It took somebody a few broken noses to work that out.

You can always spot the people who got two of the sliding kind. They're the ones on the floor.

## Yolo

The stopping shoe first.

```
$ mkdir rug
$ cd rug
$ git init
$ git commit --allow-empty -m "before the dude"
```

That folder's new and empty, and it'll do, but put some code in it before Chapter 4, or you'll be sending people to search a bare floor. If you've got a project already, with real code in it and everything committed, that's better, use that one. What matters is that you're in a project folder, not in your home, and there's a commit under your feet. When it all goes sideways, and it's going to one day, that commit is the place you go back to and pretend.

And the sliding shoe:

```
$ dude yolo
```

Claude asks if you trust this folder. You made it ninety seconds ago, so you probably do. Then it shows you a disclaimer, once. Read it. I know you don't read those, and I'm telling you this is the one to read, because of what you've just run. Under the bathrobe, `dude yolo` is this:

```
claude agents --dangerously-skip-permissions
```

You don't often meet an option that comes with its own review.

Out of the box, Claude asks before it does things. May I run this? May I change that? It's polite, it's safe, and by the fortieth time you're hitting Enter like a man feeding a slot machine, and you haven't read a question since the sixth.

With yolo the questions stop. It goes quiet, your feet come up off the floor, and you're flying. It's night, the whole city's lit up underneath you, and you're so happy. He can run anything you can run, so there isn't a street down there he can't get to.

Then you look down.

One of those lights is your project, with a net under it. That's Git, and it brings the project back, up to your last commit. The other lights are the other files on your machine, and Git doesn't bring those back. The road out of town is the network, and Git can do nothing about what's gone out on it. The people who make Claude say to use this only in an isolated container or a VM, which is a city with nobody living in it.

And that tall building, with every window lit?

"That's a customer database," says a big man on the next bench, doing up his laces. "Is that on your *laptop?*"

Then don't run it on that laptop.

"Good," he says, and pulls the knot tight. His name's Walter. He hasn't been introduced yet, and he's not going to wait for it.

Those old XP people had a short list of things they valued, and one of them was courage. Everybody loved that one. It looked great on a mug. But it always came as part of a set: they had the courage to change anything because they had the tests to catch them. So those are your shoes, and you need the pair. Be as brave as you like, with a commit under you.

![A man stands at the lane with his eyes shut and the ball at his chest, perfectly calm, while a friend sets up the bumper rail along the gutter and the Dude watches from a bench with a White Russian.](pictures/net.webp "Somebody checked.")

```
🧠 ██▓░░░░░░   🎳 X
```

## Agent view

You're standing in front of an empty screen with a place to type. This is the agent view, and it's the lanes: it shows you all of them at once, and who's on which. Right now nobody's on any.

Type this and press Enter:

```
> write a haiku about bowling
```

A row appears. Somebody's here! That row is a session, one conversation with one Claude, and it's already working. Move down to it, press Enter, and you're inside, and there's your haiku. Mine went:

> *Ten pins wait in white.*\
> *The ball thinks about it, long.*\
> *Gutter. Night goes on.*

I've read worse on greeting cards. I've *sent* worse. Yours will be different, so take a second with it. Read it out loud if you're alone.

Now give the poet a name and a color, so you'll know him from across the room:

```
> /rename donny
> /color blue
```

Everybody, this is Donny.

Donny's sweet. Donny's here to bowl. And you'll notice something about Donny, which is that he only ever knows what's been said since he sat down. Whatever happened before that, whatever everybody else was in the middle of, he missed it. He'll come in halfway through any story, for as long as you know him, and ask who we're talking about.

"Who are we talking about?" says Donny.

See, that's what a session is. It's a conversation, all of it, and nothing else. There's no Donny in a drawer somewhere behind the conversation. Hang on to that, because in Chapter 4 I'm going to use it to make you sad.

With nothing typed on the line, press the left arrow, and you're back with the rows. They sort themselves into *Needs input*, *Working* and *Completed*, and Donny's in one of them, keeping it warm.

Ctrl+S puts the rows by folder. Think of a folder as a lane: there's one, and Donny's on it. Space, and you're leaning over the rail for a peek. Tell him you're only trying the keys. He's thrilled to be part of it. Enter, and you're on the bench next to him. The left arrow gets you up again.

Don't press Esc yet. It closes the *view*, and that's all. You've gone out for some air, and the sessions carry on without you.

There's a card taped to the wall:

| Key | What it does |
|---|---|
| Left arrow, on an empty line | back to the rows |
| Ctrl+S | groups rows by folder, and remembers it |
| Space | peeks at a row, and you can answer from there |
| Enter | opens a row |
| `?` | shows the keys |
| Esc | closes the view |

And under it, in ballpoint, the house rule. Two sessions in the same folder can edit the same file at the same time, and neither one knows. That's two people on one lane, both watching the pins. Donny's got his to himself tonight.

There's a lot more to this screen, and it'll make a lot more sense when there's a crowd in it. Tonight you're only here to see that the lights work.

![In a warm neon alley at night, the Dude lies back with a White Russian and his feet up on the ball return, a friend next to him smiles, and two more friends bowl, each on a lane of their own.](pictures/wave.webp "He's supervising.")

```
🧠 ██▓░░░░░░   🎳 X X
```

## New dude

Press Esc, and you're back in the shell. Here's the moment, then. I'd like to tell you there's lightning.

```
$ dude new
made: dude
```

There isn't any lightning. Look who's here, though. You can look all you like, `dude ls` only lists:

```
$ dude ls
  dude
  donny
```

There are two rows, and they look the same. They're both Claude, and you'd get a decent haiku out of either one. But Donny's a conversation, and the Dude is a conversation *and two small files that aren't in it*. One of the files is for his notes, and it's as good as empty. The other one says who he is. I've got it here, you can read the whole thing:

```
You are dude.
```

Three words! There are people who paid for a retreat in the desert and came back with less.

It doesn't look like much. But long conversations get squeezed, and you'll see that happen before the night's over, and what falls out is gone. When it happens to the Dude, there's something standing outside the conversation that still knows his name. Donny's got nobody out there.

Go and say hello. Run `dude yolo`, open his row, and ask him the big one:

```
> who are you?
```

He'll tell you he's the Dude. He's very relaxed about it. People have climbed mountains over that question, and it turns out you can just write it down.

Now you tell him something:

```says
> somebody ruined my rug and I want it replaced
```

He'll answer, in words of his own. Then press the left arrow, and Esc, and you're in the shell, and you're hungry. There's a dinner in the middle of this one:

```
$ dude off
off: dude
$ dude on
on: dude
```

No name means the Dude. He lives in the folder where you typed `dude new`, but `on`, `off` and `ls` work from any folder, so you could've done it from the restaurant. Wipe your chin, run `dude yolo`, open his row again, and ask:

```
> what did I lose tonight?
```

He knows. It's the same dude and the same conversation, and as far as he can tell you never got up.

Go back out to the shell, because the league secretary's here with the sheet. She does it all in pencil. She's met bowlers. The big man from the next bench is first in line.

"Name?" she says. "Color?"

```
$ dude new walter color blue
made: walter
```

"I was blue," says Donny.

"I've *always* been blue," says Walter, who's been on the sheet for four seconds.

With two of them on the sheet, a name says which one you mean. `dude walter off` sends Walter home, in theory. `dude walter on` wakes him up, and that one's never been a problem.

They've got a Walter on Mondays, she says. Would he mind?

```
$ dude walter mv smokey
walter is smokey now
```

It's only the name she's changed. He keeps the conversation, and he keeps the blue.

"No," says Smokey. "There's *already* a Smokey, and his foot goes *over the line*. I'm not signing for that man's foot."

```
$ dude smokey mv walter
smokey is walter now
```

"Thank you," says Walter. We'll get to the foot.

By now the pencil's warm, and she goes back to the top of the sheet:

```
$ dude rm
removed: dude
```

There wasn't a name in that, so that was the Dude himself. `dude ls` still shows him, with a line through him. For Walter you'd have to say so, `dude rm walter` or `dude walter rm`, she'll take it either way around. Donny's looking at the line.

So she turns the pencil over:

```
$ dude -rm
back: dude
```

She rubs the line out, blows the crumbs off the paper, and there he is. Everywhere else in the shell, a dash near an `rm` means you're pressing harder. Here it's the end with the eraser.

That's his whole life on one page: `new`, `ls`, `on`, `off`, `mv`, `rm`, and a dash for regret. You're wearing the shoes. Your own are back there in a little wooden box, with a number on it, and you've already forgotten the number.

![At the bar of the bowling alley, the barman lays a new bathrobe over the shoulders of a shy new man in a shirt and tie, and the Dude, on a stool in his own old robe, lifts his White Russian to him.](pictures/stool.webp "Long live whatshisname.")

Never mind. The Dude remembers everything. It's early.

```
🧠 ██▓▓░░░░░   🎳 X X X   30
```

---

# Chapter 2: Bar

There's a bar, thank God.

You sit down. The Dude's already there. He orders what he always orders, vodka, coffee liqueur, cream, three things in one glass, and he watches the cream go down through it. He'll do that for a good minute. If you ask him what he's doing he'll say he's working, and by the end of this chapter you'll agree with him.

XP teams used to put the state of the project up on the wall. It was a big ugly chart, where you'd pass it on the way to the coffee. Nobody had to call a meeting to find out if things were bad. You'd know from the way people were standing in front of the wall. You make the truth large, you put it where the eyes go anyway, and then you trust people.

He's got a wall too:

```
$ dude bar on
bar is on
```

If you've already got a status line in there, he'll say `another status line is there` and leave it alone. He doesn't move another man's drink. If you want his, you'll have to move yours first: it's `statusLine` in `~/.claude/settings.json`. It's your glass, so it's your call.

Open his row and look along the bottom of the session:

```
🧠 ██▓▓▓░░░░ 🌞 ████░░░░░ 🌛 ██░░░░░░░ 🐸⁸🎭²
```

There are three things in the glass: a brain, a sun and a moon, and a frog in the company of some theater masks. Drink it slowly. This is the most advanced chapter in the book, and all you have to do in it is look.

## Brain

Here's the thing I wish somebody had told me while I was still yelling at the parrot. *He doesn't remember anything. He rereads.*

Picture his spot at the bar, and say nobody ever clears it. Every glass stays, and every napkin, every peanut shell, everything you've said and he's said and every file he opened to check on something. When you say a new thing, he looks over the whole counter, from the beginning, and answers. Then your new thing goes on the counter too, with his answer next to it. The next time you speak, he looks at all of it again.

So he's very attentive, and he's running out of counter.

![Glasses, coasters and peanut shells crowd the bar, and while the barman holds up one more full glass, the Dude points at the one empty coaster and two friends look on with small smiles.](pictures/counter.webp "Room for one more?")

That counter is called the context, and the brain shows you how much of it is taken:

- **█ Solid** was there before you opened your mouth. It's Claude's own instructions, its tools, and your rules, when you've got some.
- **▓ Shaded** came after. It's the talk, the files, the peanuts.
- **░ Light** is free counter.

It's green to begin with, it turns yellow from a third full, and red after two thirds. And when it's full, there's no scandal and no error. The barman comes by, writes a summary of the evening on a napkin, sweeps everything else into a bin, puts the napkin down where the evening used to be, and says, "Go on, you were saying."

It's called compacting. The Dude looks at the napkin and goes on.

And it's a good napkin, mostly. It'll have the big things on it, what you're building and what's done. But somebody else decided what the big things were. That name you both agreed on around eleven o'clock, that thing you told him never, ever to do: they might be on the napkin. How sure are you?

Once you know about the counter, a lot of the old cursing explains itself. He was brilliant at nine and strange by midnight, and you took it personally. It was only peanut shells.

So keep an eye on the shaded part. When it jumps, ask yourself what he just put on the counter. It's nearly always something big he read to find something small. We'll be doing something about that, and it's the reason there's a Chapter 4.

*Next release:* you can ask for the bar from the shell, and this draws you the whole line:

```
$ dude bar
```

If he's never drawn a bar yet, he'll say `no bar yet for dude`. You can ask for one piece, too, and this draws just the brain:

```
$ dude bar brain
```

And this takes it off the bar:

```
$ dude bar brain off
brain is off
```

I know. Everybody's had a morning like that.

Oh, and that line at the bottom of every topic. This book's got a bar as well. The solid part's what you walked in with, and the shaded part is what I've put in your head since. You'll have noticed that it only goes one way.

The X's are strikes, one for each topic, and I'm being generous. The number's the score, and it's always running behind you, because in bowling a strike isn't worth anything definite until you've thrown the next two. That's why there wasn't a score at all until your third ball. Most of what I'll show you tonight works the same way.

```
🧠 ██▓▓▓░░░░   🎳 X X X X   60
```

## Sun and moon

The barman keeps two slates behind him, and he looks at the clock before he looks at the glasses.

The slates are your tab. If you're on a subscription, the sun 🌞 is tonight's, and it's the five hour limit. The moon 🌛 is the week's, and it's the seven day limit. The barman draws blocks for what you've drunk, so the blocks are how much you've used.

Say you sat down at seven, so the sun's evening is over at midnight. You drank four blocks out of nine in the first hour, and you've ordered nothing since. Is four a lot? The barman won't say until he's found the clock, because the blocks have a color, and the color's your *pace*: what you've used, against the time that's gone.

At eight o'clock, those four blocks are **red**. You're going more than twice as fast as the clock. The barman puts both hands on the bar. "Sir," he says.

At half past eight, they're **yellow**. You're ahead of the clock, but not by double. The barman's got an eyebrow up.

At ten, they're **green**. You're going no faster than the clock, and the barman's polishing a glass and telling somebody about his sister's boat. It's the same four blocks. Nothing moved but the clock.

![Behind the bar glow a yellow neon sun and a blue neon moon, and the barman, about to pour a drink, looks up at the clock while the Dude and a friend wait at the counter.](pictures/moon.webp "He looks at the clock first.")

So you order again, and at half past eleven it's eight blocks of the nine, and green, by a hair. That's a night well spent. The moon reads the same way, with the week for an evening.

Down at the end there's a man whose company's paying, on an enterprise plan. His slates are in dollars. The sun is today and the moon is this month. The man was telling a story until he looked up at the moon. In the next release, if there's no limit that the bar knows of, his slates show only the money, and no blocks.

The barman never cuts anybody off. You can be red and he'll pour, and ask if you want ice. Slowing down is your job, and there are two ways. Take a break, and let the clock catch up. Or ask for something smaller:

```
> /model
```

Pick a lighter one, and the blocks come slower. And if you'd rather drink without the slates looking at you, have the barman turn them to the wall:

```
$ dude bar usage off
usage is off
```

Put `on` where the `off` is, and they turn back around, up to date. The barman goes on writing on them either way.

```
🧠 ██▓▓▓░░░░   🎳 X X X X X   90
```

## Models

The Dude's landlord has a show in the back room tonight, and everybody's going, because it's the landlord. The playbill's taped to the door:

| | Name | Good for |
|---|---|---|
| 🐸 | Haiku | the small one, quick on its feet |
| 🎸 | Sonnet | the one who can play anything you ask for |
| 🎭 | Opus | the big drama, the deep thinking |
| 🦄 | Fable | well, it's a unicorn |

"There's one called *Haiku?*" says Donny. It's the best night of his life.

But the room's empty, and the chairs are still out in the van. Somebody's got to carry them in. One trip is one answer, and the small number next to a name is its share of all the answers in this session, out of ten. A light follows whoever's carrying right now. On your bar, the light is the color behind the emoji.

The first time most people look, the bill says `🎭¹⁰`. That's the actor with the masks, the greatest tragic actor of the age, bringing in folding chairs one at a time and giving each its due. You won't hear a complaint. But look at the moon. It's filling up, and it's filling up with chairs.

![An actor in a long red velvet robe, seen from behind with a tragic mask on the back, carries one folding chair to the stage, and four more chairs lean on the wall.](pictures/chairs.webp "Four more.")

Nobody chose this. The actor was in the room, and nobody asked the frog. And a lot of the work is chairs, like finding which file has the word *carpet* in it. So tell the Dude:

```says
> use a Haiku subagent for the small work
```

That gets you the frog as a helper, a second Claude, and a helper's trips count on the bill too. The other way to get a second name up there is `/model`.

Look at the bill again later:

```
🐸⁸🎭²
```

Eight trips in ten were the frog's, and two were the actor's. The actor's in the front row now with his eyes shut, working out what the evening's about. That's the two. A big frog and a small mask is a good sign. Just check that the chairs face the stage, because it only counts if the work's still good. When it is, you've got the most useful trick in this book, and there's a whole chapter coming that's about nothing else.

On an enterprise plan the bill has no numbers, only the light.

And if you'd rather not know:

```
$ dude bar models off
models is off
$ dude bar off
bar is off
```

The first one takes the bill off the door. The second one puts out the lights in the whole place, and the rest of your settings stay the way they were. Now put both back, with `dude bar on` and `dude bar models on`, because Chapter 4 needs them. Give it a week before you decide. You've only just found out who was carrying.

The Dude's finished his drink. As far as I could tell he did nothing at all for three topics, and he knows exactly how full he is, how fast he's going and who's doing the work. When did you last know all three?

"Do I get a frog?" says Donny.

You told the Dude about the frog. Nobody told Donny. And you've said twice this week to run the tests before a commit, and there's somebody coming in the door right now who's never heard of it. Are you going to say it again to every one of them, every night? Walter's already on his feet. He's been waiting for this chapter since the shoes.

```
🧠 ██▓▓▓▓░░░   🎳 X X X X X X   120
```

---

# Chapter 3: Rules

Over the lanes there's a board with the rules of the house, and under the board there's Walter.

"This is what separates us," says Walter, "from *miniature golf*."

Walter's right more often than you'd like. That's what makes him so hard to sit next to. He knows a thing about rules that people who hate rules don't, which is that they're what lets everybody else relax. You don't have to discuss the line every time somebody bowls. The line's there. It's painted on the floor.

Good XP teams had this too. They'd agree on one way to write the code, the whole team, and after that you couldn't tell from reading it who'd typed it, or who'd lost the argument. The rules belonged to everyone. Anybody could change one, and you did it by talking, and then you wrote it down.

Your team's a bit odd. It's you, and a fellow who reads the whole counter every time you open your mouth. But that makes it easy: if you want him to know a rule, put it on the counter.

## Global

The board over the lanes is the old kind, with plastic letters you push in by hand. Everybody who comes in reads it at the door, before hello. That's every dude, every session, and the board is this file:

```
~/.claude/CLAUDE.md
```

So you're up the ladder with the box of letters, and Walter's holding the ladder. If there are letters up there already, leave them and add yours underneath. A fellow called Eli is going to quote you a line number later, and it won't match the 7 in this book. That's fine. If there's no board, open that file in your editor and start small.

"I've got nine," says Walter, and starts dictating.

You put up one: run the tests before a commit. Why that one? Because you've said it twice this week, and there's going to be a third time, and that's when you get the ladder. A rule's a thing you got tired of saying. It's why my board's no use to you. It's a map of where *I* got hit.

![An arm reaches from a ladder and puts one white dash on a huge empty letter board over dark bowling lanes.](pictures/board.webp "That's one.")

Then you start a section called Shortcuts. A shortcut is one word that stands for a sentence. You type the word, and the Dude does what the line says. But the box is out of dashes, so you push in a star. It'll do. Nobody's going to notice.

Here's what you type into the file, star and all:

```
# Core rules

- run the tests before a commit

# Shortcuts

* tldr: say it again in one line
```

You can read the board from the shell, too, without opening the file. This prints all of it:

```
$ dude global
```

For only the shortcuts it's `dude global shortcuts`, and you don't have to finish the word:

```
$ dude global short
# Shortcuts

* tldr: say it again in one line
```

There's one person who hasn't read it. The Dude read the board on his way in, before you got the ladder out, and he's been at the bar ever since, with his back to it. Send him out and back in:

```
$ dude off
off: dude
$ dude on
on: dude
```

And the next time he gives you eleven paragraphs and a table about a missing comma:

```
> tldr
```

There's one line. "It was the comma." Beautiful.

"That leaves eight," says Walter, who hasn't let go of the ladder.

No, Walter. Every letter up here goes in the solid part of the brain, for every dude, from the first minute of every session. Two hundred lines is wallpaper, and one more than that and you'll hear it from Eli. So write few, and write them short, and when a rule stops earning its spot, climb up and take it down.

Now come down, and mind the last step. One rule and one shortcut is plenty for now.

And don't feel silly about your first one. My first one asked for Matrix quotes.

You'll find, by the way, that a good shortcut is a curse that's gone to finishing school. I look at that `tldr` and I know exactly what I used to type there.

```
days without cursing: 1
```

```
🧠 ██▓▓▓▓░░░   🎳 X X X X X X X   150
```

## Local

The board's for everybody. This one's just for him.

In the pocket of the bathrobe there's a matchbook. It's where he writes the things that he, this one particular dude, can't afford to lose. The barman never touches it. He can sweep the whole counter, and the matchbook's in the pocket.

It's called the local. It's that second small file from Chapter 1, the one for his notes, and so far it's got his name in it. The label says `CLAUDE.local.md`, it's in `.claude/dudes/dude/` of your project, and each time he starts he's told where it is, and that his riley, his todos and his rules go in it. The riley is the main thing, so let's give him something to live for. Tell him, in his session:

```says
> The main thing is: find the rug. Write it in your local as the riley.
```

And now check that he did. Put an exclamation mark in front, and you're running a shell command without leaving the session:

```
> ! dude local riley
## Riley

- riley: find the rug
```

That only works in there with him. Out in a plain shell, you get this:

```
$ dude local
failed: no session
```

That's fair. It's his pocket, so you've got to be standing next to him.

There are three sections in a local, and that's enough for anybody:

- **Riley** is the main thing. There's one.
- **Todo** is what can wait.
- **Rules** are the rules that are only for him.

Fill in a bit more, just by telling him, and `! dude local` will show you the lot. The lines in it go like this:

```
- riley: find the rug
- car: get it back
- drink: white russian
```

The first word's the name of the thing, and the rest is how the thing stands *now*. When the car comes back, that line goes. When he switches to beer, that line changes. You don't add one underneath saying that as of Tuesday, following discussion, the drink's been revised. It's a matchbook. Have you seen the size of a matchbook? If you want a diary, get one with a little lock.

I need to talk to you about the riley, though, because it's the best thing in this book, and it's one line long.

You know the movie. A man wants his rug back. That's all he wants! It's a perfectly good rug, and it's a reasonable thing to want. And everybody he meets has a better idea. There's a briefcase. There's a kidnapping. There's art. Each one's more interesting than the rug, and each one makes sense at the time, and he keeps saying yes. Two hours later he's been hit on the head by most of Los Angeles, his car's on fire, and he *still hasn't got a rug.*

That man had no riley.

![A hand in a burnt bathrobe sleeve holds up an open matchbook, and a car burns on the street behind it.](pictures/matches.webp "Right. The rug.")

You'd think it's laziness that kills a project, or bad code. But picture yourself at one in the morning with nineteen files changed. Every change is an improvement. It's all been fascinating. And the thing you sat down to do hasn't been started. What gets you is the second good idea. And you've got a partner now who'll chase any idea you mention, instantly, at full speed, and tell you it's a great one.

So there's one line, and there's one of it. When something shiny comes by, it goes in Todo, where it'll be safe, and where nine times out of ten it'll turn out to have been a briefcase. When the main thing really does change, say so out loud and replace the line. You can't have two. If you've got two main things, what you have is a sentence with *and* in it, and a long night ahead.

"What's *my* main thing?" says Donny.

Nobody at the bar says anything for a second.

"You're bowling great, Donny," says the Dude.

```
🧠 ██▓▓▓▓▓░░   🎳 X X X X X X X X   180
```

## Eli

At the end of every lane there's a line on the floor, and at the Owlin there's a fellow who sits next to it. His name's Eli. He came in with the gem. He doesn't bowl, he doesn't drink, and he's never raised his voice. If your foot goes over the line, he says so, and he tells you where.

Let's show him the board:

```
$ dude eli global
~/.claude/CLAUDE.md:7 Shortcuts mark * is not -
```

There it is! It's on line 7, in Shortcuts, where there's a `*` and there should be a `-`. You were out of dashes, I know. Eli doesn't care. Go and change the star to a dash. Walter's got a pocketful. He's had them since the ladder. Then ask Eli again:

```
$ dude eli global
$
```

He's got nothing to say. This is the highest praise there is. You'll wait for a green check mark, or some confetti, and it isn't coming, and after a while you'll start to find it restful.

Walter's out of his chair.

"That's *it?* The man had a *STAR!*"

"It's fixed, Walter."

"There's no *consequences?*"

Here's what else gets a word out of him:

| Eli says | What you did |
|---|---|
| `lines 208 > 200` | the file's too long |
| `Core rules bullets 8 > 7` | there's one core rule too many (shortcuts can have 20) |
| `Core rules chars 279 > 255` | that isn't a rule, that's a speech |
| `Core rules is missing` | you've got a board with no rules on it |
| `Music is not a region` | he calls a section a region, and he knows only certain names |
| `Git link a.md is not there` | you're pointing at a file that doesn't exist |

I admire the greater-than sign. *Two hundred and eight is greater than two hundred.* You could take Smokey's foot, Walter's entire position and forty minutes of shouting, and put it all in that one character. It's over the line. There's nothing to discuss, and nobody has to get anything out of a bag.

![A quiet man in a grey cardigan crouches at the foul line and puts one finger on it, right beside the tip of a bowler's shoe, while she looks down with the ball in her hands and the Dude leans in to see.](pictures/line.webp "It's a toe.")

(The Music one and the missing one both go away in the next release: you'll be able to call a section whatever you like, and none of them will be required. Walter's appealing.)

You'll grumble about the limits, and you'll be right that seven's a made-up number. But try it once. You've got eight core rules, and he says `8 > 7`, and now you've got to look at all eight and decide which one you'd miss the least. You've been carrying that one for months. You'd never have looked if there'd been room.

And here's what I like best about him. He never touches the file, and he never says whether a rule is any good. You could write `- always deploy on a Friday` and he'd check your dash and let you through. He measures. That's the piece that can be code, so it's code, and it gives the same answer at midnight that it gave at nine. Whether a rule's *wise* is mush, and the mush is between you and the Dude.

"So who decides if it's a *good* rule?" says Walter.

You do, man. That's the job. It might be the only one left.

And the Dude's read the board, and he's got the riley in his pocket, so he goes off to look for the rug. By himself. It's only forty files. He'll be right back.

```
🧠 ██▓▓▓▓▓▓░   🎳 X X X X X X X X X   210
```

---

# Chapter 4: Abide

You've got the shoes, you've had the drink, you've read the board. You're standing at the lane with nine strikes behind you, and people at the other lanes have started not looking at you, in that way people have.

So let me tell you something about that movie. It's a bowling movie. There's bowling all over it, there's a tournament, there's bowling in his *dreams*. And the Dude never bowls. Go and watch it again if you don't believe me. You'll see him at the lanes. You'll see him in the shoes, with a drink in his hand. Other people throw. You never once see that man let go of a ball.

You can see it five times before that lands. You think abiding means he's lazy.

XP had a rule that you go home on time. They called it sustainable pace, and of everything on the list, it's the one that got laughed out of the most buildings. People heard it as being nice to programmers. It's got nothing to do with nice. A tired programmer writes the bugs that a rested one spends the week taking out. You go at a speed you can still be going at next year.

Your partner doesn't get tired in the legs. But you've seen the counter now, so you know where he does get tired. Every single thing he does himself ends up in front of him, and he's got to look at it all for the rest of the night. If he does everything, he's wiped by ten.

If he wants to still be here at closing, he can't be the one who throws.

## Minion

You're going to like this. Go to the board, and put one more line under Shortcuts:

```
- abide: send a minion on haiku for the legwork
```

Send the Dude out and back in, so he's read it:

```
$ dude off
$ dude on
```

And then, in his session:

```says
> which files in here say anything about a rug? abide
```

If there's no rug in your project, ask about something it does have. And `abide` can go at the front or at the end, he doesn't mind.

Watch what he does. He doesn't get up. There's a pad of order slips on the bar, and he writes your question on the top one, tears it off and holds it out, and a frog takes it to the kitchen.

The frog's a minion. It's the Haiku helper from Chapter 2, sent on an errand: a second Claude, a small one, with a counter of its own that's completely bare. Back there it reads your forty files, and it gets peanut shells everywhere. Then the slip comes back with "these three" written on the back, and the frog's gone, and so is its counter, and all forty files with it. What landed in front of the Dude is one slip.

I've got one of my own here. While we've been talking, I had a frog read the fine print on the shoe rental. It's posted by the shoes, behind the plant. I'm told it runs to sixty pages. Here's what I got back:

> *Return the shoes. They're not liable for anything.*

I'll never know what else was in there, and I feel wonderful. Now look at the bottom of this topic when you get to it. The book's brain hasn't moved since Eli, because the reading happened on somebody else's counter. It's the same on the Dude's bar, and over there the frog's number goes up too, and now you know what it was carrying. In Chapter 2 the bar was only pretty. Now it's how you can tell.

"Give me that," says Walter, and takes the pad. He writes *look into the rug*, and underlines it, twice.

Don't ever send that one.

That frog takes a long time, and what it brings back is a painting of a rug. It's a beautiful rug, there's a little shadow under the fringe. Then the frog's gone, and its counter's gone, and the painting's on the Dude's counter, right in front of him, all of it, and he has to look at it for the rest of the night.

![A painting of a rug in a gold frame, taller than the man who holds it, stands on the pale place where the rug was.](pictures/painting.webp "Rug: looked into.")

So this gets taped up over the pad:

| Slips that work | Slips that don't |
|---|---|
| which files use the old login? | look into the login |
| run the tests, tell me which ones fail | make it work |
| change this name to that one, in this file | clean up the code |

Could you give it to a stranger with a bus ticket? Anything on the left, you could. Anything on the right needs somebody who's been here all evening. If you can't say in one line what should come back, it's not a slip yet. So take baby steps, and if a slip comes back wrong, don't write a longer slip. Tear it in half.

Sometimes a good slip goes bad back there, and you can't tell from your stool, because a frog that's lost sounds exactly like a frog that's busy. So in the next release there's an egg timer in the kitchen window, set for ten minutes. If the frog's got something on the stove when it rings, it can finish that. But the next time it reaches for anything, it hears this:

```
time is up: report what is done and what is left, then stop
```

"Send it back in," says Walter. "Same slip. *Underline* it." No, Walter. It'd get lost behind the same shelf. What's left is your next slip, half torn already, so take one small corner of it, send that, and see where you are when it comes back. It feels slow. So does waiting for a lost frog.

And the Dude will forget. I've got to be honest with you about that. The line's on the board, he's read it, and an hour later there he is on his hands and knees in forty files, with the pad right there on the bar, because it was only a *quick* look. He means well. So does everybody who owns a treadmill.

In the next release there's a hook for that, and it's the last ball of the night. If he goes to run a command, change a file or search through them himself, it stops him halfway off the stool, with three words:

```
send the minion
```

He can still get at his own matchbook. But somebody else throws.

```
🧠 ██▓▓▓▓▓▓░   🎳 X X X X X X X X X X   240
```

## Recap

I've been saving this one all night. It's about what happened to Donny, and to tell it right I've got to go back to when he first sat down, because there's a thing he said that I didn't mention at the time, and it changes the way you see the whole

```
🧠 ██▓▓▓▓▓▓▓

compacting the book...
```

> **Summary of the book so far.** The human, a software professional, had a disagreement with a bird. A bowling alley was visited and the user was issued footwear. Several individuals were created, two of them blue. The concept of a bar was explained at a bar. Walter expressed views. There is a rug; its status is unresolved. The user asked for a haiku about bowling. A haiku was provided. The next step is to continue.

```
🧠 ███░░░░░░
```

Go on, you were saying.

It's a good summary! I can't find a mistake in it. It's all in there: the bird, the shoes, the rug. I'd sign it.

*A haiku was provided.*

And the thing Donny said, the one I'd been saving all night? Don't look at me. It was on the counter.

That's how it happened to him, too. There wasn't any drama. He'd been talking all evening, and his counter filled up, and the barman came by with a napkin and a cloth. If you go over there now, he's perfectly friendly. He knows there was a haiku, it says so right there on the napkin. Ask him how it went.

![A man in a bowling shirt, seen from behind, sits alone at a nearly closed bar with one napkin on the counter.](pictures/recap.webp "Did I miss anything?")

He's still sitting there. I think that's what gets me. He's got the same name and he's still blue, and he looks at you like somebody who's just come in halfway through a movie. The old words are in a log on your disk somewhere, if you know where to dig. But *he* doesn't have them, and he doesn't know there's anything to miss. Walter wanted to do something, so he put the bin with the peanut shells into a coffee can, and he's started on a few words, and it's turning out to be mostly about Walter.

So what do you do for the Dude? His counter's going to fill up as well. That can't be helped, they all do.

You could try and save everything, but everything is what filled the counter. You could ask for a better napkin, and it'd be better, and it'd still be somebody else's idea of what mattered. Or you could ask yourself what's on that counter that can't be made again.

It isn't the code, the code's in git. The files are where they always were. And everything the machine said, every clever paragraph, well, there's more where that came from. It can do you a haiku about bowling every four seconds until the sun burns out.

What's left is what *you* said.

So that's what `dude recap` saves. You don't run it yourself, a hook does, and it comes with the last ball. Just before the barman's cloth comes down, it takes what you've typed since the last time, word for word, typos and all, and writes it in the matchbook under a section called New. It takes nothing Claude said. Then the counter's wiped, and somebody tells the Dude where his local is, and says one more thing to him:

```says
Merge its New section into Todo and Rules, then empty it.
```

And he takes out the matchbook, and reads what you wanted, in your own words, and puts each thing where it goes. The napkin's there too, and he can use it for the rest.

It doesn't sound like much. It's plumbing, it copies some text. But look what it does to a long night. You take away every answer and all the noise, all the *you're absolutely right*. Here's what this one looks like, if I do it to you, going back to when you first sat down with him:

```
## New

- who are you?
- somebody ruined my rug and I want it replaced
- what did I lose tonight?
- use a Haiku subagent for the small work
- tldr
- The main thing is: find the rug. Write it in your local as the riley.
- which files in here say anything about a rug? abide
```

Read it again, slowly. That's you. Give or take a line, that's all you did tonight. You asked somebody who he was, you told him what mattered, you told him when to stop talking, and you sent him to look for something that was lost. It's seven lines, and he did everything else.

And you won't find the haiku in there. You asked Donny for that one, and Donny never had a pocket.

I told you at the beginning that I had an answer, and that you'd have to type it first. There it is. I'd been so worried about it. I kept giving him pieces of me and counting what I had left, and I was sure that one day I'd get to the bottom, there'd be nothing in the mirror but a bathrobe, and I'd have to ask it what I'd use it for. And all along the answer was down there in the plumbing. The machine runs out of room. Everything's got to go, and there's one thing in the whole conversation that has to be kept exactly as it was, because nobody can make more of it. It keeps the human.

He can write the code. He can write the tests, he can send the frog, he can do it all night. But he didn't know there was a rug until you told him.

Somebody's got to want the rug.

```
🧠 ███░░░░░░   🎳 X X X X X X X X X X X   270
```

## Hooks

It's late. They've turned the lights off over the far lanes. You've got one ball left.

Listen to the floor for a second. There's that rumble. You threw a ball down there, and it's coming back, and in your whole life you've never once had to ask for it. There's no sign on the wall that says *please remember to return the balls.* Nobody's relying on anybody's good intentions. There's a machine under the floor, and it does it every time.

![The Dude stands between two friends with a White Russian in one hand, and his other hand already rests on the ball that waits on the ball return, while his eyes are on his friend.](pictures/pin.webp "He didn't even ask.")

That's a hook. A rule on the board is a request, to somebody who's fond of you, and has a lot on his mind. A hook is under the floor. At a certain moment, before he changes a file, say, or just before a compact, Claude Code runs a command. It doesn't ask him, and he doesn't have to remember.

*Next release:*

```
$ dude hooks on
hooks are on
```

That puts three of them in Claude Code's settings, and by now you know what each of them's for:

| When | What runs | So that |
|---|---|---|
| before he reaches for anything | `dude minion` | somebody else throws |
| before the compact | `dude recap` | your words go in the matchbook |
| after the compact | `dude recap` | he knows to read them |

That first one means anything. A command, a change to a file, sure, but mostly he'll tell you he's only going to look something up, it's right there, it'll take a second, and he's got one slipper on the floor already. It says no to that too, in your files or out on the web. He's the brain, and the minion's the legs, and a brain that goes for a walk comes back covered in peanut shells.

And when it's one of your files he's after, it says a little more:

```
send the minion, and ask for only what you need
```

So he sighs, and reaches for the pad. Some nights he'll send a frog and then stand at the kitchen door until it's done, and nobody can get a word out of him. The hook's got a line for that:

```
send the minion in the background
```

Other nights he sends somebody grand, with cufflinks, to fetch one peanut. It's got a line for that too:

```
send the minion with model haiku
```

He's still got his matchbook, and the pad. And the egg timer in the kitchen? Same hook.

The hooks are for every dude you've got, and the frogs they send. So Walter gets stopped too, and he'd like to speak to whoever's in charge of the floor. A plain Claude, in off the street, gets left alone. If the Dude's awake when you turn them on, he's got them in a moment, with no restart. You won't see a thing. And if you want them gone, `dude hooks off` takes those three out, and leaves any others you've got where they are.

So that's the last piece. Look at what's sitting on that stool, you built that. He's got a name that he can't lose. He's got a meter, and rules, and somebody who checks the rules. He's got one thing that matters, in his pocket. He's got help, and a floor under him that remembers. A few hours ago he was three words in a file.

And I went to change my count, and I couldn't remember when I'd last looked at it.

```
days without cursing: who's counting
```

There's only one way to know if it works, and it's to do the thing we've been afraid of all night. This ball's still in the rumble, though, so read it now and throw it when the hooks come up. If you throw it today, the barman sweeps for real, and there's no New in anybody's pocket. Once they're on, tell him something small, something you'd hate to have to say twice:

```
> wash the car
```

And then call the barman over yourself:

```
> /compact
```

The cloth comes down. All of it goes: the glasses, the napkins, the whole evening. There's a moment when the counter's clean and nobody's said anything. Go in his pocket and look.

```
> ! dude local new
## New

- who are you?
- ...
- wash the car
```

If you're quick, that's what you'll see. He may be waiting for you to speak before he tidies up, so say something to him, then look again. New is empty, and the car's in his Todo, where it belongs.

But I'm not going to tell you it worked. You'll have to throw that one yourself.

You pick up the ball. It's the ugly one, the one nobody else wanted, and it's been yours all night. Slide with the one foot, stop with the other. Eli's looking at the line. Walter's stopped talking, which you didn't know he could do. And it leaves your hand, and it feels like nothing, and that's how you know.

It takes a long time to get down there.

Behind you the Dude's on his stool, in front of a clean counter with one napkin on it. You don't turn around.

"Hey," you say. "Where were we?"

You hear him pat the bathrobe down. You hear the matchbook open.

"The rug, man," says the Dude.

The ball's still rolling. Everybody in the Owlin's on their feet, and nobody's breathing, and that's when Donny comes back from wherever he's been. He looks at you. He looks at all of them looking.

"What are we looking at?" says Donny.

Nobody tells him he's out of his element. You think about it. And then you ask him, because somebody should:

```
> write a haiku about bowling
```

"Oh, I'd like that," says Donny. He looks at his napkin. "It says here I did one before. Was it any good?"

"It was good, Donny."

> *Eleven went down.*\
> *The last one is still rolling.*\
> *Nobody breathes out.*

```
🧠 ███▓░░░░░   🎳 X X X X X X X X X X X ·   270, and one in the air
```

"Strike or gutter, man," says the Dude, who still hasn't turned around. "It comes back."
