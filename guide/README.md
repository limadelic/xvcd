# The guide

The book, in two texts, and the Ruby that builds its pages.

- `index.yml`: the parts, the chapters and the topics
- `text/`: the clear and the poignant text, each with its glossary
- `video/`: the scripts of the videos
- `docs/title.md`, `docs/theme/`: the title, the css, the js and the pictures
- `app/`: the icons for the home screen
- `book/`, `spec/`: the builder and its specs

`bundle exec rake book` writes the two pages to `site/`, and two small pages to `site/guide/` that lead there.
`bundle exec rake` runs the specs and the cops first.
