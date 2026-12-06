# Writing good tests

Companion to `SKILL.md`. Read when a test is hard to write or you reach for a mock.

## Test behavior, not implementation

Assert on observable results (return values, output, state a caller can see), not on which internal functions were called.

```typescript
// Bad: tests the mock
test('retry works', async () => {
  const mock = jest.fn().mockRejectedValueOnce(new Error()).mockResolvedValueOnce('ok');
  await retryOperation(mock);
  expect(mock).toHaveBeenCalledTimes(2);
});

// Good: tests the behavior
test('retries a failing operation until it succeeds', async () => {
  let attempts = 0;
  const op = () => { if (++attempts < 3) throw new Error('fail'); return 'ok'; };
  expect(await retryOperation(op)).toBe('ok');
  expect(attempts).toBe(3);
});
```

A good test survives a refactor that keeps behavior. If renaming a private function breaks it, it tests the wrong thing.

## One behavior per test

The name says what is expected. "and" in the name means two tests.

## Mocks

- Prefer real code. Mock only what is slow, nondeterministic or external (network, clock, payment provider).
- Before mocking, ask what side effects the real method has and whether the test depends on them. If so, mock lower, at the true boundary.
- Never assert that a mock exists or was rendered; assert on what the user or caller gets.
- A mock must mirror the real interface completely. A partial mock hides breakage in code you did not mock.

## No test-only methods in production code

If a class needs `reset()` or `_forTest()` only for tests, put it in a test helper instead.

## Common failures

| Smell | Fix |
|---|---|
| Test passes the first time you run it | You tested existing behavior or nothing. Make it fail first. |
| Assertions on call counts of internals | Assert on outcomes. |
| Sleeps and fixed timeouts | Wait on a condition, or inject the clock. |
| Shared state between tests | Each test sets up and tears down its own. |
| Huge setup | The unit does too much. Simplify the design. |
| Test mirrors the implementation line by line | Rewrite from the requirement or acceptance criterion. |

## Bug-reproduction tests

Use the smallest input that triggers the bug. Name it after the symptom ("rejects empty email"), not the ticket. It must fail before the fix and pass after, unchanged.
