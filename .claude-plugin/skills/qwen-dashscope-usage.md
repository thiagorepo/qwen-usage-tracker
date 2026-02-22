# Qwen DashScope Usage Tracking

Expert knowledge for tracking Qwen model usage through Alibaba Cloud DashScope API.

## Triggers

Use this skill when queries involve:
- "qwen usage"
- "dashscope usage"
- "alibaba cloud api usage"
- "track qwen tokens"
- "check api quota"
- "dashscope billing"

## DashScope API Endpoints

### Usage Statistics Endpoint

**Endpoint:** `GET https://dashscope.aliyuncs.com/openapi/finance/usage`

**Headers:**
```
Authorization: Bearer YOUR_API_KEY
Content-Type: application/json
```

**Query Parameters:**
- `start_date` - Start date (YYYY-MM-DD)
- `end_date` - End date (YYYY-MM-DD)
- `metric` - Usage metric type (token_usage, api_calls)

**Example Request:**
```bash
curl -X GET "https://dashscope.aliyuncs.com/openapi/finance/usage?start_date=2026-02-01&end_date=2026-02-22" \
  -H "Authorization: Bearer sk-sp-xxx"
```

### Token Usage Endpoint

**Endpoint:** `GET https://dashscope.aliyuncs.com/api/v1/usage`

**Query Parameters:**
- `model` - Filter by model name (qwen-max, qwen-plus, etc.)
- `start_time` - Unix timestamp or ISO date
- `end_time` - Unix timestamp or ISO date

## Response Format

```json
{
  "code": "Success",
  "data": {
    "usage": [
      {
        "model": "qwen-max",
        "input_tokens": 100000,
        "output_tokens": 50000,
        "total_tokens": 150000,
        "api_calls": 500,
        "cost": 98.50,
        "currency": "CNY",
        "date": "2026-02-22"
      }
    ]
  }
}
```

## Model Names

Common Qwen models available on DashScope:
- `qwen-max` - Most capable model
- `qwen-plus` - Balanced performance/cost
- `qwen-turbo` - Fast, cost-effective
- `qwen-long-context` - Extended context window
- `qwen-vl-max` - Vision-language model
- `qwen-audio` - Audio processing

## Pricing Reference (CNY)

| Model | Input (per 1K tokens) | Output (per 1K tokens) |
|-------|----------------------|------------------------|
| qwen-max | ~0.04 | ~0.12 |
| qwen-plus | ~0.02 | ~0.06 |
| qwen-turbo | ~0.008 | ~0.02 |

*Prices are approximate and subject to change. Check official pricing.*

## Error Codes

| Code | Description |
|------|-------------|
| `Success` | Request succeeded |
| `InvalidApiKey` | API key is invalid or expired |
| `QuotaExhausted` | Free tier quota exhausted |
| `InvalidParameter` | Request parameters are invalid |
| `SystemBusy` | Service temporarily unavailable |

## Best Practices

1. **Date Ranges**: Always specify date ranges to limit response size
2. **Caching**: Cache usage data for the current session
3. **Error Handling**: Handle API errors gracefully with clear messages
4. **Rate Limiting**: Respect API rate limits (typically 10-50 requests/minute)
5. **Security**: Never expose API keys in client-side code

## Sample Usage Script

See `examples/query-usage.sh` for a working example of querying the DashScope API.
