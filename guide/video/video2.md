# Video 2: find the rug

`$` is the shell, `>` is Claude. Type neither. Use one terminal, from start to end.

`(Claude can differ)` is above each place where he finds his own words, or his own way. If a step goes wrong, ask for the smaller step again.

The game isn't in the book. Each `dude` command works with duder 0.2.6.

# Before you record

You're at the end of the topic Hooks of video 1, before the way out. The gem is still in. The part of the hooks needs a gem later than 0.2.6, and with 0.2.6 you skipped it.

1. If you're still with Donny, press Left arrow, then Esc. You're in the shell, in the folder `rug`.

2. The number must be 3.3 or more. The tests come with Ruby.

   ```
   $ ruby -v
   (see what it prints)
   ```

3. He's here. If he's off, `dude on`.

   ```
   $ dude ls
     dude
     walter
     donny
   ```

4. The board has `tldr` and `abide`.

   ```
   $ dude global shortcuts
   ```

5. Go to him.

   ```
   $ dude yolo
   ```

   Press Enter on the row `dude`. The bar is along the bottom.

6. The riley is the rug. If there's a New with lines in it, tell him to merge it. With 0.2.6 there's no New, and the car has no wash.

   (Claude can differ)

   ```
   > ! dude local
   # dude

   ## Riley

   - riley: find the rug

   ## Todo

   - car: get it back, and wash it

   ## Rules

   - drink: white russian
   ```

7. The hooks are on, if your gem is later than 0.2.6. Without them the video still works, he just may do the work himself.

# The game

## The deal

Say: Test first, watch it fail, then the smallest code that fixes it. Tell him once, and it's in his pocket.

1. Three rules, one prompt.

   ```
   > Three rules for your local. Test: first, in rug_test.rb with minitest, one test for each line the game prints, run ruby rug.rb and compare, then stop and wait for me. Code: only when I say so, the smallest that passes, in rug.rb. Commit: one for each green step, only those two files.
   ```

   He writes them down.

2. Check that he did. If one is missing, tell him that one again.

   (Claude can differ)

   ```
   > ! dude local
   # dude

   ## Riley

   - riley: find the rug

   ## Todo

   - car: get it back, and wash it

   ## Rules

   - drink: white russian
   - test: first, in rug_test.rb with minitest, one for each line, run ruby rug.rb and compare, then stop
   - code: only on the word, the smallest that passes, in rug.rb
   - commit: one for each green step, only rug.rb and rug_test.rb
   ```

## Home

Say: You're home, and the rug is gone. That's the whole game for now, and it's enough to play.

1. The test.

   ```
   > First test: ruby rug.rb prints "Home. No rug. The floor looks cold." abide
   ```

   He sends the minion.

2. See it fail. There's no game yet. If he wrote the code too, tell him to take `rug.rb` out and stop at the test.

   (Claude can differ)

   ```
   > ! ruby rug_test.rb
   ruby: No such file or directory -- rug.rb (LoadError)
   ...
   -"Home. No rug. The floor looks cold."
   +""
   ...
   1 runs, 1 assertions, 1 failures, 0 errors, 0 skips
   ```

3. The code.

   ```
   > Now the code. Commit it as "home". abide
   ```

4. See it pass. If it's red, say `the test is still red, smaller step. abide`.

   (Claude can differ)

   ```
   > ! ruby rug_test.rb
   ...
   1 runs, 1 assertions, 0 failures, 0 errors, 0 skips
   ```

5. Play.

   ```
   > ! ruby rug.rb
   Home. No rug. The floor looks cold.
   ```

6. The commit. Your numbers will differ. If it isn't there, say `commit it as "home". abide`.

   (Claude can differ)

   ```
   > ! git log --oneline
   c57929a home
   fce2a89 before the dude
   ```

## The alley

Say: Same dance, new place. Red, green, commit.

1. The test.

   ```
   > Next test: ruby rug.rb alley prints "The alley. Walter is here, and so is the car." abide
   ```

2. Red. It thinks you're still at home. If it's green, he wrote the code too: look at the game, and go on.

   (Claude can differ)

   ```
   > ! ruby rug_test.rb
   ...
   -"The alley. Walter is here, and so is the car."
   +"Home. No rug. The floor looks cold."
   ...
   2 runs, 2 assertions, 1 failures, 0 errors, 0 skips
   ```

3. The code.

   ```
   > Now the code. Commit it as "the alley". abide
   ```

4. Green. If it's red, ask for the smaller step again.

   (Claude can differ)

   ```
   > ! ruby rug_test.rb
   ...
   2 runs, 2 assertions, 0 failures, 0 errors, 0 skips
   ```

5. Take a walk.

   ```
   > ! ruby rug.rb alley
   The alley. Walter is here, and so is the car.
   ```

6. One more line. If it isn't there, ask for the commit.

   (Claude can differ)

   ```
   > ! git log --oneline
   f7c64d6 the alley
   c57929a home
   fce2a89 before the dude
   ```

## Something shiny

Say: We're in an alley, so it should keep score, right? That's a briefcase.

1. Put it where it's safe.

   ```
   > Shiny idea: the game keeps a bowling score. Put it in your Todo, don't build it.
   ```

2. It's in there, and nobody's building it. If he starts on it, press Esc and say `Todo only`.

   (Claude can differ)

   ```
   > ! dude local
   # dude

   ## Riley

   - riley: find the rug

   ## Todo

   - car: get it back, and wash it
   - score: the game keeps a bowling score

   ## Rules

   - drink: white russian
   - test: first, in rug_test.rb with minitest, one for each line, run ruby rug.rb and compare, then stop
   - code: only on the word, the smallest that passes, in rug.rb
   - commit: one for each green step, only rug.rb and rug_test.rb
   ```

3. And the main thing hasn't moved.

   ```
   > ! dude local riley
   ## Riley

   - riley: find the rug
   ```

## The mansion

Say: Now a rule. You can't walk there, and the ride is at the alley.

1. Two tests, on foot and by car.

   ```
   > Next two tests: ruby rug.rb mansion prints "Too far to walk. The ride is at the alley." and ruby rug.rb alley mansion prints "The mansion. The rug is here. You roll it up." abide
   ```

2. Two reds. If two is too much for him, ask for the first one only.

   (Claude can differ)

   ```
   > ! ruby rug_test.rb
   ...
   4 runs, 4 assertions, 2 failures, 0 errors, 0 skips
   ```

3. The code.

   ```
   > Now the code. Commit it as "the mansion". abide
   ```

4. Green. If it's red, ask for the smaller step again.

   (Claude can differ)

   ```
   > ! ruby rug_test.rb
   ...
   4 runs, 4 assertions, 0 failures, 0 errors, 0 skips
   ```

5. On foot.

   ```
   > ! ruby rug.rb mansion
   Too far to walk. The ride is at the alley.
   ```

6. By car. There it is!

   ```
   > ! ruby rug.rb alley mansion
   The mansion. The rug is here. You roll it up.
   ```

## The rug

Say: Finding it isn't the end. It's still on somebody else's floor.

1. Two ways home, with it and without it.

   ```
   > Last two tests: ruby rug.rb alley mansion home prints "Home. The rug is down. The end." and ruby rug.rb alley home prints "Home. Nice car. Still no rug." abide
   ```

2. Two reds. If two is too much for him, ask for the first one only.

   (Claude can differ)

   ```
   > ! ruby rug_test.rb
   ...
   6 runs, 6 assertions, 2 failures, 0 errors, 0 skips
   ```

3. The code.

   ```
   > Now the code. Commit it as "the rug". abide
   ```

4. Green. If it's red, ask for the smaller step again.

   (Claude can differ)

   ```
   > ! ruby rug_test.rb
   ...
   6 runs, 6 assertions, 0 failures, 0 errors, 0 skips
   ```

5. Go home too early.

   ```
   > ! ruby rug.rb alley home
   Home. Nice car. Still no rug.
   ```

# The end

Say: Somebody wanted the rug. That was you.

1. The whole game, in one line.

   ```
   > ! ruby rug.rb alley mansion home
   Home. The rug is down. The end.
   ```

2. The whole night, one line for each step. If a step took two commits, leave it, that's how it went.

   (Claude can differ)

   ```
   > ! git log --oneline
   ca070dc the rug
   c64f653 the mansion
   f7c64d6 the alley
   c57929a home
   fce2a89 before the dude
   ```

3. The main thing is done, so it goes.

   ```
   > We found the rug. Take the riley out of your local.
   ```

4. No rug in his pocket. The score is still in Todo, where it can wait. If the riley is still there, tell him again.

   (Claude can differ)

   ```
   > ! dude local
   ```

5. One last word from him.

   (Claude can differ)

   ```
   > what did we do tonight? tldr
   ```

   One line. Read it out loud. If it's more, say `tldr` again.

6. Look along the bottom. The brain has room left, and the frog did the carrying. Your blocks will differ.

   (Claude can differ)

   ```
   🧠 ██▓▓░░░░░ 🌞 ████░░░░░ 🌛 ██░░░░░░░ 🐸⁸🎭²
   ```

7. Press Left arrow, then Esc. You're in the shell.
