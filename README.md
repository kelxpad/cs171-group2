# cs171-group2

## Building the scheduler paper

Extract the whole repository and run this command from its top-level folder
with Typst installed (tested with 0.15.1).

```sh
typst compile --root project project/docs/main.typ
```

This writes `project/docs/main.pdf`. The first build may need internet access
to download Typst packages. The paper reads the Rocq sources directly, so
neither Git nor a Rocq installation is required to build it.

From `project/docs/`, the equivalent command is `typst compile --root .. main.typ`.
You can also use `just build` or `just watch` to write `build/cs140project2.pdf`.

Use `#rocq-ref("select_best")` to cite a declaration by name. For a notation,
use its quoted pattern, such as `#rocq-ref("x <$ y")`. Typst updates the filename
and line number at compile time and reports missing or ambiguous names.
