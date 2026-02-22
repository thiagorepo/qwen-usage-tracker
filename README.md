# Qwen Usage Tracker

Track your Qwen (DashScope) API usage including tokens, costs, and API calls.

## Installation

```bash
cc --plugin-dir /Users/master/github/qwen-usage-tracker
```

## Usage

Run the command to check your usage:

```
/qwen-usage [options]
```

### Options

- `--today` - Show today's usage only
- `--week` - Show this week's usage
- `--month` - Show this month's usage (default)
- `--from YYYY-MM-DD` - Custom start date
- `--to YYYY-MM-DD` - Custom end date

## Configuration

The API key is already configured at `/Users/master/.claude/qwen-usage.local.md`

## Output

Example output when data is available:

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

## Console Access

If the API returns no data, check the DashScope console:

- **Model Telemetry**: https://bailian.console.aliyun.com/?tab=model#/model-telemetry
- **Billing**: https://usercenter2.aliyun.com/expense-manage/expense-analyze

## Requirements

- `curl` - For making HTTP requests
- `jq` - For parsing JSON responses

## API Key Management

Your API key is stored securely in `/Users/master/.claude/qwen-usage.local.md`. This file is gitignored and should not be committed.

## Troubleshooting

**No usage data available**: This could mean:
- No API calls have been made in the selected period
- The API key doesn't have access to usage data endpoints
- Usage data is only available via the console

**API key errors**: Verify your API key is valid at:
https://bailian.console.aliyun.com/?apiKey=1&tab=globalset#/efm/api_key
