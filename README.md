# numentext-todo

TODO/FIXME/BUG annotation scanner plugin for NumenText.

## Features

- Scans open files for TODO, FIXME, BUG, HACK, WONTFIX, XXX, and NOTE annotations
- Displays results in a bottom panel with file location, tag, and description
- Auto-refreshes on file save
- Supports single-line (//, #, --, ;) and block (/* */) comment styles

## Installation

Copy or symlink this directory to your NumenText plugins folder:

```bash
mkdir -p ~/.numentext/plugins
cp -r numentext-todo ~/.numentext/plugins/todo
```

Or clone directly:

```bash
git clone https://github.com/numentech-co/numentext-todo ~/.numentext/plugins/todo
```

## Usage

- **Ctrl+Shift+A** -- Toggle the annotations panel
- **Tools > Annotations** -- Open the annotations panel
- Command palette: `todo.scan`

The panel auto-refreshes when you save a file.

## License

Apache License 2.0. See LICENSE file.
