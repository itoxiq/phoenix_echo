defmodule PhoenixEchoTest do
  use ExUnit.Case
  import ExUnit.CaptureLog

  doctest PhoenixEcho

  describe "enabled?/0" do
    test "returns true by default" do
      assert PhoenixEcho.enabled?() == true
    end

    test "respects configuration" do
      Application.put_env(:phoenix_echo, :enabled, false)

      refute PhoenixEcho.enabled?()

      Application.put_env(:phoenix_echo, :enabled, true)
    end
  end

  describe "js_client/0" do
    test "returns JavaScript code as string" do
      js = PhoenixEcho.js_client()
      assert is_binary(js)
      assert String.contains?(js, "PhoenixEcho")
    end
  end

  describe "script_tag/0" do
    test "wraps JS in script tags" do
      tag = PhoenixEcho.script_tag()
      assert String.starts_with?(tag, "<script>")
      assert String.ends_with?(String.trim(tag), "</script>")
    end
  end

  describe "log/3" do
    test "logs string messages" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("info", ["Hello world"])
        end)

      assert log =~ "[Browser]"
      assert log =~ "Hello world"
    end

    test "logs multiple arguments" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("info", ["User:", "John", "Age:", 25])
        end)

      assert log =~ "[Browser]"
      assert log =~ "User:"
      assert log =~ "John"
      assert log =~ "Age:"
      assert log =~ "25"
    end

    test "logs objects as JSON" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("info", [%{"name" => "Test", "value" => 123}])
        end)

      assert log =~ "[Browser]"
      assert log =~ "name"
      assert log =~ "Test"
      assert log =~ "123"
    end

    test "logs arrays as JSON" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("info", [[1, 2, 3, 4, 5]])
        end)

      assert log =~ "[Browser]"
      assert log =~ "[1,2,3,4,5]"
    end

    test "logs boolean values" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("info", [true, false])
        end)

      assert log =~ "[Browser]"
      assert log =~ "true"
      assert log =~ "false"
    end

    test "logs nil as null" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("info", [nil])
        end)

      assert log =~ "[Browser]"
      assert log =~ "null"
    end

    test "logs numbers" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("info", [42, 3.14])
        end)

      assert log =~ "[Browser]"
      assert log =~ "42"
      assert log =~ "3.14"
    end

    test "includes stacktrace when provided" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("error", ["Error!"], %{"stack" => "at line 1\nat line 2"})
        end)

      assert log =~ "[Browser]"
      assert log =~ "Error!"
      assert log =~ "at line 1"
      assert log =~ "at line 2"
    end

    test "respects include_stacktrace config" do
      Application.put_env(:phoenix_echo, :include_stacktrace, false)

      log =
        capture_log(fn ->
          PhoenixEcho.log("error", ["Error!"], %{"stack" => "at line 1"})
        end)

      assert log =~ "Error!"
      refute log =~ "at line 1"

      Application.put_env(:phoenix_echo, :include_stacktrace, true)
    end

    test "does not log when disabled" do
      Application.put_env(:phoenix_echo, :enabled, false)

      log =
        capture_log(fn ->
          PhoenixEcho.log("info", ["Should not appear"])
        end)

      assert log == ""

      Application.put_env(:phoenix_echo, :enabled, true)
    end

    test "respects custom prefix" do
      Application.put_env(:phoenix_echo, :prefix, "[Custom]")

      log =
        capture_log(fn ->
          PhoenixEcho.log("info", ["Test"])
        end)

      assert log =~ "[Custom]"
      refute log =~ "[Browser]"

      Application.put_env(:phoenix_echo, :prefix, "[Browser]")
    end

    test "logs at error level" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("error", ["Error message"])
        end)

      assert log =~ "[error]"
      assert log =~ "Error message"
    end

    test "logs at warn level" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("warn", ["Warning message"])
        end)

      assert log =~ "[warning]"
      assert log =~ "Warning message"
    end

    test "logs at debug level" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("debug", ["Debug message"])
        end)

      assert log =~ "[debug]"
      assert log =~ "Debug message"
    end

    test "treats 'log' as info level" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("log", ["Log message"])
        end)

      assert log =~ "[info]"
      assert log =~ "Log message"
    end

    test "respects minimum log level" do
      Application.put_env(:phoenix_echo, :log_level, :warn)

      # Debug should not appear
      log =
        capture_log(fn ->
          PhoenixEcho.log("debug", ["Debug should not appear"])
        end)

      assert log == ""

      # Warn should appear
      log =
        capture_log(fn ->
          PhoenixEcho.log("warn", ["Warn should appear"])
        end)

      assert log =~ "Warn should appear"

      # Error should appear
      log =
        capture_log(fn ->
          PhoenixEcho.log("error", ["Error should appear"])
        end)

      assert log =~ "Error should appear"

      Application.put_env(:phoenix_echo, :log_level, :debug)
    end

    test "handles non-list single argument" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("info", "Single string")
        end)

      assert log =~ "[Browser]"
      assert log =~ "Single string"
    end

    test "handles nested objects" do
      log =
        capture_log(fn ->
          PhoenixEcho.log("info", [%{"outer" => %{"inner" => "value"}}])
        end)

      assert log =~ "[Browser]"
      assert log =~ "outer"
      assert log =~ "inner"
      assert log =~ "value"
    end
  end
end
