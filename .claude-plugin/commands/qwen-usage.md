---
description: Query Qwen (DashScope) API usage statistics including tokens, costs, and API calls
argument-hint: [--today|--week|--month|--from YYYY-MM-DD|--to YYYY-MM-DD]
allowed-tools: Bash
---

Query Qwen (DashScope) API usage statistics and display a summary.

## Usage

```
/qwen-usage [options]
```

## Options

- `--today` - Show today's usage only
- `--week` - Show this week's usage
- `--month` - Show this month's usage (default)
- `--from YYYY-MM-DD` - Custom start date
- `--to YYYY-MM-DD` - Custom end date

## Implementation

Execute the query-usage.sh script with the provided arguments:

```bash
SCRIPT_DIR="/Users/master/github/qwen-usage-tracker"
cd "$SCRIPT_DIR" && ./query-usage.sh "$@"
```

## Requirements

- `curl` - For making HTTP requests
- `jq` - For parsing JSON responses
- API key configured in `/Users/master/.claude/qwen-usage.local.md`

## Example Output

```
Qwen Usage Report (this month)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Total API Calls: 1,234
Total Tokens: 567,890 (Input: 345,678 | Output: 222,212)
Total Cost: CNY 123.45

By Model:
  - qwen-max: 800 calls (CNY 98.50)
  - qwen-plus: 434 calls (CNY 24.95)
```
