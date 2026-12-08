/// Check that every ordered pair of configured nodes has one state entry.
module exactly_one_state_entry_per_node_pair_safety {
    import node.* from "./../types/node"

    /// Require the sender and receiver key sets to match the configured nodes.
    pure def exactly_one_state_entry_per_node_pair(
        nodes: Set[Node],
        currentState: Node -> (Node -> a)
    ): bool = {
        val senders = currentState.keys()
        and {
            senders == nodes,
            senders.forall(sender => currentState.get(sender).keys() == nodes),
        }
    }
}
