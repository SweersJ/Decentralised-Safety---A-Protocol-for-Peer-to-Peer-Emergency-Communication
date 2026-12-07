/// Check that each configured node has at most one message store.
/// A Quint map enforces this structurally because its keys are unique.
module each_node_has_at_most_one_message_store_safety {
    import message.* from "./../types/message"
    import node.* from "./../types/node"

    pure def each_node_has_at_most_one_message_store_predicate(
        nodes: Set[Node],
        currentMessageStore: Node -> Set[Message]
    ): bool =
        nodes.forall(node =>
            currentMessageStore.keys().filter(owner => owner == node).size() == 1
        )
}
