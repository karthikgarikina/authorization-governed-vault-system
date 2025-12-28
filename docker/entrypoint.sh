#!/bin/sh

echo "Starting local Hardhat blockchain..."
npx hardhat node --hostname 0.0.0.0 &

# Give blockchain time to start
sleep 5

echo "Deploying contracts..."
npx hardhat run scripts/deploy.js --network localhost

# Keeping container running
tail -f /dev/null
