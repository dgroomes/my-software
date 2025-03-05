#!/bin/bash

if ! command -v node &> /dev/null; then
    echo "Node.js is not installed. This is unexpected."
    exit 1
fi

# Verify that we can't connect directly to anthropic.com
# Verify that we can connect to anthropic.com by way of the proxy
# Verify that we can't connect to registry.npmjs.org, even by way of the proxy
