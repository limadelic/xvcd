# Voyage: the book

The browser test of https://xvcd.org. Kano runs it, one browser action per step. Change nothing on the site.

## Runs

Do the destinations Open to Loop one time for each run, in this order. Then do Close the browser one time.

| run | page | size |
|---|---|---|
| 1 | https://xvcd.org/ | 1440x900 |
| 2 | https://xvcd.org/ | 820x1180 |
| 3 | https://xvcd.org/ | 1180x820 |
| 4 | https://xvcd.org/matrix.html | 1440x900 |
| 5 | https://xvcd.org/matrix.html | 820x1180 |
| 6 | https://xvcd.org/matrix.html | 1180x820 |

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
```

## Destination: Open
- Use one window and one tab, at $size.
- Record the console and the failed requests from here to the end of the run.
- Open $page, remove book_theme, and load $page again.
- Check: the front cover shows, and the URL is still $page.
- Take a picture.

## Destination: Pages
- From the front cover, press ArrowRight again and again until the back cover shows. Count the spreads.
- Check on each spread: its text and pictures show, and no picture is broken. A page with an id that ends in `_blank` is empty by design, and so is an endpaper: the left page beside the title and the right page after the index.
- Check on each spread: no text or picture is cut off or goes out of its page or the screen, and the document does not scroll sideways. A `pre` that scrolls inside itself is not a bug: list it apart.
- Take a picture of one spread in a chapter.

## Destination: Index
- Click contents_button.
- Check: the drawer opens.
- Click each of the drawer_links in turn, and open the drawer again when it closes.
- Check: each link opens the chapter it names.
- Open $page#contents and click each of the contents_links in turn.
- Check: each link opens the chapter it names.

## Destination: Next and back
- Open $page#yolo.
- Press ArrowRight, then ArrowLeft.
- Check: the book goes one spread forward, then one spread back.
- Click the right half of the book, then the left half, not on a link.
- Check: the book goes one spread forward, then one spread back.

## Destination: Loop
- Open $page#cover and press ArrowLeft.
- Check: the back cover shows.
- Press ArrowRight.
- Check: the front cover shows.

## Destination: Close the browser
- Report the console errors and the failed requests of the run.
- Check: there are none.
- Close the browser that this voyage opened, and no other browser.
- Check: its window and its process are gone.

## Report

- For each run and check: pass, fail or not run. For each run: the number of spreads.
- For each fail: the URL with its hash, the size, the steps, what shows, the console text and the picture.
- The last line: the browser is closed, and how that was checked.
