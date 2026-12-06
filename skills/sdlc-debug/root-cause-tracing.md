# Root cause tracing

Companion to `SKILL.md`. Use when the error shows up deep in the stack and the origin of the bad value is unclear.

Bugs surface far from where they start. The instinct is to fix where the error appears. That is a symptom fix. Trace backward to the origin and fix there.

## Technique

1. **Observe the symptom.** Example: `git init` ran in the wrong directory.
2. **Find the immediate cause.** The code that directly does it: `execFileAsync('git', ['init'], { cwd: projectDir })`.
3. **Ask what called this**, and with what value. Walk up the chain: caller, its caller, and so on.
4. **Keep asking what value was passed.** `projectDir` was an empty string, which resolves to the current directory.
5. **Find the origin.** An empty string came from a variable read before setup finished.
6. **Fix at the source.** Then consider validation at the layers in between so the bug cannot recur silently.

Stop tracing only when you reach code that is the first to be wrong. Not when you reach code that is merely suspicious.

## When you cannot trace by reading

Add temporary instrumentation before the failing operation, not after it:

```typescript
console.error('DEBUG op:', { value, cwd: process.cwd(), stack: new Error().stack });
```

- Use `console.error` (or the logger's stderr) in tests, since regular loggers may be suppressed.
- Log the inputs, the environment and the stack at the moment of the call.
- Run once, read the trace, find the first wrong value.
- Remove the instrumentation before finishing.

## Finding which test pollutes state

When something appears during a test run and you do not know which test causes it, bisect: run the tests one by one (or in halves) and stop at the first that produces the symptom.

## Fix at the source, then defend

- Fix the origin of the bad value.
- Add a check at the boundary where bad data first enters, so a repeat fails loudly and early.
- Never fix only the place where the symptom appeared.
- Reproduce the bug as a failing test first; hand it to `sdlc-tdd`.
