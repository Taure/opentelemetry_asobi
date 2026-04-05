# opentelemetry_asobi

OpenTelemetry instrumentation for the [Asobi](https://github.com/widgrensit/asobi) game backend.

Subscribes to Asobi's telemetry events and creates OpenTelemetry spans for:
- Match lifecycle (start, finish, player join/leave)
- World server (start, finish, player join/leave, phase changes)
- Matchmaking (queue, remove, form)
- Sessions (connect, disconnect)
- WebSocket (connect, disconnect, messages in/out)
- Economy (transactions, store purchases)
- Chat (messages)
- Voting (start, cast, resolve)

## Installation

Add to your game app's `rebar.config`:

```erlang
{deps, [
    {asobi, "~> 0.20"},
    {opentelemetry_asobi, {git, "https://github.com/Taure/opentelemetry_asobi.git", {branch, "main"}}},
    {opentelemetry_nova, {git, "https://github.com/novaframework/opentelemetry_nova.git", {branch, "main"}}},
    {opentelemetry_kura, {git, "https://github.com/Taure/opentelemetry_kura.git", {branch, "main"}}},
    {opentelemetry_shigoto, {git, "https://github.com/Taure/opentelemetry_shigoto.git", {branch, "main"}}},
    {opentelemetry_exporter, "~> 1.8"}
]}.
```

## Setup

Call `setup/0` in your application's `start/2`:

```erlang
start(_StartType, _StartArgs) ->
    opentelemetry_asobi:setup(),
    opentelemetry_nova:setup(#{prometheus => #{port => 9464}}),
    opentelemetry_kura:setup(),
    opentelemetry_shigoto:setup(),
    my_sup:start_link().
```

## License

Apache-2.0
