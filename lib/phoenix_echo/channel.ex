defmodule PhoenixEcho.Channel do
  @moduledoc """
  Phoenix Channel for receiving browser console logs.
  """

  use Phoenix.Channel

  require Logger

  @impl true
  def join("browser:logs", _params, socket) do
    {:ok, socket}
  end

  @impl true
  def handle_in("log", payload, socket) do
    level = Map.get(payload, "level", "log")
    args = Map.get(payload, "args", [])
    metadata = Map.take(payload, ["stack", "url", "line", "column"])

    PhoenixEcho.log(level, args, metadata)

    {:noreply, socket}
  end

  @impl true
  def handle_in("error", payload, socket) do
    args = Map.get(payload, "args", [Map.get(payload, "message", "Unknown error")])
    metadata = Map.take(payload, ["stack", "url", "line", "column"])

    PhoenixEcho.log("error", args, metadata)

    {:noreply, socket}
  end
end
