defmodule PhoenixEcho.PlugTest do
  use ExUnit.Case, async: true
  import Plug.Test
  import Plug.Conn

  alias PhoenixEcho.Plug, as: EchoPlug

  describe "call/2" do
    test "injects script into HTML responses with </head>" do
      conn =
        conn(:get, "/test")
        |> put_req_header("accept", "text/html")
        |> EchoPlug.call(EchoPlug.init(only_dev: false))
        |> send_html_response(
          200,
          "<!DOCTYPE html><html><head><title>Test</title></head><body>Hello</body></html>"
        )

      body = conn.resp_body
      assert body =~ "<script>"
      assert body =~ "PhoenixEcho"
      assert body =~ "</script>"
      # Script should be injected within the head
      assert body =~ "</head>"
    end

    test "injects script after <body> when no </head>" do
      conn =
        conn(:get, "/test")
        |> put_req_header("accept", "text/html")
        |> EchoPlug.call(EchoPlug.init(only_dev: false))
        |> send_html_response(200, "<body>No head</body>")

      body = conn.resp_body
      assert body =~ "<script>"
      assert body =~ "PhoenixEcho"
      assert body =~ "</script>"
      # Script should appear after body tag
      assert body =~ "<body><script>"
    end

    test "does not inject into non-HTML responses" do
      conn =
        conn(:get, "/test")
        |> put_req_header("accept", "application/json")
        |> EchoPlug.call(EchoPlug.init(only_dev: false))
        |> send_json_response(200, ~s({"status": "ok"}))

      body = conn.resp_body
      refute body =~ "<script>"
      refute body =~ "PhoenixEcho"
      assert body == ~s({"status": "ok"})
    end

    test "does not inject when disabled" do
      Application.put_env(:phoenix_echo, :enabled, false)

      conn =
        conn(:get, "/test")
        |> put_req_header("accept", "text/html")
        |> EchoPlug.call(EchoPlug.init(only_dev: false))
        |> send_html_response(200, "<html><head></head><body>Test</body></html>")

      body = conn.resp_body
      refute body =~ "<script>"
      refute body =~ "PhoenixEcho"

      Application.put_env(:phoenix_echo, :enabled, true)
    end

    test "respects only_dev option" do
      # Default is only_dev: true, and we're in :test env
      conn =
        conn(:get, "/test")
        |> put_req_header("accept", "text/html")
        |> EchoPlug.call(EchoPlug.init([]))
        |> send_html_response(200, "<html><head></head><body>Test</body></html>")

      body = conn.resp_body
      # Should not inject because we're not in dev
      refute body =~ "PhoenixEcho"
    end
  end

  defp send_html_response(conn, status, body) do
    conn
    |> put_resp_content_type("text/html")
    |> send_resp(status, body)
  end

  defp send_json_response(conn, status, body) do
    conn
    |> put_resp_content_type("application/json")
    |> send_resp(status, body)
  end
end
