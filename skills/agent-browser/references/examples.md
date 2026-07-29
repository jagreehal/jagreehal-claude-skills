# agent-browser Examples

Common automation flows. Read when implementing login, wizards, responsive checks, or mocks.

## Form submission

```shell
agent-browser open https://example.com/form
agent-browser snapshot -i
agent-browser fill @e1 "$EMAIL"
agent-browser fill @e2 "$PASSWORD"
agent-browser click @e3
agent-browser wait --load networkidle
agent-browser snapshot -i
```

## Login with state persistence

```shell
agent-browser open https://app.example.com/login
agent-browser snapshot -i
agent-browser fill @e1 "$USERNAME"
agent-browser fill @e2 "$PASSWORD"
agent-browser click @e3
agent-browser wait --url "**/dashboard"
agent-browser state save auth.json

# Later
agent-browser state load auth.json
agent-browser open https://app.example.com/dashboard
```

## Multi-step wizard

```shell
agent-browser open https://example.com/wizard
agent-browser snapshot -i
agent-browser fill @e1 "John Doe"
agent-browser click @e2
agent-browser wait --text "Step 2"
agent-browser snapshot -i   # MUST re-snapshot after navigation
agent-browser select @e1 "Option B"
agent-browser click @e2
agent-browser wait --text "Step 3"
agent-browser snapshot -i
agent-browser check @e1
agent-browser click @e2
agent-browser wait --text "Success"
```

## Screenshot comparison

```shell
agent-browser open https://example.com
agent-browser screenshot before.png --full
# ... make changes ...
agent-browser screenshot after.png --full
```

## Responsive testing

```shell
agent-browser set device "iPhone 14"
agent-browser open https://example.com
agent-browser snapshot -i
agent-browser screenshot mobile.png --full

agent-browser set viewport 1920 1080
agent-browser reload
agent-browser snapshot -i
agent-browser screenshot desktop.png --full
```

## API mocking

```shell
agent-browser network route "**/api/users" --body '[{"id":1,"name":"Test User"}]'
agent-browser open https://example.com/dashboard
agent-browser snapshot -i

agent-browser network route "**/api/users" --abort
agent-browser reload
agent-browser wait --text "Failed to load"
```

## File upload

```shell
agent-browser open https://example.com/upload
agent-browser snapshot -i
agent-browser upload @e1 /path/to/document.pdf
agent-browser click @e2
agent-browser wait --text "Upload complete"
```
