# CPS review conventions

Conventions for the CPS (Configuration Persistence Service) code base. They add to `common/conventions/review.md` and win where the two disagree.

Source: the CPS team's own rules in the CPS repository: `AGENTS.md` and the playbooks in `.kiro/skills/` (`java-quality`, `test-quality`, `copyright-manager`). When those change, update this file.

## Project

- Java 21, Maven, Spring Boot. Tests are written in Groovy with Spock.

## Java code

- Simple is good, complex is bad. Do not abstract before it is needed.
- Use plain `for` loops, not streams, unless a stream is clearly better (parallel work, or a short chain of several steps).
- Use plain null checks, not `Optional` chains.
- Put the constant first in `equals()`, for example `"value".equals(input)`.
- Do not use `!` or `!=` in an `if` that has an `else`: invert the condition.
- No `else` after a `return`.
- Do not check `isEmpty()` before looping over a collection.
- Give collections and arrays their size when it is known.
- Use string concatenation instead of `String.format`.
- Do not create a constant only to avoid repeating a simple string.
- Do not shorten names; use the same name for the same thing across method calls.
- `@Service` for classes with operations, `@Component` for data-only classes.
- Never log user data, at any level. Check `toString()` of logged objects.

## Tests (Spock)

- Test classes end in `Spec`.
- Test titles are a slogan only, with no expected result in them. The first test for a method uses the plain slogan; others add `with ...` or `on ...` to say what differs.
- Happy path first, then error paths: both for the order of tests and for the rows in `where:` tables.
- The object under test is always `objectUnderTest`; the result is always `result`; mocks start with `mock`.
- Values that do not matter to the test start with `my` or `some`. When several related values interact, use short names such as `ch-1`, `ch-2`.
- Expectations go in the `then:` and `and:` blocks.
- CPS requires 100% code coverage: new code without tests is a must-fix.

## License headers

- Every file has the license header required by the CPS `copyright-manager` rules. A new file without one, or a changed file whose header was not updated as those rules say, is a must-fix.

## Commit message

- Follows the ONAP commit message guidelines: `<type>: <short description>`, subject at most 72 characters.
- Types: feat, fix, refactor, test, docs, chore, hardening.
- The footer has an `Issue-ID:` with the Jira ticket. A missing Issue-ID is a must-fix.
- The body explains why, as a short bullet list, in plain simple English (ASD-STE100).
- The body does not mention added or updated tests.
