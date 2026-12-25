# 2026-12-25 — App Intents that perform commands

Added the `CommandsIntents` product. `CommandIntent` started in The Stack, whose version required `CommandWithUI` and dropped the command's output.

- An intent names its command and centre. Both can be asynchronous, so an intent can wait for an application that is still starting.
- It accepts any `Command`, so an intent can run in an extension that has no interface. The product does not depend on `CommandsUI`.
- `performCommand()` returns the command's output. An intent for a command without output needs no `perform()` of its own.
- `CommandError` gains a localised message for Shortcuts and Siri.
- A command's confirmation is not presented, because it belongs to `CommandsUI`. The documentation tells an intent that needs one to call `requestConfirmation`.

`agt validate --target CommandsIntents` passes. The intents have not been run from the Shortcuts application here.
