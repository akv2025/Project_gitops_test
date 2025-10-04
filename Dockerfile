# --- Stage 1: Build the binary ---
FROM golang:1.22.5-alpine AS builder

# Set working directory inside container
WORKDIR /app

# Copy go.mod and go.sum first (better cache for deps)
#COPY go.mod ./
#RUN go mod download

# Copy the rest of the source code
COPY . .

# Build the Go app (assuming main.go is in the root)
RUN go build -o server .

# --- Stage 2: Run the app ---
FROM alpine:latest

# Install certificates (needed for HTTPS calls)
RUN apk --no-cache add ca-certificates

WORKDIR /root/

# Copy compiled binary from builder stage
COPY --from=builder /app/server .

# Expose port (change if your app uses another one)
EXPOSE 8080

# Run the binary
CMD ["./server"]
