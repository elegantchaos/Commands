# App Intents That Perform Commands

Added the `CommandsIntents` product. `CommandIntent` started in The Stack, whose version required `CommandWithUI` and dropped the command's output.

- An intent names its command and centre. Both can be asynchronous, so an intent can wait for an application that is still starting.
- It accepts any `Command`, so an intent can run in an extension that has no interface. The product does not depend on `CommandsUI`.
- `performCommand()` returns the command's output. An intent for a command without output needs no `perform()` of its own.
- `CommandError` gains a localised message for Shortcuts and Siri.
- A command's confirmation is not presented, because it belongs to `CommandsUI`. The documentation tells an intent that needs one to call `requestConfirmation`.

`agt validate --target CommandsIntents` passes. The intents have not been run from the Shortcuts application here.

## Follow-Up: Confirmation

[The review of PR 18](../Reviews/2026-12-25-pr-18.md) found that an intent performed a confirming command without asking, and that leaving this to each intent's author conflicts with the package's shared safety rules.

- `CommandConfirmation` moved from `CommandsUI` to `Commands`, with a new `CommandWithConfirmation` protocol that `CommandWithUI` includes. An intent can now see the requirement without an interface. `CommandsUI` keeps an alias for source files that import only that target; without it, two of the package's own tests stopped compiling.
- The requirement was first added to `Command` itself, with a default of no confirmation. That silently dropped a confirmation declared in a `CommandWithUI` extension in another module: the command's own module had already settled on the default. AppTemplate's Delete Item would have deleted without asking. A protocol of its own is adopted where the confirmation is declared, so the right one is used.
- A confirmation that is declared only with the interface is still unknown to a process without that code. The documentation says to declare it beside the command in that case.
- `performCommand()` asks after checking availability, and the centre checks again after the answer. The question goes through `confirm(_:)`, which asks through the system by default and which the tests replace.
- The new tests failed against the previous `performCommand()`. They do not cover the system's own prompt, which has not been seen in Shortcuts or Siri.
- `CommandsIntentsTests` joined the example's full test plan, so it now runs on iOS too.
