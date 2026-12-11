package main

import (
	"context"
	"testing"

	"github.com/aws/aws-lambda-go/events"
)

func TestHandler(t *testing.T) {
	cases := []struct {
		route  string
		status int
		body   string
	}{
		{"GET /hello", 200, `{"message":"hola mundo"}`},
		{"GET /health", 200, `{"status":"ok"}`},
		{"GET /nope", 404, `{"error":"not found"}`},
	}
	for _, c := range cases {
		res, err := handler(context.Background(), events.APIGatewayV2HTTPRequest{RouteKey: c.route})
		if err != nil {
			t.Fatalf("%s: %v", c.route, err)
		}
		if res.StatusCode != c.status || res.Body != c.body {
			t.Errorf("%s: got %d %s, want %d %s", c.route, res.StatusCode, res.Body, c.status, c.body)
		}
	}
}
