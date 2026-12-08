/// Check that every pair of distinct nodes has an exchange state.
module distinct_node_pairs_have_payload_exchange_state_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload_exchange_state.* from "./../types/payload_exchange_state"

    pure def distinct_node_pairs_have_payload_exchange_state_predicate(
        nodes: Set[Node],
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])
    ): bool =
        nodes.forall(sender => {
            val exchangesByReceiver = getOrElse(currentPayloadExchangeState, sender, Map())
            nodes.filter(receiver => receiver != sender).forall(receiver =>
                getOrElse(exchangesByReceiver, receiver, None) != None
            )
        })
}
