#!/bin/bash

# Qwen Usage Tracker - Query DashScope API
# Usage: ./query-usage.sh [--today|--week|--month|--from YYYY-MM-DD|--to YYYY-MM-DD]

set -e

# Configuration
SETTINGS_FILE="/Users/master/.claude/qwen-usage.local.md"
DASHSCOPE_API="https://dashscope.aliyuncs.com/openapi/finance/usage"
DASHSCOPE_CONSOLE="https://bailian.console.aliyun.com/?tab=model#/model-telemetry"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Read API key from settings
read_api_key() {
    if [ -f "$SETTINGS_FILE" ]; then
        API_KEY=$(grep "apiKey:" "$SETTINGS_FILE" 2>/dev/null | awk '{print $2}' | tr -d "'" | tr -d '"')
    elif [ -f "./qwen-usage.local.md" ]; then
        API_KEY=$(grep "apiKey:" "./qwen-usage.local.md" 2>/dev/null | awk '{print $2}' | tr -d "'" | tr -d '"')
    fi

    if [ -z "$API_KEY" ]; then
        echo -e "${RED}Error: API key not found${NC}"
        echo "Please create $SETTINGS_FILE with your apiKey:"
        echo ""
        echo "---"
        echo "apiKey: sk-sp-xxxxxxxxxxxxxxxxxxxxxxxx"
        echo "---"
        exit 1
    fi
}

# Determine date range
get_date_range() {
    # Default to this month
    START_DATE=$(date +%Y-%m-01)
    END_DATE=$(date +%Y-%m-%d)

    for arg in "$@"; do
        case $arg in
            --today)
                START_DATE=$(date +%Y-%m-%d)
                END_DATE=$(date +%Y-%m-%d)
                RANGE_DESC="today"
                ;;
            --week)
                # Get Monday of this week
                if date -v-mon +%Y-%m-%d >/dev/null 2>&1; then
                    # macOS
                    START_DATE=$(date -v-mon +%Y-%m-%d)
                else
                    # Linux
                    START_DATE=$(date -d 'last monday' +%Y-%m-%d 2>/dev/null || date +%Y-%m-%d)
                fi
                END_DATE=$(date +%Y-%m-%d)
                RANGE_DESC="this week"
                ;;
            --month)
                START_DATE=$(date +%Y-%m-01)
                END_DATE=$(date +%Y-%m-%d)
                RANGE_DESC="this month"
                ;;
            --from)
                shift
                START_DATE="$1"
                RANGE_DESC="custom range"
                ;;
            --to)
                shift
                END_DATE="$1"
                ;;
        esac
    done

    if [ -z "$RANGE_DESC" ]; then
        RANGE_DESC="${START_DATE} to ${END_DATE}"
    fi
}

# Query DashScope API
query_usage() {
    echo -e "${YELLOW}Querying DashScope API...${NC}"

    RESPONSE=$(curl -s -w "\n%{http_code}" -X GET \
        "${DASHSCOPE_API}?start_date=${START_DATE}&end_date=${END_DATE}" \
        -H "Authorization: Bearer ${API_KEY}" \
        -H "Content-Type: application/json")

    # Extract HTTP status code (last line)
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')

    # Handle empty response
    if [ -z "$BODY" ] || [ "$BODY" = "null" ]; then
        echo ""
        echo -e "${BLUE}No usage data available via API${NC}"
        echo ""
        echo "The DashScope API returned an empty response. This could mean:"
        echo "  - No API calls have been made in this period"
        echo "  - The API key doesn't have access to usage data"
        echo "  - Usage data is only available via the console"
        echo ""
        echo "Please check the DashScope console for usage information:"
        echo -e "${GREEN}${DASHSCOPE_CONSOLE}${NC}"
        echo ""
        echo "Alternative: Check billing at:"
        echo -e "${GREEN}https://usercenter2.aliyun.com/expense-manage/expense-analyze${NC}"
        echo ""
        exit 0
    fi

    # Check for errors
    ERROR_CODE=$(echo "$BODY" | jq -r '.code // "Unknown"')

    if [ "$ERROR_CODE" != "Success" ]; then
        echo -e "${RED}Error: API request failed with code: ${ERROR_CODE}${NC}"
        echo "Response: $BODY"
        echo ""
        echo "If you have a valid API key but still get errors, check the console:"
        echo -e "${GREEN}${DASHSCOPE_CONSOLE}${NC}"
        exit 1
    fi

    RESPONSE_BODY="$BODY"
}

# Parse and display results
display_results() {
    # Check if jq is available
    if ! command -v jq &> /dev/null; then
        echo -e "${RED}Error: jq is required but not installed${NC}"
        exit 1
    fi

    # Skip if no response body (handled in query_usage)
    if [ -z "$RESPONSE_BODY" ]; then
        return
    fi

    # Extract usage data
    TOTAL_TOKENS=$(echo "$RESPONSE_BODY" | jq '[.data.usage[].total_tokens // 0] | add // 0')
    TOTAL_INPUT=$(echo "$RESPONSE_BODY" | jq '[.data.usage[].input_tokens // 0] | add // 0')
    TOTAL_OUTPUT=$(echo "$RESPONSE_BODY" | jq '[.data.usage[].output_tokens // 0] | add // 0')
    TOTAL_CALLS=$(echo "$RESPONSE_BODY" | jq '[.data.usage[].api_calls // 0] | add // 0')
    TOTAL_COST=$(echo "$RESPONSE_BODY" | jq '[.data.usage[].cost // 0] | add // 0')
    CURRENCY=$(echo "$RESPONSE_BODY" | jq -r '.data.usage[0].currency // "CNY"')

    # Handle null values
    TOTAL_TOKENS=${TOTAL_TOKENS:-0}
    TOTAL_INPUT=${TOTAL_INPUT:-0}
    TOTAL_OUTPUT=${TOTAL_OUTPUT:-0}
    TOTAL_CALLS=${TOTAL_CALLS:-0}
    TOTAL_COST=${TOTAL_COST:-0}

    # Display results
    echo ""
    echo -e "${GREEN}Qwen Usage Report${NC} (${RANGE_DESC})"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Total API Calls: $(printf "%'d" $TOTAL_CALLS)"
    echo "Total Tokens: $(printf "%'d" $TOTAL_TOKENS) (Input: $(printf "%'d" $TOTAL_INPUT) | Output: $(printf "%'d" $TOTAL_OUTPUT))"
    echo "Total Cost: ${CURRENCY} $(printf "%.2f" $TOTAL_COST)"
    echo ""

    # Display by model if available
    MODEL_COUNT=$(echo "$RESPONSE_BODY" | jq '.data.usage | length')
    if [ "$MODEL_COUNT" -gt 0 ]; then
        echo "By Model:"
        echo "$RESPONSE_BODY" | jq -r '.data.usage[] | "  - \(.model): \(.api_calls) calls (\(.currency) \(.cost))"'
    fi
    echo ""
}

# Main execution
main() {
    read_api_key
    get_date_range "$@"
    query_usage
    display_results
}

main "$@"
