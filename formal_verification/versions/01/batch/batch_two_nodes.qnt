/// Configure the batch protocol with two nodes and deterministic initial messages.
///
/// - @returns batch_two_nodes the deterministic two-node batch protocol module
module batch_two_nodes {
    // > General
    import basicSpells.* from "./../../../spells/basicSpells"
    // > Types
    import message_id.* from "./../#global/types/message_id"
    import message.* from "./../#global/types/message"
    import payload_id.* from "./../#global/types/payload_id"
    import payload.* from "./../#global/types/payload"
    import node_state.* from "./../#global/types/node_state"
    import node.* from "./../#global/types/node"
    import payload_exchange_phase.* from "./../#global/types/payload_exchange_phase"
    import payload_exchange_state.* from "./../#global/types/payload_exchange_state"
    import record_state.* from "./../#global/types/record_state"
    // > Messages
    import messages as fixtureMessages from "./../#global/messages/messages"
    // > Helper functions
    import getter_helpers.* from "./../#global/helper-functions/getters"
    // > Constant values
    import empty_node_state.* from "./../#global/constant-values/empty_node_state"
    import empty_payload_exchange_state.* from "./../#global/constant-values/empty_payload_exchange_state"
    import two_nodes.* from "./../#global/constant-values/two_nodes"

    // ------------------------------------------------------------------------------------
    // CONSTANT VALUES
    // ------------------------------------------------------------------------------------

    /// Select the messages initially stored by Alice.
    ///
    /// - @returns Set[MessageId] Alice's deterministic initial message identifiers
    pure val ALICE_MESSAGE_IDS: Set[MessageId] = Set(
        fixtureMessages::message1.messageId,
        fixtureMessages::message2.messageId
    )

    /// Select the messages initially stored by Bob.
    ///
    /// - @returns Set[MessageId] Bob's deterministic initial message identifiers
    pure val BOB_MESSAGE_IDS: Set[MessageId] = Set(
        fixtureMessages::message3.messageId
    )

    /// Assign the configured initial messages to both protocol nodes.
    ///
    /// - @returns Node -> Set[MessageId] the deterministic message identifiers indexed by node
    pure val TWO_NODE_MESSAGE_IDS: Node -> Set[MessageId] = Map(
        ALICE -> ALICE_MESSAGE_IDS,
        BOB -> BOB_MESSAGE_IDS
    )
    /// Assign distinct messages to Alice and Bob so synchronisation is required.
    ///
    /// - @returns Node -> Set[MessageId] the fixed message identifiers for the synchronisation scenario
    pure val MESSAGES_TO_SYNC_IDS: Node -> Set[MessageId] = Map(
        ALICE -> Set(fixtureMessages::message1.messageId),
        BOB -> Set(fixtureMessages::message2.messageId)
    )

    /// Assign Alice's messages as a subset of Bob's so no synchronisation delta exists.
    ///
    /// - @returns Node -> Set[MessageId] the fixed message identifiers for the already-synchronised scenario
    pure val MESSAGES_ALREADY_SYNCED_IDS: Node -> Set[MessageId] = Map(
        ALICE -> Set(fixtureMessages::message1.messageId),
        BOB -> Set(fixtureMessages::message1.messageId, fixtureMessages::message2.messageId)
    )

    // ------------------------------------------------------------------------------------
    // PROTOCOL INSTANCE
    // ------------------------------------------------------------------------------------
    //TODO: scenario 1, add scenario 2 and 3 and 4.
    import batch(
        NODES = TWO_NODES,
        RANDOM_MESSAGE_IDS = TWO_NODE_MESSAGE_IDS
    ).* from "batch"

    // ------------------------------------------------------------------------------------
    // HELPER VERIFICATION ACTIONS
    // ------------------------------------------------------------------------------------

    /// Initialise two nodes with distinct nonempty message sets that require synchronisation.
    ///
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action initWithMessagesToSyncTwoNodes() =
        initWithMessageIds(MESSAGES_TO_SYNC_IDS)

    /// Initialise two nodes such that Bob already contains Alice's selected messages.
    ///
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action initWithoutMessagesToSyncTwoNodes() =
        initWithMessageIds(MESSAGES_ALREADY_SYNCED_IDS)

    // -------------------------------------------------------------------------------------

    // SAFETY PROPOSITIONS
    // -------------------------------------------------------------------------------------

    /// Assert that the model contains exactly Alice and Bob.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val two_nodes_only =
        NODES.size() == 2

    // ------------------------------------------------------------------------------------

    // TESTS
    // ------------------------------------------------------------------------------------

    /// Deliver Alice's prepared message payload and complete its acknowledgement.
    action deliverExampleMessages =
        sendMessagesPayload(ALICE, BOB)
            .then(receiveMessagesPayload(ALICE, BOB))
            .then(storeReceivedMessages(ALICE, BOB))
            .then(determineAck(ALICE, BOB))
            .then(sendAckPayload(ALICE, BOB))
            .then(receiveAckPayload(ALICE, BOB))

    /// Check exact stores and the final idle state of the Alice-to-Bob session.
    def exampleEndsWithStores(aliceIds: Set[MessageId], bobIds: Set[MessageId]): bool =
        and {
            getMessagesMessageStore(messageStore, ALICE) == fixtureMessages::getMessages(aliceIds),
            getMessagesMessageStore(messageStore, BOB) == fixtureMessages::getMessages(bobIds),
            getPayloadExchangeStateOrIdle(payloadExchangeState, ALICE, BOB).phase == Idle,
        }

    /// CHECK: Explained in SRQ3, Version 1 Scenario Tests / Batch, example 1.
    run scenario1AliceHasMoreDisjointMessagesTest = {
        val aliceIds = ALICE_MESSAGE_IDS
        val bobIds = BOB_MESSAGE_IDS
        initWithMessageIds(Map(ALICE -> aliceIds, BOB -> bobIds))
            .then(addMessages(ALICE, BOB))
            .expect(getPayloadMessages(payloadState, ALICE, BOB) == fixtureMessages::getMessages(aliceIds))
            .then(deliverExampleMessages)
            .expect(getMessageRecordIds(nodeState, ALICE, BOB) == Set())
            .expect(getPayload(payloadState, ALICE, BOB) == None and getPayload(payloadState, BOB, ALICE) == None)
            .then(idle(ALICE, BOB))
            .expect(exampleEndsWithStores(aliceIds, bobIds.union(aliceIds)))
    }

    /// CHECK: Explained in SRQ3, Version 1 Scenario Tests / Batch, example 2.
    run scenario2BobHasMoreDisjointMessagesTest = {
        val aliceIds = Set(fixtureMessages::message1.messageId)
        val bobIds = Set(fixtureMessages::message2.messageId, fixtureMessages::message3.messageId)
        initWithMessageIds(Map(ALICE -> aliceIds, BOB -> bobIds))
            .then(addMessages(ALICE, BOB))
            .expect(getPayloadMessages(payloadState, ALICE, BOB) == fixtureMessages::getMessages(aliceIds))
            .then(deliverExampleMessages)
            .expect(getMessageRecordIds(nodeState, ALICE, BOB) == Set())
            .expect(getPayload(payloadState, ALICE, BOB) == None and getPayload(payloadState, BOB, ALICE) == None)
            .then(idle(ALICE, BOB))
            .expect(exampleEndsWithStores(aliceIds, bobIds.union(aliceIds)))
    }

    /// CHECK: Explained in SRQ3, Version 1 Scenario Tests / Batch, example 3.
    run scenario3IdenticalMessageStoresTest = {
        val aliceIds = Set(fixtureMessages::message1.messageId)
        val bobIds = Set(fixtureMessages::message1.messageId)
        initWithMessageIds(Map(ALICE -> aliceIds, BOB -> bobIds))
            .then(addMessages(ALICE, BOB))
            .expect(getPayloadMessages(payloadState, ALICE, BOB) == fixtureMessages::getMessages(aliceIds))
            .then(deliverExampleMessages)
            .expect(getMessageRecordIds(nodeState, ALICE, BOB) == Set())
            .expect(getPayload(payloadState, ALICE, BOB) == None and getPayload(payloadState, BOB, ALICE) == None)
            .then(idle(ALICE, BOB))
            .expect(exampleEndsWithStores(aliceIds, bobIds.union(aliceIds)))
    }

    /// CHECK: Explained in SRQ3, Version 1 Scenario Tests / Batch, example 4.
    run scenario4BobsStoreContainsAlicesStoreTest = {
        val aliceIds = Set(fixtureMessages::message1.messageId)
        val bobIds = Set(fixtureMessages::message1.messageId, fixtureMessages::message2.messageId)
        initWithMessageIds(Map(ALICE -> aliceIds, BOB -> bobIds))
            .then(addMessages(ALICE, BOB))
            .expect(getPayloadMessages(payloadState, ALICE, BOB) == fixtureMessages::getMessages(aliceIds))
            .then(deliverExampleMessages)
            .expect(getMessageRecordIds(nodeState, ALICE, BOB) == Set())
            .expect(getPayload(payloadState, ALICE, BOB) == None and getPayload(payloadState, BOB, ALICE) == None)
            .then(idle(ALICE, BOB))
            .expect(exampleEndsWithStores(aliceIds, bobIds.union(aliceIds)))
    }

    /// Test that a complete exchange synchronises Alice's messages to Bob.
    ///
    /// - @returns bool whether the test passes
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Scenario Tests / Batch.
    run messageStoreSyncTest =
        initWithMessagesToSyncTwoNodes
            .then(addMessages(ALICE, BOB))
            .then(sendMessagesPayload(ALICE, BOB))
            .then(receiveMessagesPayload(ALICE, BOB))
            .then(storeReceivedMessages(ALICE, BOB))
            .then(determineAck(ALICE, BOB))
            .expect(determined_ack_covers_payload)
            .expect(getPayload(payloadState, ALICE, BOB) != None and getPayload(payloadState, BOB, ALICE) != None)
            .expect(not(canAddMessages(BOB, ALICE)))
            .then(sendAckPayload(ALICE, BOB))
            .expect(determined_ack_covers_payload)
            .expect(getPayload(payloadState, ALICE, BOB) == None and getPayload(payloadState, BOB, ALICE) != None)
            .then(receiveAckPayload(ALICE, BOB))
            .expect(determined_ack_covers_payload)
            .expect(not(canAddMessages(BOB, ALICE)))
            .then(idle(ALICE, BOB))
            .expect(canAddMessages(BOB, ALICE))
            .expect(
                // After complete bidirectional message exchange, both nodes should have messages
                // This verifies that the protocol correctly syncs messages when nodes start with different sets
                and {
                    getMessagesMessageStore(messageStore, ALICE).size() > 0,
                    getMessagesMessageStore(messageStore, BOB).size() > 0,
                    getMessagesMessageStore(messageStore, ALICE).forall(m => m.in(getMessagesMessageStore(messageStore, BOB))),
                }
            )

    /// Test that adding messages remains enabled when no synchronisation delta exists.
    ///
    /// Unknown receiver knowledge permits redundant transmission, so Alice can still send
    /// messages to Bob when Bob already has all of them.
    ///
    /// - @returns bool whether the test passes
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Scenario Tests / Batch.
    run addMessagesDoesNotFailWhenNoSyncDeltaTest =
        initWithoutMessagesToSyncTwoNodes
            .then(addMessages(ALICE, BOB))

    /// Test that adding messages produces pending messages and a nonempty payload.
    ///
    /// - @returns bool whether the test passes
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Scenario Tests / Batch.
    run payloadMessagesWitnessTest =
        initWithMessagesToSyncTwoNodes
            .then(addMessages(ALICE, BOB))
            .then(sendMessagesPayload(ALICE, BOB))
            .expect(
                and {
                    can_have_pending_messages,
                    can_have_payload_messages,
                }
            )

    /// Test that sending a message payload produces an in-flight payload.
    ///
    /// - @returns bool whether the test passes
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Scenario Tests / Batch.
    run inFlightPayloadWitnessTest =
        initWithMessagesToSyncTwoNodes
            .then(addMessages(ALICE, BOB))
            .then(sendMessagesPayload(ALICE, BOB))
            .expect(can_have_in_flight_payload)

    /// Test that acknowledgement determination produces pending acknowledgements.
    ///
    /// - @returns bool whether the test passes
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Scenario Tests / Batch.
    run pendingAckWitnessTest =
        initWithMessagesToSyncTwoNodes
            .then(addMessages(ALICE, BOB))
            .then(sendMessagesPayload(ALICE, BOB))
            .then(receiveMessagesPayload(ALICE, BOB))
            .then(determineAck(ALICE, BOB))
            .expect(
                and {
                    can_have_pending_acks,
                    can_have_delivered_payload,
                }
            )

    /// Test that storing received messages preserves every message already stored.
    ///
    /// - @returns bool whether the test passes
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Scenario Tests / Batch.
    run storeReceivedMessagesPreservesExistingMessagesTest =
        initWithMessagesToSyncTwoNodes
            .then(addMessages(ALICE, BOB))
            .then(sendMessagesPayload(ALICE, BOB))
            .then(receiveMessagesPayload(ALICE, BOB))
            .then(
                {
                    val oldBobStore = getMessagesMessageStore(messageStore, BOB)
                    storeReceivedMessages(ALICE, BOB)
                        .expect(
                            oldBobStore.forall(
                                m => m.in(getMessagesMessageStore(messageStore, BOB))
                            )
                        )
                }
            )
}
