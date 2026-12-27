# Build CommandsUI for tvOS

`CommandsUI` has not built for tvOS since 2.1.0, which added `CommandCentreDelegate`. The delegate is left out on watchOS only, and it read the key and modifiers of a shortcut. On tvOS and watchOS `CommandShortcut` is a placeholder that has neither. Action Status builds for tvOS because it uses 2.0.1.

On tvOS the delegate now makes menu items without a shortcut. Leaving the whole delegate out there would also have fixed the build, but its menus and confirmation work without a keyboard.

Nothing built the package for tvOS, although several sources had conditions for it. The manifest now declares tvOS 26, and CI has a tvOS job. The job was added by hand in the existing format, because regenerating the workflow would move it to SwiftWorkflowBuilder and change the Xcode version it asks for.

The shared `Commands` scheme, which the CI jobs for simulators use, only contained the core target. A tvOS job would have passed with `CommandsUI` broken. The scheme now builds and tests all three targets, so the iOS and watchOS jobs cover them too.
