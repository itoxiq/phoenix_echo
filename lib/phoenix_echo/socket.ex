defmodule PhoenixEcho.Socket do
  @moduledoc """
  Phoenix Socket for browser logger connections.
  """

  use Phoenix.Socket

  channel("browser:*", PhoenixEcho.Channel)

  @impl true
  def connect(_params, socket, _connect_info) do
    {:ok, socket}
  end

  @impl true
  def id(_socket), do: nil
end
