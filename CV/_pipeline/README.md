# CV pipeline

`../_data/cv.yaml` and `../_data/orcid.yaml` feed `cv.qmd.pp` (Pollen, helpers in
`pollen.rkt`), which writes `cv.qmd`; Quarto renders that to `out/cv.pdf` (Typst)
and `out/cv.docx`.

Needs Racket (`brew install minimal-racket`), Quarto and just.

```bash
just setup
```

```bash
just orcid
```

```bash
just build
```

`just orcid` overwrites `orcid.yaml` from the public ORCID record (`import-orcid.rkt`);
`cv.yaml` is never touched by it.

Edit content in the YAML, layout in `cv.qmd.pp`, formatting logic in `pollen.rkt`.
`cv.qmd` is generated, so do not edit it. This folder starts with `_`, so the
website build ignores it.
