FROM node:20

RUN apt update && apt install -y less \
  fzf \
  jq

RUN npm install -g @anthropic-ai/claude-code
