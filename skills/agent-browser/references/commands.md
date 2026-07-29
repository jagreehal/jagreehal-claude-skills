# agent-browser Command Catalog

Full CLI reference. Read when you need a specific command beyond the core workflow in SKILL.md.

## Installation

```shell
npm install -g agent-browser
agent-browser install              # Download Chromium
agent-browser install --with-deps  # Linux: install system deps
```

## Navigation

```shell
agent-browser open <url>
agent-browser back
agent-browser forward
agent-browser reload
agent-browser close
```

## Snapshot

```shell
agent-browser snapshot            # Full accessibility tree
agent-browser snapshot -i         # Interactive elements only (recommended)
agent-browser snapshot -c         # Compact
agent-browser snapshot -d 3       # Limit depth
agent-browser snapshot -s "#main" # Scope to selector
agent-browser snapshot -i --json  # Machine-readable
```

## Interactions (@refs)

```shell
agent-browser click @e1
agent-browser dblclick @e1
agent-browser fill @e2 "text"     # Clear and type
agent-browser type @e2 "text"     # Type without clearing
agent-browser press Enter
agent-browser press Control+a
agent-browser hover @e1
agent-browser check @e1
agent-browser uncheck @e1
agent-browser select @e1 "value"
agent-browser scroll down 500
agent-browser scrollintoview @e1
agent-browser drag @e1 @e2
agent-browser upload @e1 file.pdf
```

## Get information

```shell
agent-browser get text @e1
agent-browser get value @e1
agent-browser get html @e1
agent-browser get attr @e1 href
agent-browser get title
agent-browser get url
agent-browser get text @e1 --json
```

## State checking

```shell
agent-browser is visible @e1
agent-browser is enabled @e1
agent-browser is checked @e1
```

## Screenshots

```shell
agent-browser screenshot
agent-browser screenshot path.png
agent-browser screenshot --full
```

## Wait

```shell
agent-browser wait @e1
agent-browser wait 2000                 # Avoid fixed waits
agent-browser wait --text "Done"
agent-browser wait --load networkidle
```

## Semantic locators

```shell
agent-browser find role button click --name "Submit"
agent-browser find text "Sign In" click
agent-browser find label "Email" fill "user@test.com"
```

## Sessions

```shell
agent-browser --session test1 open site-a.com
agent-browser --session test2 open site-b.com
agent-browser session list
```

## State management

```shell
agent-browser state save auth.json
agent-browser state load auth.json
```

## Debugging

```shell
agent-browser open example.com --headed
agent-browser console
agent-browser errors
```

## Viewport & emulation

```shell
agent-browser set viewport 1920 1080
agent-browser set device "iPhone 14"
agent-browser set media dark
agent-browser set geo 37.7749 -122.4194
agent-browser set offline on
agent-browser set offline off
```

## Storage & cookies

```shell
agent-browser cookies
agent-browser cookies set name value
agent-browser cookies clear
agent-browser storage local
agent-browser storage local get key
agent-browser storage local set key val
agent-browser storage session
```

## Network interception

```shell
agent-browser network requests
agent-browser network route "**/api/*"
agent-browser network route "**/api/*" --abort
agent-browser network route "**/api/*" --body '{"mock":true}'
```

## Headers & auth

```shell
agent-browser open api.example.com --headers "{\"Authorization\": \"Bearer $TOKEN\"}"
agent-browser set headers '{"X-Custom": "value"}'
```

Never hardcode credentials — read `$TOKEN` / `$PASSWORD` from the environment.
