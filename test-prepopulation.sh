#!/usr/bin/env bash

# Test script for prepopulation parsing logic
# This validates the parsing of menu items with prepopulation strings

echo "Testing prepopulation parsing logic..."
echo "========================================"
echo ""

# Test case 1: Menu item without prepopulation
echo "Test 1: Simple command (no prepopulation)"
choice="Edit with Emacs:emacs -nw /tmp/test.txt"
cmd_with_prepop=$(echo "$choice" | cut -d: -f2-)

if echo "$cmd_with_prepop" | grep -q '|'; then
    cmd=$(echo "$cmd_with_prepop" | cut -d'|' -f1)
    prepop=$(echo "$cmd_with_prepop" | cut -d'|' -f2-)
else
    cmd=$cmd_with_prepop
    prepop=""
fi

echo "  Input: $choice"
echo "  Command: $cmd"
echo "  Prepopulation: '$prepop'"
if [ -z "$prepop" ] && [ "$cmd" = "emacs -nw /tmp/test.txt" ]; then
    echo "  ✅ PASS"
else
    echo "  ❌ FAIL"
fi
echo ""

# Test case 2: Menu item with prepopulation
echo "Test 2: Command with prepopulation"
choice="Enhance Prompt:claude-spawn-interactive|You are a prompt enhancement agent. Read the file and improve it."
cmd_with_prepop=$(echo "$choice" | cut -d: -f2-)

if echo "$cmd_with_prepop" | grep -q '|'; then
    cmd=$(echo "$cmd_with_prepop" | cut -d'|' -f1)
    prepop=$(echo "$cmd_with_prepop" | cut -d'|' -f2-)
else
    cmd=$cmd_with_prepop
    prepop=""
fi

echo "  Input: $choice"
echo "  Command: $cmd"
echo "  Prepopulation: '$prepop'"
if [ "$cmd" = "claude-spawn-interactive" ] && [ "$prepop" = "You are a prompt enhancement agent. Read the file and improve it." ]; then
    echo "  ✅ PASS"
else
    echo "  ❌ FAIL"
fi
echo ""

# Test case 3: Menu item with pipe in prepopulation text
echo "Test 3: Prepopulation with pipe character in text"
choice="Test Option:claude-spawn-interactive|Investigate logs using: tail -f /var/log/app.log | grep ERROR"
cmd_with_prepop=$(echo "$choice" | cut -d: -f2-)

if echo "$cmd_with_prepop" | grep -q '|'; then
    cmd=$(echo "$cmd_with_prepop" | cut -d'|' -f1)
    prepop=$(echo "$cmd_with_prepop" | cut -d'|' -f2-)
else
    cmd=$cmd_with_prepop
    prepop=""
fi

echo "  Input: $choice"
echo "  Command: $cmd"
echo "  Prepopulation: '$prepop'"
if [ "$cmd" = "claude-spawn-interactive" ] && [ "$prepop" = "Investigate logs using: tail -f /var/log/app.log | grep ERROR" ]; then
    echo "  ✅ PASS"
else
    echo "  ❌ FAIL"
fi
echo ""

# Test case 4: Menu item with colon in command
echo "Test 4: Command with colon in text"
choice="URL Test:echo https://example.com:8080"
cmd_with_prepop=$(echo "$choice" | cut -d: -f2-)

if echo "$cmd_with_prepop" | grep -q '|'; then
    cmd=$(echo "$cmd_with_prepop" | cut -d'|' -f1)
    prepop=$(echo "$cmd_with_prepop" | cut -d'|' -f2-)
else
    cmd=$cmd_with_prepop
    prepop=""
fi

echo "  Input: $choice"
echo "  Command: $cmd"
echo "  Prepopulation: '$prepop'"
# Note: This will capture everything after first colon, including subsequent colons
echo "  Note: Multiple colons in command are preserved in the command field"
if [ -z "$prepop" ]; then
    echo "  ✅ PASS"
else
    echo "  ❌ FAIL"
fi
echo ""

# Test case 5: Empty prepopulation (pipe but no text after)
echo "Test 5: Command with pipe but empty prepopulation"
choice="Empty Prepop:claude-spawn-interactive|"
cmd_with_prepop=$(echo "$choice" | cut -d: -f2-)

if echo "$cmd_with_prepop" | grep -q '|'; then
    cmd=$(echo "$cmd_with_prepop" | cut -d'|' -f1)
    prepop=$(echo "$cmd_with_prepop" | cut -d'|' -f2-)
else
    cmd=$cmd_with_prepop
    prepop=""
fi

echo "  Input: $choice"
echo "  Command: $cmd"
echo "  Prepopulation: '$prepop'"
if [ "$cmd" = "claude-spawn-interactive" ] && [ -z "$prepop" ]; then
    echo "  ✅ PASS"
else
    echo "  ❌ FAIL"
fi
echo ""

echo "========================================"
echo "All tests completed!"
