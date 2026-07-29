# Document Types

## README

**Purpose:** First impression. "What is this? Should I use it? How do I start?"

**Required sections:**
- Name and description
- Installation
- Basic usage
- License

**WRONG:**
```markdown
## Getting Started

Welcome to our project! We're excited that you're interested...
```

**CORRECT:**
```markdown
## Quick Start

Requires Node.js 18+.

npm install mylib
```

## API Reference

**Purpose:** "What can I call? What do I send? What do I get back?"

**Required for each endpoint:**
- Parameters with types
- Return type
- Error codes with causes AND solutions
- Request/response examples

**WRONG:**
```markdown
### authenticate()
Returns: True if successful
```

**CORRECT:**
```markdown
### authenticate(username, password, mfa_code?)

**Returns:** AuthToken with .token and .expires_at
**Raises:** InvalidCredentialsError, MFARequiredError

**Example:**
try:
    token = authenticate("user@example.com", "pass123")
except MFARequiredError:
    token = authenticate("user@example.com", "pass123", "123456")
```

## Tutorial

**Purpose:** Guided learning from start to finish.

**Required:**
- Numbered steps
- Each step: intro → content → verification
- Working end result
- Time estimate

## Changelog

**Purpose:** "What changed? When? Does it affect me?"

**Required:**
- Semantic versioning
- ISO dates
- Categories: Added, Changed, Fixed, Removed
- Human-written (not commit logs)
