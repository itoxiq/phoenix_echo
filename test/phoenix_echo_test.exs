defmodule PhoenixEchoTest do
  use ExUnit.Case
  doctest PhoenixEcho

  describe "enabled?/0" do
    test "returns true by default" do
      assert PhoenixEcho.enabled?() == true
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
end
