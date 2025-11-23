defmodule PhoenixEcho.Endpoint do
  @moduledoc """
  Macro to simplify PhoenixEcho setup in your endpoint.

  ## Usage

  In your endpoint file, add:

      use PhoenixEcho.Endpoint

  This will automatically add the socket and plug for you.
  Make sure to add this BEFORE your router plug.
  """

  defmacro __using__(_opts) do
    quote do
      socket("/__phoenix_echo", PhoenixEcho.Socket,
        websocket: true,
        longpoll: false
      )

      plug(PhoenixEcho.Plug)
    end
  end
end
