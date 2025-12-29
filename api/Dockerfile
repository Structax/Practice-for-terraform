# api/Dockerfile（修正版）
FROM golang:1.25 AS build

WORKDIR /app
COPY . .
RUN go mod tidy
# ✨ ここが肝心ですわ！
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o server

FROM alpine
WORKDIR /app
RUN apk add --no-cache postgresql-client

COPY --from=build /app/server .
EXPOSE 8080

CMD ["./server"]