defmodule PhoenixEcho.ChannelCase do
  @moduledoc """
  Test case for testing Phoenix channels.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      import Phoenix.ChannelTest
      import ExUnit.CaptureLog

      @endpoint PhoenixEcho.TestEndpoint
    end
  end

  setup _tags do
    :ok
  end
end
