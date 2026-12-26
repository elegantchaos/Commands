# CommandsIntents

`CommandsIntents` offers commands to Shortcuts, Siri and widgets as App Intents. It depends only on [Commands](../Commands/README.md), so an intent can run in an extension that has no interface.

## Define an intent

Adopt `CommandIntent`, and say which command to perform and where:

```swift
struct ArchiveIntent: CommandIntent {
  static let title: LocalizedStringResource = "Archive Notes"

  func command() -> ArchiveCommand<AppEngine> { ArchiveCommand() }

  func commandCentre() async throws -> AppEngine { try await runningEngine() }
}
```

An intent whose command returns nothing needs no more than that. To return the command's output, implement `perform()`:

```swift
func perform() async throws -> some IntentResult & ReturnsValue<Int> {
  .result(value: try await performCommand())
}
```

An unavailable command throws `CommandError.commandUnavailable`, which Shortcuts and Siri explain in a localized message.

## Confirmation

When the command is a `CommandWithConfirmation` and returns a confirmation, `performCommand()` asks the user before performing it, with the confirmation's own wording. The command does not run if they decline. Its availability is checked before asking and again after the answer.

The intent finds the confirmation when it runs. A command that declares it only with its `CommandWithUI` conformance is not confirmed in a process without that code, such as an extension, so adopt `CommandWithConfirmation` beside the command itself.

The question goes through `requestConfirmation`. Implement `confirm(_:)` to ask some other way, returning only if the user agrees and throwing otherwise.
