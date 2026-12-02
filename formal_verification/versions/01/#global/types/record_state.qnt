module record_state {
    import message_id.* from "./message_id"
    import record_type.* from "./record_type"
    
    /// Associate a message identifier with its synchronisation record classification.
    ///
    /// - @returns RecordState the synchronisation record state
    type RecordState = { //TODO: add count and epoch in next version
        messageId: MessageId,
        recordType: RecordType
    }    
}