/// Define the shared payload-exchange lifecycle state variable.
///
/// - @returns payload_exchange_state_variable the payload-exchange state module
module payload_exchange_state_variable {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload_exchange_state.* from "./../types/payload_exchange_state"

    /// Track the payload exchange lifecycle for every sender-receiver pair.
    ///
    /// - @returns Node -> (Node -> Option[PayloadExchangeState}) the exchange states indexed by sender and receiver
    var payloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])

}
