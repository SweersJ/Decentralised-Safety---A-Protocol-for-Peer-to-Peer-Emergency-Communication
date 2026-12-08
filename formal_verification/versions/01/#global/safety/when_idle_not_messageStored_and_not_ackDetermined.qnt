/// Check that idle exchanges have both acknowledgement and storage flags cleared.
module when_idle_not_messageStored_and_not_ackDetermined_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload_exchange_phase.* from "./../types/payload_exchange_phase"
    import payload_exchange_state.* from "./../types/payload_exchange_state"
    import guard_helpers.isPeerPair from "./../helper-functions/guards"
    import getter_helpers.getPayloadExchangeStateOrIdle from "./../helper-functions/getters"

    pure def when_idle_not_messageStored_and_not_ackDetermined_predicate(
        nodes: Set[Node],
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => isPeerPair(sender, receiver)).forall(receiver => {
                val exchange = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
                exchange.phase == Idle implies (not(exchange.messagesStored) and not(exchange.ackDetermined))
            })
        )
}
