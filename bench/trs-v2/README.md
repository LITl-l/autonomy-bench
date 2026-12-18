# trs v2 (vendored)

A frozen copy of trs, the TRS (test requirement specification) checker, at its v2
format (`pyproject.toml` version 2.0.0): `src/` and `pyproject.toml` only; the
upstream examples and tests are not vendored.

- Source: https://github.com/LITl-l/trs
- License: MIT (see the source repository)
- Vendored revision: unknown (the copy was taken without a recorded commit id)

The T1 and T4 graders' `trs.yaml` files use the v2 format, which the maintained
trs no longer reads. This copy is used only when authoring those graders
(regenerating `generated/` and `vectors.json`) and by `tasks/T1/grader/selftest`
(`TRS_SRC`). The bench's run, grade and selftest paths do not import it.
