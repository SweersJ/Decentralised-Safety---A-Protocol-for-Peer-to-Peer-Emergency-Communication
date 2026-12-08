/// Check that a pair of nodes runs at most one exchange session at a time.
module node_pairs_have_at_most_one_active_session_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import getter_helpers.* from "./../helper-functions/getters"
    import node.* from "./../types/node"
    import payload_exchange_phase.* from "./../types/payload_exchange_phase"
    import payload_exchange_state.* from "./../types/payload_exchange_state"

    pure def node_pairs_have_at_most_one_active_session_predicate(
        nodes: Set[Node],
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => receiver != sender).forall(receiver => {
                val forward = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
                val reverse = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, receiver, sender)
                forward.phase == Idle or reverse.phase == Idle
            })
        )
}
