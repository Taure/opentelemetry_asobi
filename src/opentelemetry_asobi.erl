-module(opentelemetry_asobi).
-moduledoc """
OpenTelemetry instrumentation for Asobi game backend.

Subscribes to Asobi's telemetry events and creates OpenTelemetry spans
for matches, worlds, matchmaking, sessions, WebSocket, economy, chat,
and voting operations.

## Setup

```erlang
opentelemetry_asobi:setup().
```

Or with options:

```erlang
opentelemetry_asobi:setup(#{
    span_prefix => <<"asobi">>
}).
```
""".

-export([setup/0, setup/1]).

-include_lib("opentelemetry_api/include/opentelemetry.hrl").

-define(HANDLER_ID, opentelemetry_asobi).

-doc "Set up OpenTelemetry instrumentation with default options.".
-spec setup() -> ok.
setup() ->
    setup(#{}).

-doc "Set up OpenTelemetry instrumentation with options.".
-spec setup(map()) -> ok.
setup(Opts) ->
    Events = [
        [asobi, match, started],
        [asobi, match, finished],
        [asobi, match, player_joined],
        [asobi, match, player_left],
        [asobi, world, started],
        [asobi, world, finished],
        [asobi, world, player_joined],
        [asobi, world, player_left],
        [asobi, world, phase_changed],
        [asobi, matchmaker, queued],
        [asobi, matchmaker, removed],
        [asobi, matchmaker, formed],
        [asobi, session, connected],
        [asobi, session, disconnected],
        [asobi, ws, connected],
        [asobi, ws, disconnected],
        [asobi, ws, message_in],
        [asobi, ws, message_out],
        [asobi, economy, transaction],
        [asobi, store, purchase],
        [asobi, chat, message_sent],
        [asobi, vote, started],
        [asobi, vote, cast],
        [asobi, vote, resolved]
    ],
    telemetry:attach_many(?HANDLER_ID, Events, fun handle_event/4, Opts),
    ok.

%%----------------------------------------------------------------------
%% Match events
%%----------------------------------------------------------------------

handle_event([asobi, match, started], _Measurements, Metadata, Opts) ->
    span(<<"match.start">>, Metadata, Opts, #{
        ~"asobi.match_id" => maps:get(match_id, Metadata, <<>>),
        ~"asobi.mode" => to_binary(maps:get(mode, Metadata, <<>>))
    });
handle_event([asobi, match, finished], Measurements, Metadata, Opts) ->
    span(<<"match.finish">>, Metadata, Opts, #{
        ~"asobi.match_id" => maps:get(match_id, Metadata, <<>>),
        ~"asobi.duration_ms" => maps:get(duration_ms, Measurements, 0)
    });
handle_event([asobi, match, player_joined], _Measurements, Metadata, Opts) ->
    span(<<"match.player_join">>, Metadata, Opts, #{
        ~"asobi.match_id" => maps:get(match_id, Metadata, <<>>),
        ~"asobi.player_id" => maps:get(player_id, Metadata, <<>>)
    });
handle_event([asobi, match, player_left], _Measurements, Metadata, Opts) ->
    span(<<"match.player_leave">>, Metadata, Opts, #{
        ~"asobi.match_id" => maps:get(match_id, Metadata, <<>>),
        ~"asobi.player_id" => maps:get(player_id, Metadata, <<>>)
    });
%%----------------------------------------------------------------------
%% World events
%%----------------------------------------------------------------------

handle_event([asobi, world, started], _Measurements, Metadata, Opts) ->
    span(<<"world.start">>, Metadata, Opts, #{
        ~"asobi.world_id" => maps:get(world_id, Metadata, <<>>),
        ~"asobi.mode" => to_binary(maps:get(mode, Metadata, <<>>))
    });
handle_event([asobi, world, finished], Measurements, Metadata, Opts) ->
    span(<<"world.finish">>, Metadata, Opts, #{
        ~"asobi.world_id" => maps:get(world_id, Metadata, <<>>),
        ~"asobi.duration_ms" => maps:get(duration_ms, Measurements, 0)
    });
handle_event([asobi, world, player_joined], _Measurements, Metadata, Opts) ->
    span(<<"world.player_join">>, Metadata, Opts, #{
        ~"asobi.world_id" => maps:get(world_id, Metadata, <<>>),
        ~"asobi.player_id" => maps:get(player_id, Metadata, <<>>)
    });
handle_event([asobi, world, player_left], _Measurements, Metadata, Opts) ->
    span(<<"world.player_leave">>, Metadata, Opts, #{
        ~"asobi.world_id" => maps:get(world_id, Metadata, <<>>),
        ~"asobi.player_id" => maps:get(player_id, Metadata, <<>>)
    });
handle_event([asobi, world, phase_changed], _Measurements, Metadata, Opts) ->
    span(<<"world.phase_change">>, Metadata, Opts, #{
        ~"asobi.world_id" => maps:get(world_id, Metadata, <<>>),
        ~"asobi.from_phase" => maps:get(from_phase, Metadata, <<>>),
        ~"asobi.to_phase" => maps:get(to_phase, Metadata, <<>>)
    });
%%----------------------------------------------------------------------
%% Matchmaker events
%%----------------------------------------------------------------------

handle_event([asobi, matchmaker, queued], _Measurements, Metadata, Opts) ->
    span(<<"matchmaker.queue">>, Metadata, Opts, #{
        ~"asobi.player_id" => maps:get(player_id, Metadata, <<>>),
        ~"asobi.mode" => to_binary(maps:get(mode, Metadata, <<>>))
    });
handle_event([asobi, matchmaker, removed], _Measurements, Metadata, Opts) ->
    span(<<"matchmaker.remove">>, Metadata, Opts, #{
        ~"asobi.player_id" => maps:get(player_id, Metadata, <<>>),
        ~"asobi.reason" => to_binary(maps:get(reason, Metadata, <<>>))
    });
handle_event([asobi, matchmaker, formed], Measurements, Metadata, Opts) ->
    span(<<"matchmaker.form">>, Metadata, Opts, #{
        ~"asobi.mode" => to_binary(maps:get(mode, Metadata, <<>>)),
        ~"asobi.player_count" => maps:get(player_count, Measurements, 0),
        ~"asobi.wait_ms" => maps:get(wait_ms, Measurements, 0)
    });
%%----------------------------------------------------------------------
%% Session events
%%----------------------------------------------------------------------

handle_event([asobi, session, connected], _Measurements, Metadata, Opts) ->
    span(<<"session.connect">>, Metadata, Opts, #{
        ~"asobi.player_id" => maps:get(player_id, Metadata, <<>>)
    });
handle_event([asobi, session, disconnected], Measurements, Metadata, Opts) ->
    span(<<"session.disconnect">>, Metadata, Opts, #{
        ~"asobi.player_id" => maps:get(player_id, Metadata, <<>>),
        ~"asobi.duration_ms" => maps:get(duration_ms, Measurements, 0)
    });
%%----------------------------------------------------------------------
%% WebSocket events
%%----------------------------------------------------------------------

handle_event([asobi, ws, connected], _Measurements, _Metadata, Opts) ->
    span(<<"ws.connect">>, #{}, Opts, #{});
handle_event([asobi, ws, disconnected], _Measurements, _Metadata, Opts) ->
    span(<<"ws.disconnect">>, #{}, Opts, #{});
handle_event([asobi, ws, message_in], _Measurements, Metadata, Opts) ->
    span(<<"ws.message_in">>, Metadata, Opts, #{
        ~"asobi.message_type" => maps:get(type, Metadata, <<>>)
    });
handle_event([asobi, ws, message_out], _Measurements, Metadata, Opts) ->
    span(<<"ws.message_out">>, Metadata, Opts, #{
        ~"asobi.message_type" => maps:get(type, Metadata, <<>>)
    });
%%----------------------------------------------------------------------
%% Economy events
%%----------------------------------------------------------------------

handle_event([asobi, economy, transaction], Measurements, Metadata, Opts) ->
    span(<<"economy.transaction">>, Metadata, Opts, #{
        ~"asobi.player_id" => maps:get(player_id, Metadata, <<>>),
        ~"asobi.currency" => maps:get(currency, Metadata, <<>>),
        ~"asobi.amount" => maps:get(amount, Measurements, 0),
        ~"asobi.reason" => maps:get(reason, Metadata, <<>>)
    });
handle_event([asobi, store, purchase], Measurements, Metadata, Opts) ->
    span(<<"store.purchase">>, Metadata, Opts, #{
        ~"asobi.player_id" => maps:get(player_id, Metadata, <<>>),
        ~"asobi.item_id" => maps:get(item_id, Metadata, <<>>),
        ~"asobi.cost" => maps:get(cost, Measurements, 0)
    });
%%----------------------------------------------------------------------
%% Chat events
%%----------------------------------------------------------------------

handle_event([asobi, chat, message_sent], _Measurements, Metadata, Opts) ->
    span(<<"chat.message">>, Metadata, Opts, #{
        ~"asobi.channel_id" => maps:get(channel_id, Metadata, <<>>),
        ~"asobi.sender_id" => maps:get(sender_id, Metadata, <<>>)
    });
%%----------------------------------------------------------------------
%% Vote events
%%----------------------------------------------------------------------

handle_event([asobi, vote, started], _Measurements, Metadata, Opts) ->
    span(<<"vote.start">>, Metadata, Opts, #{
        ~"asobi.vote_id" => maps:get(vote_id, Metadata, <<>>),
        ~"asobi.method" => maps:get(method, Metadata, <<>>)
    });
handle_event([asobi, vote, cast], _Measurements, Metadata, Opts) ->
    span(<<"vote.cast">>, Metadata, Opts, #{
        ~"asobi.vote_id" => maps:get(vote_id, Metadata, <<>>),
        ~"asobi.player_id" => maps:get(player_id, Metadata, <<>>)
    });
handle_event([asobi, vote, resolved], Measurements, Metadata, Opts) ->
    span(<<"vote.resolve">>, Metadata, Opts, #{
        ~"asobi.vote_id" => maps:get(vote_id, Metadata, <<>>),
        ~"asobi.duration_ms" => maps:get(duration_ms, Measurements, 0)
    });
%%----------------------------------------------------------------------
%% Catch-all
%%----------------------------------------------------------------------

handle_event(_Event, _Measurements, _Metadata, _Opts) ->
    ok.

%%----------------------------------------------------------------------
%% Internal
%%----------------------------------------------------------------------

-spec span(binary(), map(), map(), map()) -> ok.
span(Name, _Metadata, Opts, Attributes) ->
    Prefix = maps:get(span_prefix, Opts, <<"asobi">>),
    SpanName = <<Prefix/binary, ".", Name/binary>>,
    Tracer = opentelemetry:get_application_tracer(?MODULE),
    Ctx = otel_tracer:start_span(Tracer, SpanName, #{
        kind => ?SPAN_KIND_INTERNAL,
        attributes => Attributes
    }),
    otel_span:end_span(Ctx),
    ok.

-spec to_binary(term()) -> binary().
to_binary(V) when is_binary(V) -> V;
to_binary(V) when is_atom(V) -> atom_to_binary(V);
to_binary(V) ->
    Format =
        case io_lib:printable_unicode_list(V) of
            true -> ~"~ts";
            false -> ~"~tp"
        end,
    case unicode:characters_to_binary(io_lib:format(Format, [V])) of
        Bin when is_binary(Bin) -> Bin
    end.
