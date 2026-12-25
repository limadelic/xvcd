# Video 1: the setup

`$` is the shell, `>` is Claude. Type neither. Use one terminal, from start to end.

Each step works with duder 0.2.6. Where it needs a later gem, the step says so, and with 0.2.6 you skip it.

Before you record: Claude Code is installed, logged in and up to date (`claude update`), Ruby is 3.3 or newer, git knows your name, and there's no `~/.claude/CLAUDE.md` yet.

# Intro

## The dude

Say: The gem is duder, the command is dude. You do the paperwork once.

1. The number must be 3.3 or more.

   ```
   $ ruby -v
   (see what it prints)
   ```

2. Put him in.

   ```
   $ gem install duder
   Successfully installed duder-0.2.6
   ```

## The guide

Say: `dude off` ends each night and `dude on` starts the next one. No name means the Dude. He doesn't exist yet, so don't type them now.

1. Which gem you have. It says which steps you can do.

   ```
   $ gem list duder
   duder (0.2.6)
   ```

# Chapter 1: Bootstrap

## Yolo

Say: He stops asking, so put a commit under your feet first. And not on a laptop with a customer database.

1. A folder.

   ```
   $ mkdir rug
   $ cd rug
   $ git init
   ```

2. (not in the book)

   The book asks for a project with something in it to search. These six files do for the abide question, and they come with the Mac.

   ```
   $ cp -r /usr/share/dict . && git add .
   ```

3. The commit.

   ```
   $ git commit --allow-empty -m "before the dude"
   6 files changed, 549648 insertions(+)
   ```

4. Start.

   ```
   $ dude yolo
   ```

   Claude asks if you trust this folder. Say yes. Read the disclaimer, and accept it. Then the empty agent view.

5. (not in the book)

   Press Esc. You're in the shell.

6. Extra words go along for the ride.

   ```
   $ dude yolo --model opus
   ```

   The empty agent view again.

## Agent view

Say: These are the lanes. Every row is one conversation with one Claude.

1. Type it and press Enter.

   ```
   > write a haiku about bowling
   ```

   A row appears.

2. Press Enter on the row. There's the haiku. Read it out loud.

3. Name the poet.

   ```
   > /rename donny
   ```

4. Color him.

   ```
   > /color blue
   ```

5. Press Left arrow on the empty line. The rows again.

6. Press Space on the row. It peeks.

7. (not in the book)

   Close the peek.

8. Press Ctrl+S. The rows group by folder.

9. Press `?`. It shows the keys.

## New dude

Say: Donny is a conversation. The Dude is a conversation and two small files that aren't in it.

1. Press Esc until you're in the shell.

2. Make him.

   ```
   $ dude new
   made: dude
   ```

3. See who's here.

   ```
   $ dude ls
     dude
     donny
   ```

4. Go and say hello.

   ```
   $ dude yolo
   ```

   Press Enter on the row `dude`.

5. Ask him the big one.

   ```
   > who are you?
   ```

   He says he's the Dude.

6. Press Left arrow, then Esc. You're in the shell.

7. Off and on.

   ```
   $ dude off
   off: dude
   $ dude on
   on: dude
   ```

8. Another one.

   ```
   $ dude new walter color blue
   made: walter
   ```

9. A new name, and back.

   ```
   $ dude walter mv smokey
   walter is smokey now
   $ dude smokey mv walter
   smokey is walter now
   ```

10. The end, more or less.

    ```
    $ dude rm
    removed: dude
    ```

11. Look for him.

    ```
    $ dude ls
      dude
      walter
      donny
    ```

    The row `dude` has a line through it.

12. A dash for regret.

    ```
    $ dude -rm
    back: dude
    ```

# Chapter 2: Bar

## Brain

Say: He doesn't remember anything. He rereads. The brain shows how much of the counter is taken.

1. Turn the bar on.

   ```
   $ dude bar on
   bar is on
   ```

2. Go back in.

   ```
   $ dude yolo
   ```

3. Press Enter on the row `dude`. Look along the bottom. Your blocks will differ.

   ```
   🧠 ██▓▓▓░░░░ 🌞 ████░░░░░ 🌛 ██░░░░░░░ 🐸⁸🎭²
   ```

4. (not in the book)

   Press Left arrow, then Esc. You're in the shell.

5. The same line, in the shell.

   (needs a gem later than 0.2.6)

   ```
   $ dude bar
   ```

6. Only the brain.

   (needs a gem later than 0.2.6)

   ```
   $ dude bar brain
   ```

7. Take the brain off.

   (needs a gem later than 0.2.6)

   ```
   $ dude bar brain off
   brain is off
   ```

8. Put it back.

   (needs a gem later than 0.2.6)

   ```
   $ dude bar brain on
   brain is on
   ```

## Sun and moon

Say: That's the tab. The sun is five hours, the moon is seven days, and the color is your pace.

1. (not in the book)

   ```
   $ dude yolo
   ```

   Press Enter on the row `dude`.

2. Slow down with something smaller.

   ```
   > /model
   ```

   A list opens. Pick a lighter one.

3. (not in the book)

   Press Left arrow, then Esc. You're in the shell.

4. Hide the tab.

   ```
   $ dude bar usage off
   usage is off
   ```

5. And it's back.

   ```
   $ dude bar usage on
   usage is on
   ```

## Models

Say: The number is the share of the answers, out of ten. Don't have the great actor carry the chairs.

1. (not in the book)

   ```
   $ dude yolo
   ```

   Press Enter on the row `dude`.

2. Tell him.

   ```
   > use a Haiku subagent for the small work
   ```

   He says yes, in his own words. Look at the end of the bar.

3. (not in the book)

   Press Left arrow, then Esc. You're in the shell.

4. Empty the glass.

   ```
   $ dude bar models off
   models is off
   $ dude bar off
   bar is off
   ```

5. Fill it again. Chapter 4 needs it.

   ```
   $ dude bar on
   bar is on
   $ dude bar models on
   models is on
   ```

# Chapter 3: Rules

## Global

Say: Every dude reads this board before he says hello. A shortcut is a word that means a sentence.

1. Open `~/.claude/CLAUDE.md` in your editor. Type this, with no empty line at the top, and save. The star is on line 7.

   ```
   # Core rules

   - run the tests before a commit

   # Shortcuts

   * tldr: say it again in one line
   ```

2. Print it all.

   ```
   $ dude global
   ```

3. Print the shortcuts.

   ```
   $ dude global shortcuts
   ```

4. Part of the name is enough. The same section.

   ```
   $ dude global short
   ```

5. Walk him around the block, so he reads it.

   ```
   $ dude off
   off: dude
   $ dude on
   on: dude
   ```

6. (not in the book)

   ```
   $ dude yolo
   ```

   Press Enter on the row `dude`.

7. (not in the book)

   Get a long answer.

   ```
   > explain time zones
   ```

8. Now the shortcut.

   ```
   > tldr
   ```

   One line.

## Local

Say: The board is for everybody. This one is just for him, and there's one riley.

1. You're still in his session.

   ```
   > The main thing is: find the rug. Write it in your local as the riley.
   ```

   He writes it down.

2. Check that he did.

   ```
   > ! dude local riley
   ## Riley

   - riley: find the rug
   ```

3. Fill in a bit more. (the words are not in the book)

   ```
   > The car has to come back, but it can wait. The drink is a white russian, just for you.
   ```

   He writes it down.

4. See the lot. His words for the car and the drink can differ.

   ```
   > ! dude local
   # dude

   ## Riley

   - riley: find the rug

   ## Todo

   - car: get it back

   ## Rules

   - drink: white russian
   ```

## Eli

Say: He never touches the file. He measures. When it's fine, he says nothing.

1. (not in the book)

   Press Left arrow, then Esc. You're in the shell.

2. Show him the board.

   ```
   $ dude eli global
   ~/.claude/CLAUDE.md:7 Shortcuts mark * is not -
   ```

3. In your editor, change the star on line 7 to a dash, and save.

   ```
   - tldr: say it again in one line
   ```

4. Ask him again.

   ```
   $ dude eli global
   $
   ```

# Chapter 4: Abide

## Minion

Say: The reading happens on somebody else's counter. What comes back is one line.

1. In your editor, put this on line 8, right under `tldr`, and save.

   ```
   - abide: send a minion on haiku for the legwork
   ```

2. Around the block again.

   ```
   $ dude off
   off: dude
   $ dude on
   on: dude
   ```

3. (not in the book)

   ```
   $ dude yolo
   ```

   Press Enter on the row `dude`.

4. Send him.

   ```
   > which files in here say anything about a rug? abide
   ```

   He sends somebody, and a short answer comes back: `words`, `web2` and `web2a`. He can name his own local too, because the riley has the rug in it. Look at the brain and the frog.

## Recap

Say: When the counter is full, it gets wiped. What you said goes in his pocket first, word for word.

Nothing to type. A hook runs `dude recap`, and that's next.

## Hooks

Say: A rule is a request. A hook is under the floor, and it does it every time.

With 0.2.6, skip steps 1 to 6. There are no hooks in it, so `/compact` squeezes the talk and nothing goes in his pocket.

1. (not in the book)

   Press Left arrow, then Esc. You're in the shell.

2. Turn them on.

   (needs a gem later than 0.2.6)

   ```
   $ dude hooks on
   hooks are on
   ```

   Wait half a minute. Nothing shows.

3. (not in the book)

   ```
   $ dude yolo
   ```

   Press Enter on the row `dude`.

4. Tell him something small. Let him answer.

   (needs a gem later than 0.2.6)

   ```
   > wash the car
   ```

5. Call the barman.

   (needs a gem later than 0.2.6)

   ```
   > /compact
   ```

   The conversation becomes a summary.

6. Be quick. It's all you typed to him tonight, oldest first, and the car comes last. If New is still full later, say something to him, then look again: New is empty and the car is in his Todo.

   (needs a gem later than 0.2.6)

   ```
   > ! dude local new
   ## New

   - who are you?
   - use a Haiku subagent for the small work
   - explain time zones
   - tldr
   - The main thing is: find the rug. Write it in your local as the riley.
   - The car has to come back, but it can wait. The drink is a white russian, just for you.
   - which files in here say anything about a rug? abide
   - wash the car
   ```

7. (not in the book)

   Press Left arrow. Press Enter on the row `donny`.

8. Ask Donny, because somebody should.

   ```
   > write a haiku about bowling
   ```

   A new haiku. Read it out loud.

# The way out

Say: I don't trust a place until I've seen the exit.

The book shows this one at the start, in The dude. Here it comes last, because you need him until now.

1. (not in the book)

   Press Left arrow, then Esc. You're in the shell.

2. Turn him off.

   ```
   $ dude off
   off: dude
   ```

3. Walter is still awake.

   ```
   $ dude walter off
   off: walter
   ```

4. Take the bar off. A later gem does it for you.

   ```
   $ dude bar off
   bar is off
   ```

5. Take him out. It asks about the command `dude`: answer `y`. The number is the one of your gem.

   ```
   $ gem uninstall duder
   Remove executables:
   	dude

   in addition to the gem? [Yn]  y
   Removing dude
   Successfully uninstalled duder-0.2.6
   ```

   With 0.2.6 only the command goes: the dudes and their files stay. A later gem takes his own things out too, and prints the path of the temp folder. Your settings, your rules and your conversations stay with both.
