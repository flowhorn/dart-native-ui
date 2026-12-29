# Generating the Apple SDK bindings

Use Xcode 27 and Dart 3.14 with the workspace lockfile. From the repository
root, run `dart pub get` then `python3 tool/generate_sdk.py`. Pass `AppKit` or
`UIKit` to regenerate one framework.

The script uses a temporary copy of ffigen 23. Its name allocator shares
ancestor lookups to avoid copying the full framework symbol set into every
method scope. The installed package cache stays unchanged. The final pass
normalizes Objective-C ownership for out parameters, imports Metal protocol
definitions and resolves collisions in Dart method and category names.

Generated sources are checked in so normal builds need no generator. They
are excluded from the workspace analyzer. Verify them by compiling both
imports and running the AppKit bridge test.

```sh
cd examples/native_names
dart pub get
dart compile kernel --no-link-platform -o .dart_tool/main.dill bin/main.dart
dart run bin/smoke.dart
```

The generated surface follows Objective-C umbrella headers and ffigen support.
Swift-only types and APIs, variadic methods, globals and free C functions
are outside its scope. The compiler can omit unavailable declarations and
resolve conflicts between inherited selectors. Check the target SDK and OS
when using a specific native type. Newer headers can change the emitted API.
