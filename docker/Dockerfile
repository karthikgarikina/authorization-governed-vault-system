FROM node:18-alpine

WORKDIR /app

# Install dependencies
COPY package.json package-lock.json ./
RUN npm install

# Copy project
COPY . .

# Make entrypoint executable
RUN chmod +x docker/entrypoint.sh

CMD ["sh", "./docker/entrypoint.sh"]
