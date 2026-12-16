# Common review conventions

These apply to every team. A team's own `conventions/review.md` adds to them and wins where the two disagree.

## Correctness

- The change does what its commit message says, and nothing unrelated.
- Error cases are handled: no ignored exceptions, no silent failures.
- No obvious edge-case bugs: empty input, null or missing values, off-by-one.

## Security

- No secrets in the change: passwords, tokens, keys or internal host names.
- Do not log user data or credentials, at any log level.
- External input is validated before it is used.

## Readability

- Simple code over clever code.
- Names say what a thing is or does; no unclear abbreviations.
- No dead code, commented-out code or leftover debug output.
- Comments explain *why*, not *what*.

## Tests

- New behaviour has tests; fixed bugs have a test that would have caught them.
- Tests cover the normal case first, then the error cases.

## Commit

- One logical change per commit.
- The subject line is short and says what the change does; the body says why.
- The commit references its ticket where the team requires one.
