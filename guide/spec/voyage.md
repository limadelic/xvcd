# Voyage: the book

The browser test of https://xvcd.org. A browser tester runs it, one browser action per step. Change nothing on the site.

## Runs

| run | page | size | input |
|---|---|---|---|
| 1 | https://xvcd.org/ | 1440x900 | mouse |
| 2 | https://xvcd.org/ | 820x1180 | touch |
| 3 | https://xvcd.org/ | 1180x820 | touch |
| 4 | https://xvcd.org/ | 390x844 | touch |
| 5 | https://xvcd.org/matrix.html | 1440x900 | mouse |
| 6 | https://xvcd.org/matrix.html | 820x1180 | touch |
| 7 | https://xvcd.org/matrix.html | 1180x820 | touch |
| 8 | https://xvcd.org/matrix.html | 390x844 | touch |

- Runs 1 to 4, the light book: Open, Pages, Contents, Turn, Loop, Place, Switch, Close the browser.
- Runs 5 to 8, Matrix: Open, Topics, Status bar, Terms, Place, Switch, Close the browser.
- One run at a time, headless, in one window and one tab.
- Empty paper is a point inside a page where the element is no link, no button, no picture and no code.
- A run that takes more than 10 minutes is cut in two after a destination. Each part ends with Close the browser.
- A failed check does not end the voyage: record it, take a picture, and go to the next check.
- A step that cannot run ends only its destination: its checks are "not run", with the reason.
- Close the browser always runs, also when a step fails or the voyage stops early.

## Map

```yaml
page:
  strategy: selector
  value: section.page
contents_button:
  strategy: role
  role: button
  name: Contents
drawer_links:
  strategy: selector
  value: "#drawer_panel a"
contents_links:
  strategy: selector
  value: "#contents a, #contents_2 a"
bars:
  strategy: selector
  value: "#brain_3 pre, #sun_and_moon pre, #models pre"
to_matrix:
  strategy: selector
  value: '.themes [data-pick="matrix"]'
to_light:
  strategy: selector
  value: '.themes [data-pick="classic"]'
command:
  strategy: selector
  value: "#command"
status_bar:
  strategy: selector
  value: "nav#status"
```

## Destination: Open
- Record the console and the failed requests from here to the end of the run.
- Open $page at $size, remove book_theme from the local storage, and load $page again.
- Check, light: the front cover shows, and the address ends in `#cover`.
- Check, Matrix: the start ends by itself, then the picture of the dude, the list of parts and the prompt show.
- Check: the document does not scroll sideways.
- Take a picture.

## Destination: Pages
- From the front cover, go forward again and again until the back cover shows: ArrowRight with a mouse, a swipe to the left on empty paper with touch. Count the steps.
- Check: 820x1180 and 390x844 show one page at a time; 1440x900 and 1180x820 show two pages side by side.
- Check at each step: the text and the pictures show, and no picture is broken. A page with an id that ends in `_blank` is empty by design, and so is an endpaper.
- Check at each step: no text or picture is cut off or goes out of its page or the screen, and the document does not scroll sideways.
- Check: each of the three bars shows whole, on one line.
- Take a picture at $page#the_dude_2.

## Destination: Contents
- Click contents_button.
- Check: the drawer opens.
- Click each of the drawer_links in turn, and open the drawer again when it closes.
- Check: each link opens the page with the number that stands in the link. The name of the topic is the heading of that page or, after a chapter opening, of the next page. "Cover" opens the front cover.
- Open $page#contents and click each of the contents_links in turn.
- Check: each link opens the page with the number that stands in the link. The name of the topic is the heading of that page or, after a chapter opening, of the next page. "Cover" opens the front cover.

## Destination: Turn
- Open $page#yolo. Press ArrowRight, then ArrowLeft.
- Check: the book goes one step forward, then one step back.
- Click empty paper on the right half of the book, then on the left half.
- Check: the book goes one step forward, then one step back.
- Click the ground beside the book.
- Check: nothing turns.
- Touch only: open $page#contents, and swipe 120 px to the left from the words of a link; open it again, and swipe to the right.
- Check: the book goes one step forward, then one step back, and the link does not open.
- Touch only: tap the same link.
- Check: the link opens.

## Destination: Loop
- Open $page#cover and press ArrowLeft.
- Check: the back cover shows.
- Press ArrowRight.
- Check: the front cover shows.

## Destination: Topics
- Open $page. Type `ls` in command and press Enter.
- Check: the list of files shows.
- Type `next` and press Enter, again and again, until the last topic. Count the topics.
- Check at each topic: its text and pictures show, no picture is broken, and nothing is cut off or goes out of the screen.
- Check at each topic: the end line names the next topic, and `next` opens that one.
- Type `prev` and press Enter.
- Check: the topic before the last one shows.
- Click the link in the end line of a topic.
- Check: the topic it names opens.
- Take a picture of one topic.

## Destination: Status bar
- Click `~`, `ls`, `next`, `prev` and `split` in status_bar, one at a time, and `split` one more time.
- Check: `~` shows the first screen, `ls` the list, `next` and `prev` the topic after and before, and `split` opens and closes the list at the side.
- Check: at 1440x900 and 1180x820, after each click the bar shows the name of the open topic, or `~` on the first screen.
- Check: at 820x1180 and 390x844 the bar shows its buttons only, all whole; the address and the title show the open topic.
- Click `grep`.
- Check: `grep ` stands in command, and command has the focus.

## Destination: Terms
- Open $page. Type `man brain` in command and press Enter.
- Check: the term Brain shows its whole text, above the status bar.
- Type `man dragon` in command and press Enter.
- Check: `No manual entry for dragon` shows.
- Type `ls` in command and press Enter.
- Check: the list of files shows, so the next command still works.

## Destination: Place
- Open $page#brain and load it again.
- Check: the same page or topic shows, and the address is the same.
- Go one step forward one time, then use Back of the browser one time.
- Check: Brain shows again.

## Destination: Switch
- Open $page#brain.
- Check: the title attribute of the theme button is `Matrix` in the light book, and `Classic` in Matrix.
- Click to_matrix in the light book, or to_light in Matrix.
- Check: the look changes, and Brain still shows.
- Load the page again.
- Check: the new look stays.
- Click the other theme button.
- Check: the first look is back, and Brain still shows.

## Destination: Close the browser
- Report the console errors and the failed requests of the run.
- Check: there are none.
- Close the browser that this voyage opened, and no other browser.
- Check: its window and its process are gone.

## Report

- For each run and check: pass, fail or not run. For each run: the number of steps or topics.
- For each fail: the address with its hash, the size, the steps, what shows, the console text and the picture.
- The last line: the browser is closed, and how that was checked.
