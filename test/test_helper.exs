Code.require_file("support/test_endpoint.ex", __DIR__)
Code.require_file("support/channel_case.ex", __DIR__)

Application.put_env(:phoenix_echo, PhoenixEcho.TestEndpoint,
  server: false,
  secret_key_base: String.duplicate("a", 64),
  pubsub_server: PhoenixEcho.PubSub
)

# Start required applications
{:ok, _} = Application.ensure_all_started(:phoenix)

# Start PubSub for channel tests
{:ok, _} = Phoenix.PubSub.Supervisor.start_link(name: PhoenixEcho.PubSub)

# Start the test endpoint
{:ok, _} = PhoenixEcho.TestEndpoint.start_link()

ExUnit.start()
