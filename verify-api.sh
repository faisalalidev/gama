#!/bin/bash

# API Verification Script
# Tests all API endpoints to ensure they're working correctly

set -e

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Load .env to get port
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
fi

API_URL="${API_URL:-http://localhost:${PORT:-3333}}"
TEST_EMAIL="verify$(date +%s)@test.com"
TEST_PASSWORD="Verify123456!"
COOKIE_FILE="/tmp/gama_api_cookies.txt"

echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║              API Verification Test Suite                 ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "Testing API at: ${API_URL}"
echo ""

PASSED=0
FAILED=0

test_endpoint() {
    local name=$1
    local method=$2
    local endpoint=$3
    local data=$4
    local expected_code=${5:-200}
    
    echo -ne "${YELLOW}Testing ${name}...${NC} "
    
    if [ "$method" = "GET" ]; then
        RESPONSE=$(curl -s -w "\n%{http_code}" -X GET "$API_URL$endpoint" \
            -H "Cookie: $(cat $COOKIE_FILE 2>/dev/null | grep -i adonis | awk '{print $6"="$7}' | tr '\n' ';')" 2>&1)
    else
        RESPONSE=$(curl -s -w "\n%{http_code}" -X $method "$API_URL$endpoint" \
            -H "Content-Type: application/json" \
            -d "$data" \
            -c "$COOKIE_FILE" \
            -b "$COOKIE_FILE" 2>&1)
    fi
    
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')
    
    if [ "$HTTP_CODE" = "$expected_code" ] || [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ] || [ "$HTTP_CODE" = "204" ]; then
        echo -e "${GREEN}✅ PASS${NC} (HTTP $HTTP_CODE)"
        ((PASSED++))
        return 0
    else
        echo -e "${RED}❌ FAIL${NC} (HTTP $HTTP_CODE)"
        echo -e "   Response: ${BODY:0:100}..."
        ((FAILED++))
        return 1
    fi
}

# Test 1: Health/Connectivity
test_endpoint "API Connectivity" "GET" "/api/dashboard" "" "401"

# Test 2: Register User
REGISTER_DATA="{\"email\":\"$TEST_EMAIL\",\"password\":\"$TEST_PASSWORD\",\"password_confirmation\":\"$TEST_PASSWORD\",\"fullName\":\"Test User\"}"
test_endpoint "User Registration" "POST" "/api/auth/register" "$REGISTER_DATA" "201"

# Test 3: Login
LOGIN_DATA="{\"email\":\"$TEST_EMAIL\",\"password\":\"$TEST_PASSWORD\"}"
test_endpoint "User Login" "POST" "/api/auth/login" "$LOGIN_DATA" "200"

# Test 4: Get Current User (requires auth)
test_endpoint "Get Current User" "GET" "/api/auth/me" "" "200"

# Test 5: Dashboard (requires auth)
test_endpoint "Dashboard Access" "GET" "/api/dashboard" "" "200"

# Test 6: List Roles (requires auth)
test_endpoint "List Roles" "GET" "/api/roles" "" "200"

# Test 7: List Permissions (requires auth)
test_endpoint "List Permissions" "GET" "/api/permissions" "" "200"

# Test 8: Logout
test_endpoint "User Logout" "POST" "/api/auth/logout" "" "200"

# Cleanup
rm -f "$COOKIE_FILE"

# Summary
echo ""
echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                    Test Results                          ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}✅ Passed: $PASSED${NC}"
if [ $FAILED -gt 0 ]; then
    echo -e "${RED}❌ Failed: $FAILED${NC}"
else
    echo -e "${GREEN}✅ Failed: 0${NC}"
fi
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}🎉 All tests passed! API is working correctly.${NC}"
    exit 0
else
    echo -e "${RED}⚠️  Some tests failed. Please check the API logs.${NC}"
    exit 1
fi
