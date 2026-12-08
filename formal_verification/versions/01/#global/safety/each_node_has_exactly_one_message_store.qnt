/// Check that every configured node has a message store.
module each_node_has_exactly_one_message_store_safety {
    import message.* from "./../types/message"
    import node.* from "./../types/node"

    /// Require the message-store keys to match the configured nodes.
    pure def each_node_has_exactly_one_message_store_predicate(
        nodes: Set[Node],
        currentMessageStore: Node -> Set[Message]
    ): bool =
        currentMessageStore.keys() == nodes
}
