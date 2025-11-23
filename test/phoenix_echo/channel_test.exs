defmodule PhoenixEcho.ChannelTest do
  use PhoenixEcho.ChannelCase

  alias PhoenixEcho.Channel

  describe "join/3" do
    test "successfully joins browser:logs topic" do
      {:ok, _, socket} =
        socket(PhoenixEcho.Socket)
        |> subscribe_and_join(Channel, "browser:logs", %{})

      assert socket.topic == "browser:logs"
    end
  end

  describe "handle_in log event" do
    setup do
      {:ok, _, socket} =
        socket(PhoenixEcho.Socket)
        |> subscribe_and_join(Channel, "browser:logs", %{})

      {:ok, socket: socket}
    end

    test "logs console.log messages", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "log", %{
            "level" => "log",
            "args" => ["Hello", "World"]
          })

          # Give time for async processing
          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "Hello"
      assert log =~ "World"
    end

    test "logs console.info messages", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "log", %{
            "level" => "info",
            "args" => ["Info message"]
          })

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "Info message"
    end

    test "logs console.warn messages", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "log", %{
            "level" => "warn",
            "args" => ["Warning!"]
          })

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "Warning!"
    end

    test "logs console.error messages", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "log", %{
            "level" => "error",
            "args" => ["Error occurred"]
          })

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "Error occurred"
    end

    test "logs console.debug messages", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "log", %{
            "level" => "debug",
            "args" => ["Debug info"]
          })

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "Debug info"
    end

    test "logs objects as JSON", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "log", %{
            "level" => "log",
            "args" => [%{"key" => "value", "count" => 42}]
          })

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "key"
      assert log =~ "value"
    end

    test "logs arrays", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "log", %{
            "level" => "log",
            "args" => [[1, 2, 3]]
          })

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "[1,2,3]"
    end

    test "includes stacktrace when provided", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "log", %{
            "level" => "error",
            "args" => ["Error with stack"],
            "stack" => "at foo.js:10\nat bar.js:20"
          })

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "Error with stack"
      assert log =~ "at foo.js:10"
      assert log =~ "at bar.js:20"
    end

    test "handles multiple arguments", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "log", %{
            "level" => "log",
            "args" => ["Count:", 42, "Active:", true]
          })

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "Count:"
      assert log =~ "42"
      assert log =~ "Active:"
      assert log =~ "true"
    end

    test "handles null values", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "log", %{
            "level" => "log",
            "args" => ["Value:", nil]
          })

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "Value:"
      assert log =~ "null"
    end
  end

  describe "handle_in error event" do
    setup do
      {:ok, _, socket} =
        socket(PhoenixEcho.Socket)
        |> subscribe_and_join(Channel, "browser:logs", %{})

      {:ok, socket: socket}
    end

    test "logs error events", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "error", %{
            "message" => "Uncaught TypeError",
            "stack" => "TypeError: Cannot read property 'foo'\n    at bar.js:5"
          })

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "Uncaught TypeError"
    end

    test "logs error with args", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "error", %{
            "args" => ["Custom error message"]
          })

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "Custom error message"
    end

    test "defaults to 'Unknown error' when no message or args", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "error", %{})

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "Unknown error"
    end

    test "includes metadata in error logs", %{socket: socket} do
      log =
        capture_log(fn ->
          push(socket, "error", %{
            "message" => "Error",
            "url" => "http://localhost/test",
            "line" => 42,
            "column" => 10,
            "stack" => "at test.js:42:10"
          })

          Process.sleep(50)
        end)

      assert log =~ "[Browser]"
      assert log =~ "Error"
      assert log =~ "at test.js:42:10"
    end
  end
end
