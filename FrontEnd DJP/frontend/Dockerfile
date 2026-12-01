# Stage 1: Build aplikasi Vue/Vite dengan pnpm
FROM node:20-alpine AS build

ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"
RUN corepack enable

WORKDIR /app

COPY package.json pnpm-lock.yaml ./
RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm install --frozen-lockfile

COPY . .
RUN pnpm run build

# Stage 2: Serve static files menggunakan Nginx
FROM nginx:alpine

# Copy custom nginx config untuk SPA
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy hasil build dist ke direktori Nginx
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
