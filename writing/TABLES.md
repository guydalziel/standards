# Tables

Adapted from the USU Engineering Writing Center's tables-and-figures page for Markdown documentation. Most of
the source page covers numbered figure captions and scientific graph plotting: axis scaling, error bars,
chart-type selection. None of that applies here, since this documentation doesn't publish figures in that
sense. What carries over is the table guidance.

## Introduce a Table Before It Appears

A table needs a sentence before it that says what it shows.
[`../terraform/FILE_LAYOUT.md`](../terraform/FILE_LAYOUT.md) does this: it introduces its file-layout table
with "The Rule" and a lead-in sentence, rather than dropping the table with no context. Don't make a reader
infer the table's point from its contents alone.

## Column Headings

Keep column headings short and descriptive. Put units in parentheses in the heading rather than repeating
them in every cell. Write `Timeout (s)`, not a `300 s` / `600 s` column with no unit in the header.

## Alignment

Right-align a numeric column; left-align a text column. Markdown table syntax supports this directly:

```markdown
| Name | Count |
|---|---:|
| workers | 3 |
| controllers | 1 |
```

## Keep It Sparse

A table communicates exact values or a structured comparison. If the content is prose that happens to have
some structure, it's a list, not a table. Don't reach for a table just to add visual variety.
