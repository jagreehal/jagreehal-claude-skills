# Writing and Examples

## Code Sample Rules

### WRONG: Incomplete

```javascript
client.send(message)
```

**Missing:** imports, initialization, error handling, output

### CORRECT: Complete

```javascript
import { Client, Message } from 'mylib';

const client = new Client({ apiKey: process.env.API_KEY });
const msg = new Message({ to: "user@example.com", body: "Hello" });

try {
  const result = await client.send(msg);
  console.log(`Sent: ${result.id}`); // Output: Sent: msg_123
} catch (error) {
  if (error instanceof RateLimitError) {
    console.log(`Rate limited. Retry after ${error.retryAfter}s`);
  }
}
```

### Code Sample Checklist

- [ ] Imports included
- [ ] Initialization shown
- [ ] Error handling included
- [ ] Output demonstrated
- [ ] Language tag on code block
- [ ] Copy-paste ready
- [ ] Tested and verified

## Writing Principles

### Sentence Level

| Principle | Bad | Good |
|-----------|-----|------|
| Strong verbs | "The error occurs when..." | "Dividing by zero raises..." |
| No "There is" | "There is a method that..." | "The validate() method..." |
| Active voice | "Staff hours are calculated by" | "The manager calculates" |
| Positive statements | "Do not close the valve" | "Leave the valve open" |

### Paragraph Level

| Principle | Requirement |
|-----------|-------------|
| Opening sentence | Front-load the point |
| 3-5 sentences | Max 7 per paragraph |
| One topic | Per paragraph |

### Document Level

| Principle | Requirement |
|-----------|-------------|
| Front-load | Critical info in first two paragraphs |
| Information-carrying headings | "Installation Guide" not "A Guide to Installation" |
| Progressive disclosure | Essential first, advanced on demand |

## Error Messages

Every error message answers:
1. **What went wrong?** (Specific)
2. **How do I fix it?** (Actionable)

**WRONG:**
```
Authentication failed
```

**CORRECT:**
```
Authentication failed. Check that your API key is valid at Settings > API Keys.
```

## Common Rationalizations

| Rationalization | Reality |
|---|---|
| "The code is self-documenting" | Code shows *what*. It can't show *why*, what alternatives were rejected, or how to recover from errors. |
| "We'll write docs when the API stabilizes" | The doc is the first test of the design. Writing it stabilizes the API faster. |
| "Nobody reads docs" | Future engineers do, agents do, and your three-months-later self does. |
| "See the source code" | If a reader has to read the source, the doc failed. Document it or don't ship it. |

## Red Flags

- "See source code" instead of actual documentation
- Placeholder examples like `{ /* config */ }` that can't be run
- Commit logs pasted in as a changelog
- Undefined jargon assuming readers share your context
- Only happy paths documented; errors ignored
- Walls of text with no headings, lists, or whitespace
- Broken links or examples that no longer compile
