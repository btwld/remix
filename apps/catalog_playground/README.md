# catalog_playground

Test app for `packages/remix_catalog`. Vanilla preset installed with the
Remix CLI (`theme`, `button`, `badge`, `select`), plus hand-written stories in
`lib/stories/`.

```sh
fvm flutter run -d macos     # or -d chrome
fvm flutter test
```

Links open a story with its knobs and preview settings, for example
`/button?variant=destructive&theme=light&dir=rtl`.
