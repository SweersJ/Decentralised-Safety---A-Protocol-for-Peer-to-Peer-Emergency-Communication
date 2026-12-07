/// Check that every ordered pair of configured nodes has one state entry.
module exactly_one_state_entry_per_node_pair_safety {
    import node.* from "./../types/node"

    /// Require every configured sender and receiver key, including self-pairs.
    pure def exactly_one_state_entry_per_node_pair(
        nodes: Set[Node],
        currentState: Node -> (Node -> a)
    ): bool = {
        val configuredSenders = currentState.keys().intersect(nodes)
        and {
            configuredSenders == nodes,
            configuredSenders.forall(sender => nodes.subseteq(currentState.get(sender).keys())),
        }
    }
}
