# Stage 1: Build binary Go
FROM golang:1.26-alpine AS builder

WORKDIR /app

# Copy go.mod dan go.sum terlebih dahulu untuk cache dependencies
COPY go.mod go.sum ./
RUN go mod download

# Copy seluruh source code backend
COPY . .

# Build binary (CGO_ENABLED=0 agar static binary ringan)
RUN CGO_ENABLED=0 GOOS=linux go build -o djp-backend main.go

# Stage 2: Runtime image yang sangat ringan
FROM alpine:3.20

WORKDIR /app

# Install tzdata untuk timezone Asia/Jakarta & ca-certificates
RUN apk --no-cache add ca-certificates tzdata

# Copy binary dan folder uploads jika ada
COPY --from=builder /app/djp-backend .
RUN mkdir -p /app/uploads

EXPOSE 8088

CMD ["./djp-backend"]
