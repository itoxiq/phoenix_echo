defmodule PhoenixEcho.TestEndpoint do
  use Phoenix.Endpoint, otp_app: :phoenix_echo

  socket "/__phoenix_echo", PhoenixEcho.Socket,
    websocket: true,
    longpoll: false

  plug PhoenixEcho.Plug
  plug :html_response

  defp html_response(conn, _opts) do
    case conn.path_info do
      ["test"] ->
        conn
        |> Plug.Conn.put_resp_content_type("text/html")
        |> Plug.Conn.send_resp(200, """
        <!DOCTYPE html>
        <html>
        <head><title>Test</title></head>
        <body>Hello</body>
        </html>
        """)

      ["no-head"] ->
        conn
        |> Plug.Conn.put_resp_content_type("text/html")
        |> Plug.Conn.send_resp(200, "<body>No head</body>")

      ["json"] ->
        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.send_resp(200, ~s({"status": "ok"}))

      _ ->
        conn
    end
  end
end
