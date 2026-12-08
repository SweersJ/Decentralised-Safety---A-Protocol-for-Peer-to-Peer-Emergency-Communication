/// Check that acknowledgement and storage flags are set only in compatible phases.
module exchange_flag_phases_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload_exchange_phase.* from "./../types/payload_exchange_phase"
    import payload_exchange_state.* from "./../types/payload_exchange_state"
    import guard_helpers.isPeerPair from "./../helper-functions/guards"
    import getter_helpers.getPayloadExchangeStateOrIdle from "./../helper-functions/getters"

    pure def exchange_flag_has_compatible_phase(
        nodes: Set[Node],
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState]),
        flagIsSet: PayloadExchangeState => bool
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => isPeerPair(sender, receiver)).forall(receiver => {
                val exchange = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
                flagIsSet(exchange) implies exchange.phase.in(Set(MessagesReceived, AckSent, AckReceived))
            })
        )

    pure def when_ackDetermined_predicate(
        nodes: Set[Node],
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])
    ): bool =
        exchange_flag_has_compatible_phase(nodes, currentPayloadExchangeState, exchange => exchange.ackDetermined)

    pure def when_messagesStored_predicate(
        nodes: Set[Node],
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])
    ): bool =
        exchange_flag_has_compatible_phase(nodes, currentPayloadExchangeState, exchange => exchange.messagesStored)
}
