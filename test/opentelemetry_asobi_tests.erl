-module(opentelemetry_asobi_tests).
-include_lib("eunit/include/eunit.hrl").

-define(EVENT, [asobi, match, started]).

attribute_values_test_() ->
    {foreach, fun setup/0, fun cleanup/1, [
        ?_test(survives(#{match_id => ~"m1", mode => ranked})),
        ?_test(survives(#{match_id => ~"m1", mode => "ranked"})),
        ?_test(survives(#{match_id => ~"m1", mode => "ränked ✓"})),
        ?_test(survives(#{match_id => ~"m1", mode => [ranked, casual]})),
        ?_test(survives(#{match_id => ~"m1", mode => {ranked, 2}}))
    ]}.

setup() ->
    {ok, _} = application:ensure_all_started(telemetry),
    opentelemetry_asobi:setup().

cleanup(ok) ->
    telemetry:detach(opentelemetry_asobi).

survives(Metadata) ->
    ok = telemetry:execute(?EVENT, #{}, Metadata),
    ?assertMatch([_], telemetry:list_handlers(?EVENT)).
