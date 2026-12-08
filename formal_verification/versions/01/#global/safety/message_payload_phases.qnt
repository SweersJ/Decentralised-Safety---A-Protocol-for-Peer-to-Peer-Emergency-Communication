/// Check that a prepared or sent message payload contains messages.
module message_payload_phases_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload.* from "./../types/payload"
    import payload_exchange_phase.* from "./../types/payload_exchange_phase"
    import payload_exchange_state.* from "./../types/payload_exchange_state"
    import guard_helpers.* from "./../helper-functions/guards"
    import getter_helpers.getPayloadExchangeStateOrIdle from "./../helper-functions/getters"

    pure def phase_requires_nonempty_message_payload(
        nodes: Set[Node],
        currentPayloadState: Node -> (Node -> Option[Payload]),
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState]),
        requiredPhase: PayloadExchangePhase
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => isPeerPair(sender, receiver)).forall(receiver => {
                val exchange = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
                exchange.phase == requiredPhase implies hasPayloadMessages(currentPayloadState, sender, receiver)
            })
        )
}
