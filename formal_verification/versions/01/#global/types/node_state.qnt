/// Define the per-peer node state type used by the batch protocol.
///
/// - @returns node_state the node state type module
module node_state {
    import message_id.* from "./message_id"
    import message.* from "./message"
    import record_state.* from "./record_state"

    /// Represent a node's synchronisation knowledge for one peer.
    ///
    /// - @returns NodeState the per-peer synchronisation state
    type NodeState = MessageId -> RecordState
}