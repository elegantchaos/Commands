# Shared Test Gate

The history tests' hand-rolled `UndoGate` is replaced by ChaosTesting 2.0's `TestGate`, which does the same job and also releases held work when its task is cancelled, so a test time limit can end a stalled run.

- `gate.wait()` becomes `gate.pass()`, `waitUntilStarted()` becomes `arrivals()`, and `release()` becomes `open()`.
- `CommandsTests` now depends on ChaosTesting 2.0.0.
