------------------------------ MODULE interactive_two_nodes_interactive ------------------------------

EXTENDS Integers, Sequences, FiniteSets, TLC, Apalache, Variants

VARIABLE
  (*
    @type: (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
  *)
  messageStore

VARIABLE
  (*
    @type: (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
  *)
  nodeState

VARIABLE
  (*
    @type: (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
  *)
  payloadState

VARIABLE
  (*
    @type: (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
  *)
  payloadExchangeState

CONSTANT
  (*
    @type: Set(Str);
  *)
  NODES

CONSTANT
  (*
    @type: (Str -> Set(Str));
  *)
  RANDOM_MESSAGE_IDS

(*
  @type: ((Str, Str) => Bool);
*)
isPeerPair(sender_4184, receiver_4184) == sender_4184 /= receiver_4184

(*
  @type: (((Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), Str) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
getMessagesMessageStore(currentMessageStore_1430, node_1430) ==
  currentMessageStore_1430[node_1430]

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), Str, Str) => None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }));
*)
getPayloadExchangeState(currentPayloadExchangeState_1905, sender_1905, receiver_1905) ==
  currentPayloadExchangeState_1905[sender_1905][receiver_1905]

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
Idle == Variant("Idle", [tag |-> "UNIT"])

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
*)
getPayload(currentPayloadState_1759, currentNode_1759, toNode_1759) ==
  currentPayloadState_1759[currentNode_1759][toNode_1759]

(*
  @type: ((Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })) => Set(Str));
*)
getSetMessageIds(messages_1384) ==
  { message_1382["messageId"]: message_1382 \in messages_1384 }

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
OffersAdded == Variant("OffersAdded", [tag |-> "UNIT"])

(*
  @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }), AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str })) => Set(Str));
*)
getRecordMessageIdsByType(currentNodeState_1498, recordType_1498) ==
  {
    id_1496 \in DOMAIN currentNodeState_1498:
      currentNodeState_1498[id_1496]["recordType"] = recordType_1498
  }

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), Str, Str) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
*)
getNodeState(currentNodeState_1448, sender_1448, receiver_1448) ==
  currentNodeState_1448[sender_1448][receiver_1448]

(*
  @type: (() => AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }));
*)
OfferRecord == Variant("OfferRecord", [tag |-> "UNIT"])

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
OffersSent == Variant("OffersSent", [tag |-> "UNIT"])

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
OffersReceived == Variant("OffersReceived", [tag |-> "UNIT"])

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
RequestAdded == Variant("RequestAdded", [tag |-> "UNIT"])

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
RequestSent == Variant("RequestSent", [tag |-> "UNIT"])

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
RequestReceived == Variant("RequestReceived", [tag |-> "UNIT"])

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
MessagesAdded == Variant("MessagesAdded", [tag |-> "UNIT"])

(*
  @type: (() => AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }));
*)
MessageRecord == Variant("MessageRecord", [tag |-> "UNIT"])

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
MessagesSent == Variant("MessagesSent", [tag |-> "UNIT"])

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
AckSent == Variant("AckSent", [tag |-> "UNIT"])

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })))) => Bool);
*)
nodeState_record_keys_match_message_ids_predicate(currentNodeState_5656) ==
  \A sender_5654 \in DOMAIN currentNodeState_5656:
    LET (*
      @type: (() => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
    *)
    stateByReceiver == currentNodeState_5656[sender_5654]
    IN
    \A receiver_5651 \in DOMAIN stateByReceiver:
      LET (*
        @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
      *)
      records == (stateByReceiver)[receiver_5651]
      IN
      \A messageId_5648 \in DOMAIN records:
        (records)[messageId_5648]["messageId"] = messageId_5648

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
message1 ==
  [messageId |->
      "741a51061e3b8351670ec7af7b1040710cb8adb4e34ef9528c1bc1f311cc9f75",
    groupId |-> "group-alpha",
    timestamp |-> 1751966400,
    body |-> "Need insulin at shelter A"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
message2 ==
  [messageId |->
      "12ab508965277ba7190d0833e0659ceae8a051cdedf21478cfa8eb785481e98c",
    groupId |-> "group-alpha",
    timestamp |-> 1751966400,
    body |-> "Offer: 2L water near station"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
message3 ==
  [messageId |->
      "4183701dda5d89fde3f72fea64dae70a78000b56e6f1c31c45cea54dd93208f1",
    groupId |-> "group-bravo",
    timestamp |-> 1751966400,
    body |-> "Request: flashlight batteries"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
message4 ==
  [messageId |->
      "f576172d148bd27bc56a66d62d5d6222914be28552da8ceba08727c25524ee9e",
    groupId |-> "group-charlie",
    timestamp |-> 1751966400,
    body |-> "Road blocked at bridge"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
message5 ==
  [messageId |->
      "2700c2ae2062a6b61de69659da7cb274c61237d2bca13ab2c9d732835ba71541",
    groupId |-> "group-charlie",
    timestamp |-> 1751966400,
    body |-> "Medic available at checkpoint"]

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
MessagesReceived == Variant("MessagesReceived", [tag |-> "UNIT"])

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
AckReceived == Variant("AckReceived", [tag |-> "UNIT"])

(*
  @type: ((a) => None({ tag: Str }) | Some(a));
*)
Some(__SomeParam_620) == Variant("Some", __SomeParam_620)

(*
  @type: (((b -> c), b) => Bool);
*)
interactive_init_helpers_has(interactive_init_helpers_m_718, interactive_init_helpers_key_718) ==
  interactive_init_helpers_key_718 \in DOMAIN interactive_init_helpers_m_718

(*
  @type: (() => AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }));
*)
RequestRecord == Variant("RequestRecord", [tag |-> "UNIT"])

(*
  @type: (() => None({ tag: Str }) | Some(d));
*)
None == Variant("None", [tag |-> "UNIT"])

(*
  @type: (((f -> e), f) => Bool);
*)
has(m_718, key_718) == key_718 \in DOMAIN m_718

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
EMPTY_MESSAGE ==
  [messageId |-> "", groupId |-> "", timestamp |-> 0, body |-> ""]

(*
  @type: ((Set(j), j) => Set(j));
*)
setRemove(s_692, elem_692) == s_692 \ {elem_692}

(*
  @type: ((Set(Str), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }))) => Bool);
*)
each_node_has_exactly_one_message_store_predicate(nodes_5612, currentMessageStore_5612) ==
  DOMAIN currentMessageStore_5612 = nodes_5612

(*
  @type: ((Set(Str), (Str -> (Str -> n))) => Bool);
*)
exactly_one_state_entry_per_node_pair(nodes_5594, currentState_5594) ==
  LET (*@type: (() => Set(Str)); *) senders == DOMAIN currentState_5594 IN
  senders = nodes_5594
    /\ (\A sender_5590 \in senders:
      DOMAIN (currentState_5594[sender_5590]) = nodes_5594)

(*
  @type: ((Set(Str), (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })))) => Bool);
*)
self_nodeState_is_always_empty_predicate(nodes_5963, currentNodeState_5963) ==
  \A n_5961 \in nodes_5963:
    LET (*
      @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
    *)
    selfState == currentNodeState_5963[n_5961][n_5961]
    IN
    Cardinality((DOMAIN selfState)) = 0

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
interactive_init_helpers_message1 ==
  [messageId |->
      "741a51061e3b8351670ec7af7b1040710cb8adb4e34ef9528c1bc1f311cc9f75",
    groupId |-> "group-alpha",
    timestamp |-> 1751966400,
    body |-> "Need insulin at shelter A"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
interactive_init_helpers_message2 ==
  [messageId |->
      "12ab508965277ba7190d0833e0659ceae8a051cdedf21478cfa8eb785481e98c",
    groupId |-> "group-alpha",
    timestamp |-> 1751966400,
    body |-> "Offer: 2L water near station"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
interactive_init_helpers_message3 ==
  [messageId |->
      "4183701dda5d89fde3f72fea64dae70a78000b56e6f1c31c45cea54dd93208f1",
    groupId |-> "group-bravo",
    timestamp |-> 1751966400,
    body |-> "Request: flashlight batteries"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
interactive_init_helpers_message4 ==
  [messageId |->
      "f576172d148bd27bc56a66d62d5d6222914be28552da8ceba08727c25524ee9e",
    groupId |-> "group-charlie",
    timestamp |-> 1751966400,
    body |-> "Road blocked at bridge"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
interactive_init_helpers_message5 ==
  [messageId |->
      "2700c2ae2062a6b61de69659da7cb274c61237d2bca13ab2c9d732835ba71541",
    groupId |-> "group-charlie",
    timestamp |-> 1751966400,
    body |-> "Medic available at checkpoint"]

(*
  @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
*)
interactive_init_helpers_EMPTY_NODE_STATE == SetAsFun({})

(*
  @type: (() => None({ tag: Str }) | Some(q));
*)
interactive_init_helpers_None == Variant("None", [tag |-> "UNIT"])

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
interactive_init_helpers_EMPTY_MESSAGE ==
  [messageId |-> "", groupId |-> "", timestamp |-> 0, body |-> ""]

(*
  @type: ((s) => None({ tag: Str }) | Some(s));
*)
interactive_init_helpers_Some(interactive_init_helpers___SomeParam_620) ==
  Variant("Some", interactive_init_helpers___SomeParam_620)

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
interactive_init_helpers_Idle == Variant("Idle", [tag |-> "UNIT"])

(*
  @type: (((v -> w), Set(v)) => (v -> w));
*)
mapRemoveAll(m_780, ks_780) ==
  [ k_778 \in DOMAIN m_780 \ ks_780 |-> m_780[k_778] ]

(*
  @type: ((Bool, Bool, Bool) => Bool);
*)
payload_message_invariant_predicate(payloadMessagesArePendingOrKnown_5123, payloadMessagesBelongToSender_5123,
pendingMessagesBelongToSender_5123) ==
  payloadMessagesArePendingOrKnown_5123
    /\ payloadMessagesBelongToSender_5123
    /\ pendingMessagesBelongToSender_5123

(*
  @type: (((Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), Str) => Bool);
*)
hasMessagesInMessageStore(currentMessageStore_4328, node_4328) ==
  Cardinality((getMessagesMessageStore(currentMessageStore_4328, node_4328)))
    > 0

(*
  @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
*)
EMPTY_PAYLOAD_EXCHANGE_STATE ==
  [phase |-> Idle, messagesStored |-> FALSE, ackDetermined |-> FALSE]

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Set(Str));
*)
getPayloadOffers(currentPayloadState_1852, sender_1852, receiver_1852) ==
  CASE VariantTag((getPayload(currentPayloadState_1852, sender_1852, receiver_1852)))
      = "Some"
      -> LET (*
        @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Set(Str));
      *)
      __QUINT_LAMBDA2(payload_1847) == payload_1847["offers"]
      IN
      __QUINT_LAMBDA2(VariantGetUnsafe("Some", (getPayload(currentPayloadState_1852,
      sender_1852, receiver_1852))))
    [] VariantTag((getPayload(currentPayloadState_1852, sender_1852, receiver_1852)))
      = "None"
      -> LET (*
        @type: (({ tag: Str }) => Set(Str));
      *)
      __QUINT_LAMBDA3(id__1850) == {}
      IN
      __QUINT_LAMBDA3(VariantGetUnsafe("None", (getPayload(currentPayloadState_1852,
      sender_1852, receiver_1852))))

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), Str, Str, AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str })) => Set(Str));
*)
getPeerRecordIdsByType(currentNodeState_1520, sender_1520, receiver_1520, recordType_1520) ==
  getRecordMessageIdsByType((getNodeState(currentNodeState_1520, sender_1520, receiver_1520)),
  recordType_1520)

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Set(Str));
*)
getPayloadRequests(currentPayloadState_1883, sender_1883, receiver_1883) ==
  CASE VariantTag((getPayload(currentPayloadState_1883, sender_1883, receiver_1883)))
      = "Some"
      -> LET (*
        @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Set(Str));
      *)
      __QUINT_LAMBDA4(payload_1878) == payload_1878["requests"]
      IN
      __QUINT_LAMBDA4(VariantGetUnsafe("Some", (getPayload(currentPayloadState_1883,
      sender_1883, receiver_1883))))
    [] VariantTag((getPayload(currentPayloadState_1883, sender_1883, receiver_1883)))
      = "None"
      -> LET (*
        @type: (({ tag: Str }) => Set(Str));
      *)
      __QUINT_LAMBDA5(id__1881) == {}
      IN
      __QUINT_LAMBDA5(VariantGetUnsafe("None", (getPayload(currentPayloadState_1883,
      sender_1883, receiver_1883))))

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
getPayloadMessages(currentPayloadState_1790, fromNode_1790, toNode_1790) ==
  CASE VariantTag((getPayload(currentPayloadState_1790, fromNode_1790, toNode_1790)))
      = "Some"
      -> LET (*
        @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
      *)
      __QUINT_LAMBDA6(payload_1785) == payload_1785["messages"]
      IN
      __QUINT_LAMBDA6(VariantGetUnsafe("Some", (getPayload(currentPayloadState_1790,
      fromNode_1790, toNode_1790))))
    [] VariantTag((getPayload(currentPayloadState_1790, fromNode_1790, toNode_1790)))
      = "None"
      -> LET (*
        @type: (({ tag: Str }) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
      *)
      __QUINT_LAMBDA7(id__1788) == {}
      IN
      __QUINT_LAMBDA7(VariantGetUnsafe("None", (getPayload(currentPayloadState_1790,
      fromNode_1790, toNode_1790))))

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Set(Str));
*)
getPayloadAcks(currentPayloadState_1821, sender_1821, receiver_1821) ==
  CASE VariantTag((getPayload(currentPayloadState_1821, sender_1821, receiver_1821)))
      = "Some"
      -> LET (*
        @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Set(Str));
      *)
      __QUINT_LAMBDA8(payload_1816) == payload_1816["acks"]
      IN
      __QUINT_LAMBDA8(VariantGetUnsafe("Some", (getPayload(currentPayloadState_1821,
      sender_1821, receiver_1821))))
    [] VariantTag((getPayload(currentPayloadState_1821, sender_1821, receiver_1821)))
      = "None"
      -> LET (*
        @type: (({ tag: Str }) => Set(Str));
      *)
      __QUINT_LAMBDA9(id__1819) == {}
      IN
      __QUINT_LAMBDA9(VariantGetUnsafe("None", (getPayload(currentPayloadState_1821,
      sender_1821, receiver_1821))))

(*
  @type: (() => Bool);
*)
nodeState_record_keys_match_message_ids ==
  nodeState_record_keys_match_message_ids_predicate(nodeState)

(*
  @type: ((Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })) => Bool);
*)
has_unique_message_ids(entries_5802) ==
  Cardinality((getSetMessageIds(entries_5802))) = Cardinality(entries_5802)

(*
  @type: (() => (Str -> { body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
MESSAGES ==
  SetAsFun({ <<(message1)["messageId"], (message1)>>,
    <<(message2)["messageId"], (message2)>>,
    <<(message3)["messageId"], (message3)>>,
    <<(message4)["messageId"], (message4)>>,
    <<(message5)["messageId"], (message5)>> })

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))));
*)
setPayloadToNone(currentPayloadState_4623, fromNode_4623, toNode_4623) ==
  LET (*
    @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))));
  *)
  __quint_var15 == currentPayloadState_4623
  IN
  [
    (__quint_var15) EXCEPT
      ![fromNode_4623] =
        LET (*
          @type: (((Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))) => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
        *)
        __QUINT_LAMBDA33(fromNodePayloads_4621) ==
          LET (*
            @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
          *)
          __quint_var14 == fromNodePayloads_4621
          IN
          [
            (__quint_var14) EXCEPT
              ![toNode_4623] =
                LET (*
                  @type: ((None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                *)
                __QUINT_LAMBDA32(toNodePayload_4619) == None
                IN
                __QUINT_LAMBDA32((__quint_var14)[toNode_4623])
          ]
        IN
        __QUINT_LAMBDA33((__quint_var15)[fromNode_4623])
  ]

(*
  @type: (((g -> h), g, h) => h);
*)
getOrElse(m_737, key_737, default_737) ==
  IF has(m_737, key_737) THEN m_737[key_737] ELSE default_737

(*
  @type: (((l -> m), l) => (l -> m));
*)
mapRemove(m_758, key_758) ==
  [ k_756 \in setRemove((DOMAIN m_758), key_758) |-> m_758[k_756] ]

(*
  @type: (() => Bool);
*)
each_node_has_exactly_one_message_store ==
  each_node_has_exactly_one_message_store_predicate(NODES, messageStore)

(*
  @type: (() => Bool);
*)
nodeState_has_exactly_one_entry_per_node_pair ==
  exactly_one_state_entry_per_node_pair(NODES, nodeState)

(*
  @type: (() => Bool);
*)
payloadState_has_exactly_one_entry_per_node_pair ==
  exactly_one_state_entry_per_node_pair(NODES, payloadState)

(*
  @type: (() => Bool);
*)
payloadExchangeState_has_exactly_one_entry_per_node_pair ==
  exactly_one_state_entry_per_node_pair(NODES, payloadExchangeState)

(*
  @type: (() => Bool);
*)
self_nodeState_is_always_empty ==
  self_nodeState_is_always_empty_predicate(NODES, nodeState)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })))) => Bool);
*)
self_payloadState_is_always_empty_predicate(nodes_6149, currentPayloadState_6149) ==
  \A n_6147 \in nodes_6149: currentPayloadState_6149[n_6147][n_6147] = None

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
self_payloadExchangeState_is_always_empty_predicate(nodes_6223, currentPayloadExchangeState_6223) ==
  \A n_6221 \in nodes_6223:
    currentPayloadExchangeState_6223[n_6221][n_6221] = None

(*
  @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), Str) => Set(Str));
*)
getPendingMessageIds(currentNodeState_1621, currentMessageStore_1621, sender_1621) ==
  getSetMessageIds((getMessagesMessageStore(currentMessageStore_1621, sender_1621)))
    \union (getRecordMessageIdsByType(currentNodeState_1621, (OfferRecord))
      \union getRecordMessageIdsByType(currentNodeState_1621, (MessageRecord)))

(*
  @type: ((None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })) => Set(Str));
*)
payloadMessageIds(payload_4691) ==
  CASE VariantTag(payload_4691) = "Some"
      -> LET (*
        @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Set(Str));
      *)
      __QUINT_LAMBDA48(value_4686) == getSetMessageIds(value_4686["messages"])
      IN
      __QUINT_LAMBDA48(VariantGetUnsafe("Some", payload_4691))
    [] VariantTag(payload_4691) = "None"
      -> LET (*
        @type: (({ tag: Str }) => Set(Str));
      *)
      __QUINT_LAMBDA49(id__4689) == {}
      IN
      __QUINT_LAMBDA49(VariantGetUnsafe("None", payload_4691))

(*
  @type: (() => Bool);
*)
messageStores_are_monotonic ==
  [](\A n_3800 \in NODES: messageStore[n_3800] \subseteq messageStore[n_3800]')

(*
  @type: (() => (Str -> { body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
interactive_init_helpers_MESSAGES ==
  SetAsFun({ <<
      (interactive_init_helpers_message1)["messageId"], (interactive_init_helpers_message1)
    >>,
    <<
      (interactive_init_helpers_message2)["messageId"], (interactive_init_helpers_message2)
    >>,
    <<
      (interactive_init_helpers_message3)["messageId"], (interactive_init_helpers_message3)
    >>,
    <<
      (interactive_init_helpers_message4)["messageId"], (interactive_init_helpers_message4)
    >>,
    <<
      (interactive_init_helpers_message5)["messageId"], (interactive_init_helpers_message5)
    >> })

(*
  @type: (({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }) => Bool);
*)
hasInFlightPayload(state_4717) ==
  state_4717["phase"] = MessagesSent \/ state_4717["phase"] = AckSent

(*
  @type: (() => Set(Str));
*)
interactive_init_helpers_INIT_NODES == NODES

(*
  @type: (((r -> k), r, k) => k);
*)
interactive_init_helpers_getOrElse(interactive_init_helpers_m_737, interactive_init_helpers_key_737,
interactive_init_helpers_default_737) ==
  IF interactive_init_helpers_has(interactive_init_helpers_m_737, interactive_init_helpers_key_737)
  THEN interactive_init_helpers_m_737[interactive_init_helpers_key_737]
  ELSE interactive_init_helpers_default_737

(*
  @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
*)
interactive_init_helpers_EMPTY_PAYLOAD_EXCHANGE_STATE ==
  [phase |-> interactive_init_helpers_Idle,
    messagesStored |-> FALSE,
    ackDetermined |-> FALSE]

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), Str, Str, AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }), Bool, Bool) => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
*)
setPayloadExchangeState(currentPayloadExchangeState_4591, sender_4591, receiver_4591,
newPayloadExchangePhase_4591, newMessagesStored_4591, newAckDetermined_4591) ==
  LET (*
    @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
  *)
  __quint_var32 == currentPayloadExchangeState_4591
  IN
  [
    (__quint_var32) EXCEPT
      ![sender_4591] =
        LET (*
          @type: (((Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))) => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
        *)
        __QUINT_LAMBDA55(senderPayloadExchangeStates_4589) ==
          LET (*
            @type: (() => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
          *)
          __quint_var31 == senderPayloadExchangeStates_4589
          IN
          [
            (__quint_var31) EXCEPT
              ![receiver_4591] =
                LET (*
                  @type: ((None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })) => None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }));
                *)
                __QUINT_LAMBDA54(id__4587) ==
                  Some([phase |-> newPayloadExchangePhase_4591,
                    messagesStored |-> newMessagesStored_4591,
                    ackDetermined |-> newAckDetermined_4591])
                IN
                __QUINT_LAMBDA54((__quint_var31)[receiver_4591])
          ]
        IN
        __QUINT_LAMBDA55((__quint_var32)[sender_4591])
  ]

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), Str, Str, AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str })) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
*)
getNodeStateFilteredRecordState(currentNodeState_1478, sender_1478, receiver_1478,
recordType_1478) ==
  LET (*
    @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
  *)
  state == getNodeState(currentNodeState_1478, sender_1478, receiver_1478)
  IN
  [
    id_1475 \in getRecordMessageIdsByType((state), recordType_1478) |->
      (state)[id_1475]
  ]

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), Str, Str) => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
*)
getPayloadExchangeStateOrIdle(currentPayloadExchangeState_1933, sender_1933, receiver_1933) ==
  CASE VariantTag((getPayloadExchangeState(currentPayloadExchangeState_1933, sender_1933,
    receiver_1933)))
      = "Some"
      -> LET (*
        @type: (({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }) => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      __QUINT_LAMBDA0(state_1928) == state_1928
      IN
      __QUINT_LAMBDA0(VariantGetUnsafe("Some", (getPayloadExchangeState(currentPayloadExchangeState_1933,
      sender_1933, receiver_1933))))
    [] VariantTag((getPayloadExchangeState(currentPayloadExchangeState_1933, sender_1933,
    receiver_1933)))
      = "None"
      -> LET (*
        @type: (({ tag: Str }) => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      __QUINT_LAMBDA1(id__1931) == EMPTY_PAYLOAD_EXCHANGE_STATE
      IN
      __QUINT_LAMBDA1(VariantGetUnsafe("None", (getPayloadExchangeState(currentPayloadExchangeState_1933,
      sender_1933, receiver_1933))))

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), Str, Str) => Bool);
*)
hasPayloadOffersInMessageStore(currentPayloadState_4357, currentMessageStore_4357,
sender_4357, receiver_4357) ==
  getPayloadOffers(currentPayloadState_4357, sender_4357, receiver_4357)
    \subseteq getSetMessageIds((getMessagesMessageStore(currentMessageStore_4357,
    sender_4357)))

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Bool);
*)
hasPayloadOffers(currentPayloadState_4268, sender_4268, receiver_4268) ==
  Cardinality((getPayloadOffers(currentPayloadState_4268, sender_4268, receiver_4268)))
    > 0

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), Str, Str) => Set(Str));
*)
getOfferRecordIds(currentNodeState_1558, sender_1558, receiver_1558) ==
  getPeerRecordIdsByType(currentNodeState_1558, sender_1558, receiver_1558, (OfferRecord))

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Bool);
*)
hasPayloadRequests(currentPayloadState_4290, fromNode_4290, toNode_4290) ==
  Cardinality((getPayloadRequests(currentPayloadState_4290, fromNode_4290, toNode_4290)))
    > 0

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Bool);
*)
hasPayloadMessages(currentPayloadState_4206, sender_4206, receiver_4206) ==
  Cardinality((getPayloadMessages(currentPayloadState_4206, sender_4206, receiver_4206)))
    > 0

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), Str, Str) => Bool);
*)
hasPayloadMessagesInMessageStore(currentPayloadState_4385, currentMessageStore_4385,
sender_4385, receiver_4385) ==
  getPayloadMessages(currentPayloadState_4385, sender_4385, receiver_4385)
    \subseteq getMessagesMessageStore(currentMessageStore_4385, sender_4385)

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), Str, Str) => Set(Str));
*)
getMessageRecordIds(currentNodeState_1539, sender_1539, receiver_1539) ==
  getPeerRecordIdsByType(currentNodeState_1539, sender_1539, receiver_1539, (MessageRecord))

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Bool);
*)
hasPayloadAcks(currentPayloadState_4312, fromNode_4312, toNode_4312) ==
  Cardinality((getPayloadAcks(currentPayloadState_4312, fromNode_4312, toNode_4312)))
    > 0

(*
  @type: (((Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }))) => Bool);
*)
message_stores_have_unique_message_ids_predicate(currentMessageStore_5819) ==
  \A node_5817 \in DOMAIN currentMessageStore_5819:
    has_unique_message_ids(currentMessageStore_5819[node_5817])

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })))) => Bool);
*)
payloads_have_unique_message_ids_predicate(currentPayloadState_5860) ==
  \A sender_5858 \in DOMAIN currentPayloadState_5860:
    LET (*
      @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
    *)
    payloadsByReceiver == currentPayloadState_5860[sender_5858]
    IN
    \A receiver_5855 \in DOMAIN payloadsByReceiver:
      CASE VariantTag((payloadsByReceiver)[receiver_5855]) = "None"
          -> LET (*
            @type: (({ tag: Str }) => Bool);
          *)
          __QUINT_LAMBDA10(id__5850) == TRUE
          IN
          __QUINT_LAMBDA10(VariantGetUnsafe("None", (payloadsByReceiver)[
            receiver_5855
          ]))
        [] VariantTag((payloadsByReceiver)[receiver_5855]) = "Some"
          -> LET (*
            @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Bool);
          *)
          __QUINT_LAMBDA11(payload_5853) ==
            has_unique_message_ids(payload_5853["messages"])
          IN
          __QUINT_LAMBDA11(VariantGetUnsafe("Some", (payloadsByReceiver)[
            receiver_5855
          ]))

(*
  @type: (((Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })))) => Bool);
*)
message_ids_identify_consistent_messages_predicate(currentMessageStore_5931, currentPayloadState_5931) ==
  LET (*
    @type: (() => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
  *)
  storedMessages ==
    LET (*
      @type: ((Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), Str) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
    *)
    __QUINT_LAMBDA12(entries_5886, node_5886) ==
      entries_5886 \union currentMessageStore_5931[node_5886]
    IN
    ApaFoldSet(__QUINT_LAMBDA12, {}, (DOMAIN currentMessageStore_5931))
  IN
  LET (*
    @type: (() => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
  *)
  payloadMessages ==
    LET (*
      @type: ((Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), Str) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
    *)
    __QUINT_LAMBDA16(entries_5922, sender_5922) ==
      LET (*
        @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
      *)
      payloadsByReceiver == currentPayloadState_5931[sender_5922]
      IN
      LET (*
        @type: ((Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), Str) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
      *)
      __QUINT_LAMBDA15(messages_5919, receiver_5919) ==
        CASE VariantTag((payloadsByReceiver)[receiver_5919]) = "None"
            -> LET (*
              @type: (({ tag: Str }) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
            *)
            __QUINT_LAMBDA13(id__5914) == messages_5919
            IN
            __QUINT_LAMBDA13(VariantGetUnsafe("None", (payloadsByReceiver)[
              receiver_5919
            ]))
          [] VariantTag((payloadsByReceiver)[receiver_5919]) = "Some"
            -> LET (*
              @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
            *)
            __QUINT_LAMBDA14(payload_5917) ==
              messages_5919 \union payload_5917["messages"]
            IN
            __QUINT_LAMBDA14(VariantGetUnsafe("Some", (payloadsByReceiver)[
              receiver_5919
            ]))
      IN
      ApaFoldSet(__QUINT_LAMBDA15, entries_5922, (DOMAIN payloadsByReceiver))
    IN
    ApaFoldSet(__QUINT_LAMBDA16, {}, (DOMAIN currentPayloadState_5931))
  IN
  has_unique_message_ids((storedMessages \union payloadMessages))

(*
  @type: (((Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })))) => Bool);
*)
message_references_belong_to_register_predicate(currentMessageStore_5784, currentNodeState_5784,
currentPayloadState_5784) ==
  LET (*@type: (() => Set(Str)); *) knownIds == DOMAIN MESSAGES IN
  (\A node_5696 \in DOMAIN currentMessageStore_5784:
      getSetMessageIds(currentMessageStore_5784[node_5696]) \subseteq knownIds)
    /\ (\A sender_5732 \in DOMAIN currentNodeState_5784:
      LET (*
        @type: (() => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
      *)
      stateByReceiver == currentNodeState_5784[sender_5732]
      IN
      \A receiver_5729 \in DOMAIN stateByReceiver:
        LET (*
          @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
        *)
        records == (stateByReceiver)[receiver_5729]
        IN
        \A id_5726 \in DOMAIN records:
          id_5726 \in knownIds /\ (records)[id_5726]["messageId"] \in knownIds)
    /\ (\A sender_5780 \in DOMAIN currentPayloadState_5784:
      LET (*
        @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
      *)
      payloadsByReceiver == currentPayloadState_5784[sender_5780]
      IN
      \A receiver_5777 \in DOMAIN payloadsByReceiver:
        CASE VariantTag((payloadsByReceiver)[receiver_5777]) = "None"
            -> LET (*
              @type: (({ tag: Str }) => Bool);
            *)
            __QUINT_LAMBDA17(id__5772) == TRUE
            IN
            __QUINT_LAMBDA17(VariantGetUnsafe("None", (payloadsByReceiver)[
              receiver_5777
            ]))
          [] VariantTag((payloadsByReceiver)[receiver_5777]) = "Some"
            -> LET (*
              @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Bool);
            *)
            __QUINT_LAMBDA18(payload_5775) ==
              getSetMessageIds(payload_5775["messages"]) \subseteq knownIds
                /\ payload_5775["offers"] \subseteq knownIds
                /\ payload_5775["requests"] \subseteq knownIds
                /\ payload_5775["acks"] \subseteq knownIds
            IN
            __QUINT_LAMBDA18(VariantGetUnsafe("Some", (payloadsByReceiver)[
              receiver_5777
            ])))

(*
  @type: ((Str) => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
getMessage(messageId_1345) ==
  getOrElse((MESSAGES), messageId_1345, (EMPTY_MESSAGE))

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
distinct_node_pairs_have_payload_exchange_state_predicate(nodes_6193, currentPayloadExchangeState_6193) ==
  \A sender_6191 \in nodes_6193:
    LET (*
      @type: (() => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
    *)
    exchangesByReceiver ==
      getOrElse(currentPayloadExchangeState_6193, sender_6191, SetAsFun({}))
    IN
    \A receiver_6188 \in {
      receiver_6179 \in nodes_6193:
        receiver_6179 /= sender_6191
    }:
      getOrElse((exchangesByReceiver), receiver_6188, (None)) /= None

(*
  @type: (() => Bool);
*)
self_payloadState_is_always_empty ==
  self_payloadState_is_always_empty_predicate(NODES, payloadState)

(*
  @type: (() => Bool);
*)
self_payloadExchangeState_is_always_empty ==
  self_payloadExchangeState_is_always_empty_predicate(NODES, payloadExchangeState)

(*
  @type: ((Set(Str), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), ((Str, Str, { body: Str, groupId: Str, messageId: Str, timestamp: Int }) => Bool)) => Bool);
*)
payload_messages_are_pending_or_known_by_receiver_predicate(nodes_5185, currentMessageStore_5185,
currentPayloadState_5185, isPendingForPeer_5185(_, _, _)) ==
  \A sender_5183 \in nodes_5185:
    \A receiver_5181 \in {
      receiver_5161 \in nodes_5185:
        isPeerPair(sender_5183, receiver_5161)
    }:
      \A message_5179 \in getPayloadMessages(currentPayloadState_5185, sender_5183,
      receiver_5181):
        isPendingForPeer_5185(sender_5183, receiver_5181, message_5179)
          \/ message_5179
            \in getMessagesMessageStore(currentMessageStore_5185, receiver_5181)

(*
  @type: ((Set(Str), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })))) => Bool);
*)
payload_messages_belong_to_sender_predicate(nodes_5232, currentMessageStore_5232,
currentPayloadState_5232) ==
  \A sender_5230 \in nodes_5232:
    \A receiver_5228 \in {
      receiver_5217 \in nodes_5232:
        isPeerPair(sender_5230, receiver_5217)
    }:
      getPayloadMessages(currentPayloadState_5232, sender_5230, receiver_5228)
        \subseteq getMessagesMessageStore(currentMessageStore_5232, sender_5230)

(*
  @type: (() => Bool);
*)
can_have_pending_messages ==
  \E sender_4091 \in NODES:
    \E receiver_4089 \in NODES:
      isPeerPair(sender_4091, receiver_4089)
        /\ Cardinality((getPendingMessageIds((getNodeState(nodeState, sender_4091,
        receiver_4089)), messageStore, sender_4091)))
          > 0

(*
  @type: ((None({ tag: Str }) | Some((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))))) => (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))));
*)
interactive_init_helpers_initNodeState(interactive_init_helpers_initialRecords_2004) ==
  [
    interactive_init_helpers_sender_2002 \in interactive_init_helpers_INIT_NODES |->
      [
        interactive_init_helpers_receiver_2000 \in
          interactive_init_helpers_INIT_NODES |->
          IF interactive_init_helpers_sender_2002
            = interactive_init_helpers_receiver_2000
          THEN interactive_init_helpers_EMPTY_NODE_STATE
          ELSE CASE VariantTag(interactive_init_helpers_initialRecords_2004)
              = "None"
              -> LET (*
                @type: (({ tag: Str }) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
              *)
              __QUINT_LAMBDA52(interactive_init_helpers___1994) ==
                interactive_init_helpers_EMPTY_NODE_STATE
              IN
              __QUINT_LAMBDA52(VariantGetUnsafe("None", interactive_init_helpers_initialRecords_2004))
            [] VariantTag(interactive_init_helpers_initialRecords_2004) = "Some"
              -> LET (*
                @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })))) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
              *)
              __QUINT_LAMBDA53(interactive_init_helpers_recordsBySender_1997) ==
                interactive_init_helpers_recordsBySender_1997[
                  interactive_init_helpers_sender_2002
                ][
                  interactive_init_helpers_receiver_2000
                ]
              IN
              __QUINT_LAMBDA53(VariantGetUnsafe("Some", interactive_init_helpers_initialRecords_2004))
      ]
  ]

(*
  @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))));
*)
interactive_init_helpers_initPayloadState ==
  [
    interactive_init_helpers___2020 \in interactive_init_helpers_INIT_NODES |->
      [
        interactive_init_helpers___2018 \in interactive_init_helpers_INIT_NODES |->
          interactive_init_helpers_None
      ]
  ]

(*
  @type: ((Str) => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
interactive_init_helpers_getMessage(interactive_init_helpers_messageId_1345) ==
  interactive_init_helpers_getOrElse((interactive_init_helpers_MESSAGES), interactive_init_helpers_messageId_1345,
  (interactive_init_helpers_EMPTY_MESSAGE))

(*
  @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
*)
interactive_init_helpers_initPayloadExchangeState ==
  [
    interactive_init_helpers_sender_2062 \in interactive_init_helpers_INIT_NODES |->
      [
        interactive_init_helpers_receiver_2060 \in
          interactive_init_helpers_INIT_NODES |->
          IF interactive_init_helpers_sender_2062
            = interactive_init_helpers_receiver_2060
          THEN interactive_init_helpers_None
          ELSE interactive_init_helpers_Some((interactive_init_helpers_EMPTY_PAYLOAD_EXCHANGE_STATE))
      ]
  ]

(*
  @type: ((Str, Str) => Bool);
*)
canAddOffers(sender_2195, receiver_2195) ==
  isPeerPair(sender_2195, receiver_2195)
    /\ hasMessagesInMessageStore(messageStore, sender_2195)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2195, receiver_2195))[
      "phase"
    ]
      = Idle
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, receiver_2195, sender_2195))[
      "phase"
    ]
      = Idle

(*
  @type: ((Str, Str) => Bool);
*)
canSendOffersPayload(sender_2226, receiver_2226) ==
  isPeerPair(sender_2226, receiver_2226)
    /\ hasMessagesInMessageStore(messageStore, sender_2226)
    /\ hasPayloadOffersInMessageStore(payloadState, messageStore, sender_2226, receiver_2226)
    /\ hasPayloadOffers(payloadState, sender_2226, receiver_2226)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2226, receiver_2226))[
      "phase"
    ]
      = OffersAdded

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), Str, Str) => Bool);
*)
hasOfferRecords(currentNodeState_4246, sender_4246, receiver_4246) ==
  Cardinality((getOfferRecordIds(currentNodeState_4246, sender_4246, receiver_4246)))
    > 0

(*
  @type: ((Str, Str) => Bool);
*)
canSendRequestsPayload(sender_2291, receiver_2291) ==
  isPeerPair(sender_2291, receiver_2291)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2291, receiver_2291))[
      "phase"
    ]
      = RequestAdded

(*
  @type: ((Str, Str) => Bool);
*)
canReceiveRequestsPayload(sender_2310, receiver_2310) ==
  isPeerPair(sender_2310, receiver_2310)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2310, receiver_2310))[
      "phase"
    ]
      = RequestSent

(*
  @type: ((Str, Str) => Bool);
*)
canAddMessages(sender_2333, receiver_2333) ==
  isPeerPair(sender_2333, receiver_2333)
    /\ hasPayloadRequests(payloadState, receiver_2333, sender_2333)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2333, receiver_2333))[
      "phase"
    ]
      = RequestReceived

(*
  @type: ((Str, Str) => Bool);
*)
canSendMessagesPayload(sender_2364, receiver_2364) ==
  isPeerPair(sender_2364, receiver_2364)
    /\ hasMessagesInMessageStore(messageStore, sender_2364)
    /\ hasPayloadMessages(payloadState, sender_2364, receiver_2364)
    /\ hasPayloadMessagesInMessageStore(payloadState, messageStore, sender_2364,
    receiver_2364)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2364, receiver_2364))[
      "phase"
    ]
      = MessagesAdded

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), Str, Str) => Bool);
*)
hasMessageRecords(currentNodeState_4226, sender_4226, receiver_4226) ==
  Cardinality((getMessageRecordIds(currentNodeState_4226, sender_4226, receiver_4226)))
    > 0

(*
  @type: ((Str, Str) => Bool);
*)
canReceiveAckPayload(sender_2490, receiver_2490) ==
  isPeerPair(sender_2490, receiver_2490)
    /\ hasPayloadAcks(payloadState, receiver_2490, sender_2490)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2490, receiver_2490))[
      "phase"
    ]
      = AckSent

(*
  @type: (() => Bool);
*)
message_stores_have_unique_message_ids ==
  message_stores_have_unique_message_ids_predicate(messageStore)

(*
  @type: (() => Bool);
*)
payloads_have_unique_message_ids ==
  payloads_have_unique_message_ids_predicate(payloadState)

(*
  @type: (() => Bool);
*)
message_ids_identify_consistent_messages ==
  message_ids_identify_consistent_messages_predicate(messageStore, payloadState)

(*
  @type: (() => Bool);
*)
message_references_belong_to_register ==
  message_references_belong_to_register_predicate(messageStore, nodeState, payloadState)

(*
  @type: ((Str, Str) => Bool);
*)
canStoreReceivedMessages(sender_2413, receiver_2413) ==
  LET (*
    @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
  *)
  state ==
    getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2413, receiver_2413)
  IN
  isPeerPair(sender_2413, receiver_2413)
    /\ (state)["phase"] = MessagesReceived
    /\ ~((state)["messagesStored"])

(*
  @type: ((Str, Str) => Bool);
*)
canDetermineAck(sender_2439, receiver_2439) ==
  LET (*
    @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
  *)
  state ==
    getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2439, receiver_2439)
  IN
  isPeerPair(sender_2439, receiver_2439)
    /\ (state)["phase"] = MessagesReceived
    /\ ~((state)["ackDetermined"])

(*
  @type: ((Str, Str) => Bool);
*)
canAckPayload(sender_2467, receiver_2467) ==
  LET (*
    @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
  *)
  state ==
    getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2467, receiver_2467)
  IN
  isPeerPair(sender_2467, receiver_2467)
    /\ (state)["phase"] = MessagesReceived
    /\ (state)["messagesStored"]
    /\ (state)["ackDetermined"]

(*
  @type: ((Str, Str) => Bool);
*)
canIdle(sender_2525, receiver_2525) ==
  LET (*
    @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
  *)
  phase ==
    (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2525, receiver_2525))[
      "phase"
    ]
  IN
  isPeerPair(sender_2525, receiver_2525)
    /\ (phase = Idle
      \/ phase = AckReceived
      \/ (phase = RequestReceived
        /\ ~(hasPayloadRequests(payloadState, receiver_2525, sender_2525))))

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), Str, Str) => Set(Str));
*)
getOfferMessageIds(currentNodeState_1675, currentMessageStore_1675, sender_1675,
receiver_1675) ==
  (getSetMessageIds((getMessagesMessageStore(currentMessageStore_1675, sender_1675)))
    \union getOfferRecordIds(currentNodeState_1675, sender_1675, receiver_1675))
    \ getMessageRecordIds(currentNodeState_1675, sender_1675, receiver_1675)

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), Str, Str, AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str })) => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
*)
setPayloadExchangeStatePhase(currentPayloadExchangeState_4458, sender_4458, receiver_4458,
newPayloadExchangePhase_4458) ==
  LET (*
    @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
  *)
  state ==
    getPayloadExchangeStateOrIdle(currentPayloadExchangeState_4458, sender_4458,
    receiver_4458)
  IN
  LET (*
    @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
  *)
  __quint_var1 == currentPayloadExchangeState_4458
  IN
  [
    (__quint_var1) EXCEPT
      ![sender_4458] =
        LET (*
          @type: (((Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))) => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
        *)
        __QUINT_LAMBDA20(senderPayloadExchangeStates_4455) ==
          LET (*
            @type: (() => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
          *)
          __quint_var0 == senderPayloadExchangeStates_4455
          IN
          [
            (__quint_var0) EXCEPT
              ![receiver_4458] =
                LET (*
                  @type: ((None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })) => None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }));
                *)
                __QUINT_LAMBDA19(id__4453) ==
                  Some([
                    (state) EXCEPT
                      !["phase"] = newPayloadExchangePhase_4458
                  ])
                IN
                __QUINT_LAMBDA19((__quint_var0)[receiver_4458])
          ]
        IN
        __QUINT_LAMBDA20((__quint_var1)[sender_4458])
  ]

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Set(Str));
*)
getMessagesMessageIds(currentNodeState_1706, currentPayloadState_1706, sender_1706,
receiver_1706) ==
  getMessageRecordIds(currentNodeState_1706, sender_1706, receiver_1706)
    \union getPayloadRequests(currentPayloadState_1706, receiver_1706, sender_1706)

(*
  @type: ((Set(Str)) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
getMessages(messageIds_1358) ==
  { getMessage(id_1356): id_1356 \in messageIds_1358 }

(*
  @type: ((Set(AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str })), ((Str, Str) => Bool)) => Bool);
*)
offer_phase_holds(phases_3451, check_3451(_, _)) ==
  \A sender_3449 \in NODES:
    \A receiver_3447 \in {
      receiver_3432 \in NODES:
        isPeerPair(sender_3449, receiver_3432)
    }:
      (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_3449, receiver_3447))[
        "phase"
      ]
        \in phases_3451
        => check_3451(sender_3449, receiver_3447)

(*
  @type: (() => Bool);
*)
distinct_node_pairs_have_payload_exchange_state ==
  distinct_node_pairs_have_payload_exchange_state_predicate(NODES, payloadExchangeState)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
node_pairs_have_at_most_one_active_session_predicate(nodes_6020, currentPayloadExchangeState_6020) ==
  \A sender_6018 \in nodes_6020:
    \A receiver_6016 \in {
      receiver_5990 \in nodes_6020:
        receiver_5990 /= sender_6018
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      forward ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_6020, sender_6018,
        receiver_6016)
      IN
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      reverse ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_6020, receiver_6016,
        sender_6018)
      IN
      (forward)["phase"] = Idle \/ (reverse)["phase"] = Idle

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
idle_node_pairs_have_no_pending_payload_contents_predicate(nodes_6120, currentPayloadState_6120,
currentPayloadExchangeState_6120) ==
  \A sender_6118 \in nodes_6120:
    \A receiver_6116 \in {
      receiver_6056 \in nodes_6120:
        receiver_6056 /= sender_6118
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      forward ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_6120, sender_6118,
        receiver_6116)
      IN
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      reverse ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_6120, receiver_6116,
        sender_6118)
      IN
      (forward)["phase"] = Idle /\ (reverse)["phase"] = Idle
        => (CASE VariantTag((getPayload(currentPayloadState_6120, sender_6118, receiver_6116)))
            = "None"
            -> LET (*
              @type: (({ tag: Str }) => Bool);
            *)
            __QUINT_LAMBDA44(id__6108) == TRUE
            IN
            __QUINT_LAMBDA44(VariantGetUnsafe("None", (getPayload(currentPayloadState_6120,
            sender_6118, receiver_6116))))
          [] VariantTag((getPayload(currentPayloadState_6120, sender_6118, receiver_6116)))
            = "Some"
            -> LET (*
              @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Bool);
            *)
            __QUINT_LAMBDA45(payload_6111) ==
              payload_6111["messages"] = {}
                /\ payload_6111["offers"] = {}
                /\ payload_6111["requests"] = {}
                /\ payload_6111["acks"] = {}
            IN
            __QUINT_LAMBDA45(VariantGetUnsafe("Some", (getPayload(currentPayloadState_6120,
            sender_6118, receiver_6116)))))

(*
  @type: (() => Bool);
*)
payload_messages_belong_to_sender ==
  payload_messages_belong_to_sender_predicate(NODES, messageStore, payloadState)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
ack_ids_match_payload_messages_predicate(nodes_5423, currentPayloadState_5423, currentPayloadExchangeState_5423) ==
  \A sender_5421 \in nodes_5423:
    \A receiver_5419 \in {
      receiver_5390 \in nodes_5423:
        isPeerPair(sender_5421, receiver_5390)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_5423, sender_5421,
        receiver_5419)
      IN
      (exchange)["phase"] = MessagesReceived /\ (exchange)["ackDetermined"]
        => getPayloadAcks(currentPayloadState_5423, receiver_5419, sender_5421)
          \subseteq payloadMessageIds((getPayload(currentPayloadState_5423, sender_5421,
          receiver_5419)))

(*
  @type: ((Set(Str), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
sent_ack_ids_match_stored_messages_predicate(nodes_5352, currentMessageStore_5352,
currentPayloadState_5352, currentPayloadExchangeState_5352) ==
  \A sender_5350 \in nodes_5352:
    \A receiver_5348 \in {
      receiver_5324 \in nodes_5352:
        isPeerPair(sender_5350, receiver_5324)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_5352, sender_5350,
        receiver_5348)
      IN
      (exchange)["phase"] = AckSent
        => getPayloadAcks(currentPayloadState_5352, receiver_5348, sender_5350)
          \subseteq getSetMessageIds(currentMessageStore_5352[receiver_5348])

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
pending_acks_imply_nonempty_payload_predicate(nodes_5491, currentPayloadState_5491,
currentPayloadExchangeState_5491) ==
  \A sender_5489 \in nodes_5491:
    \A receiver_5487 \in {
      receiver_5460 \in nodes_5491:
        isPeerPair(sender_5489, receiver_5460)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_5491, sender_5489,
        receiver_5487)
      IN
      (exchange)["phase"] = MessagesReceived
        /\ (exchange)["ackDetermined"]
        /\ hasPayloadAcks(currentPayloadState_5491, receiver_5487, sender_5489)
        => hasPayloadMessages(currentPayloadState_5491, sender_5489, receiver_5487)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
determined_ack_covers_payload_predicate(nodes_5562, currentPayloadState_5562, currentPayloadExchangeState_5562) ==
  \A sender_5560 \in nodes_5562:
    \A receiver_5558 \in {
      receiver_5529 \in nodes_5562:
        isPeerPair(sender_5560, receiver_5529)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_5562, sender_5560,
        receiver_5558)
      IN
      (exchange)["phase"] = MessagesReceived /\ (exchange)["ackDetermined"]
        => getPayloadAcks(currentPayloadState_5562, receiver_5558, sender_5560)
          = payloadMessageIds((getPayload(currentPayloadState_5562, sender_5560,
          receiver_5558)))

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
when_idle_not_messageStored_and_not_ackDetermined_predicate(nodes_4773, currentPayloadExchangeState_4773) ==
  \A sender_4771 \in nodes_4773:
    \A receiver_4769 \in {
      receiver_4745 \in nodes_4773:
        isPeerPair(sender_4771, receiver_4745)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_4773, sender_4771,
        receiver_4769)
      IN
      (exchange)["phase"] = Idle
        => ~((exchange)["messagesStored"]) /\ ~((exchange)["ackDetermined"])

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str })) => Bool);
*)
phase_requires_nonempty_message_payload(nodes_4963, currentPayloadState_4963, currentPayloadExchangeState_4963,
requiredPhase_4963) ==
  \A sender_4961 \in nodes_4963:
    \A receiver_4959 \in {
      receiver_4940 \in nodes_4963:
        isPeerPair(sender_4961, receiver_4940)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_4963, sender_4961,
        receiver_4959)
      IN
      (exchange)["phase"] = requiredPhase_4963
        => hasPayloadMessages(currentPayloadState_4963, sender_4961, receiver_4959)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
when_AckSent_messagesStored_ackDetermined_acks_non_empty_predicate(nodes_4901, currentPayloadState_4901,
currentPayloadExchangeState_4901) ==
  \A sender_4899 \in nodes_4901:
    \A receiver_4897 \in {
      receiver_4871 \in nodes_4901:
        isPeerPair(sender_4899, receiver_4871)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_4901, sender_4899,
        receiver_4897)
      IN
      (exchange)["phase"] = AckSent
        => (exchange)["messagesStored"]
          /\ (exchange)["ackDetermined"]
          /\ hasPayloadAcks(currentPayloadState_4901, receiver_4897, sender_4899)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
when_AckReceived_acks_empty_predicate(nodes_4834, currentPayloadState_4834, currentPayloadExchangeState_4834) ==
  \A sender_4832 \in nodes_4834:
    \A receiver_4830 \in {
      receiver_4810 \in nodes_4834:
        isPeerPair(sender_4832, receiver_4810)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_4834, sender_4832,
        receiver_4830)
      IN
      (exchange)["phase"] = AckReceived
        => ~(hasPayloadAcks(currentPayloadState_4834, receiver_4830, sender_4832))

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), (({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }) => Bool)) => Bool);
*)
exchange_flag_has_compatible_phase(nodes_5019, currentPayloadExchangeState_5019,
flagIsSet_5019(_)) ==
  \A sender_5017 \in nodes_5019:
    \A receiver_5015 \in {
      receiver_4995 \in nodes_5019:
        isPeerPair(sender_5017, receiver_4995)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_5019, sender_5017,
        receiver_5015)
      IN
      flagIsSet_5019((exchange))
        => (exchange)["phase"]
          \in { (MessagesReceived), (AckSent), (AckReceived) }

(*
  @type: (() => Bool);
*)
can_have_payload_messages ==
  \E sender_4108 \in NODES:
    \E receiver_4106 \in NODES:
      isPeerPair(sender_4108, receiver_4106)
        /\ hasPayloadMessages(payloadState, sender_4108, receiver_4106)

(*
  @type: (() => Bool);
*)
can_have_in_flight_payload ==
  \E sender_4126 \in NODES:
    \E receiver_4124 \in NODES:
      isPeerPair(sender_4126, receiver_4124)
        /\ hasInFlightPayload((getPayloadExchangeStateOrIdle(payloadExchangeState,
        sender_4126, receiver_4124)))

(*
  @type: (() => Bool);
*)
can_have_pending_acks ==
  \E sender_4143 \in NODES:
    \E receiver_4141 \in NODES:
      isPeerPair(sender_4143, receiver_4141)
        /\ hasPayloadAcks(payloadState, sender_4143, receiver_4141)

(*
  @type: (() => Bool);
*)
can_have_delivered_payload ==
  \E sender_4164 \in NODES:
    \E receiver_4162 \in NODES:
      isPeerPair(sender_4164, receiver_4162)
        /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_4164, receiver_4162))[
          "phase"
        ]
          = MessagesReceived

(*
  @type: ((Set(Str)) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
interactive_init_helpers_getMessages(interactive_init_helpers_messageIds_1358) ==
  {
    interactive_init_helpers_getMessage(interactive_init_helpers_id_1356):
      interactive_init_helpers_id_1356 \in
        interactive_init_helpers_messageIds_1358
  }

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), Str, Str, Bool) => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
*)
setPayloadExchangeStateMessagesStored(currentPayloadExchangeState_4546, sender_4546,
receiver_4546, newMessagesStored_4546) ==
  LET (*
    @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
  *)
  state ==
    getPayloadExchangeStateOrIdle(currentPayloadExchangeState_4546, sender_4546,
    receiver_4546)
  IN
  LET (*
    @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
  *)
  __quint_var34 == currentPayloadExchangeState_4546
  IN
  [
    (__quint_var34) EXCEPT
      ![sender_4546] =
        LET (*
          @type: (((Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))) => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
        *)
        __QUINT_LAMBDA57(senderPayloadExchangeStates_4543) ==
          LET (*
            @type: (() => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
          *)
          __quint_var33 == senderPayloadExchangeStates_4543
          IN
          [
            (__quint_var33) EXCEPT
              ![receiver_4546] =
                LET (*
                  @type: ((None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })) => None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }));
                *)
                __QUINT_LAMBDA56(id__4541) ==
                  Some([
                    (state) EXCEPT
                      !["messagesStored"] = newMessagesStored_4546
                  ])
                IN
                __QUINT_LAMBDA56((__quint_var33)[receiver_4546])
          ]
        IN
        __QUINT_LAMBDA57((__quint_var34)[sender_4546])
  ]

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), Str, Str, Bool) => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
*)
setPayloadExchangeStateAckDetermined(currentPayloadExchangeState_4502, sender_4502,
receiver_4502, newAckDetermined_4502) ==
  LET (*
    @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
  *)
  state ==
    getPayloadExchangeStateOrIdle(currentPayloadExchangeState_4502, sender_4502,
    receiver_4502)
  IN
  LET (*
    @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
  *)
  __quint_var39 == currentPayloadExchangeState_4502
  IN
  [
    (__quint_var39) EXCEPT
      ![sender_4502] =
        LET (*
          @type: (((Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))) => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
        *)
        __QUINT_LAMBDA62(senderPayloadExchangeStates_4499) ==
          LET (*
            @type: (() => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
          *)
          __quint_var38 == senderPayloadExchangeStates_4499
          IN
          [
            (__quint_var38) EXCEPT
              ![receiver_4502] =
                LET (*
                  @type: ((None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })) => None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }));
                *)
                __QUINT_LAMBDA61(id__4497) ==
                  Some([
                    (state) EXCEPT
                      !["ackDetermined"] = newAckDetermined_4502
                  ])
                IN
                __QUINT_LAMBDA61((__quint_var38)[receiver_4502])
          ]
        IN
        __QUINT_LAMBDA62((__quint_var39)[sender_4502])
  ]

(*
  @type: ((Str, Str) => Bool);
*)
canReceiveOffersPayload(sender_2249, receiver_2249) ==
  isPeerPair(sender_2249, receiver_2249)
    /\ hasOfferRecords(nodeState, sender_2249, receiver_2249)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2249, receiver_2249))[
      "phase"
    ]
      = OffersSent

(*
  @type: ((Str, Str) => Bool);
*)
canDetermineRequests(sender_2272, receiver_2272) ==
  isPeerPair(sender_2272, receiver_2272)
    /\ hasOfferRecords(nodeState, sender_2272, receiver_2272)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2272, receiver_2272))[
      "phase"
    ]
      = OffersReceived

(*
  @type: ((Str, Str) => Bool);
*)
canReceiveMessagesPayload(sender_2387, receiver_2387) ==
  isPeerPair(sender_2387, receiver_2387)
    /\ hasMessageRecords(nodeState, sender_2387, receiver_2387)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2387, receiver_2387))[
      "phase"
    ]
      = MessagesSent

(*
  @type: ((Str, Str) => Bool);
*)
addOffers(sender_2708, receiver_2708) ==
  LET (*
    @type: (() => Set(Str));
  *)
  offerIds ==
    getOfferMessageIds(nodeState, messageStore, sender_2708, receiver_2708)
  IN
  canAddOffers(sender_2708, receiver_2708)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState'
      := (LET (*
        @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))));
      *)
      __quint_var3 == payloadState
      IN
      [
        (__quint_var3) EXCEPT
          ![sender_2708] =
            LET (*
              @type: (((Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))) => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
            *)
            __QUINT_LAMBDA24(senderPayload_2695) ==
              LET (*
                @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
              *)
              __quint_var2 == senderPayload_2695
              IN
              [
                (__quint_var2) EXCEPT
                  ![receiver_2708] =
                    LET (*
                      @type: ((None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                    *)
                    __QUINT_LAMBDA23(receiverPayload_2693) ==
                      CASE VariantTag(receiverPayload_2693) = "None"
                          -> LET (*
                            @type: (({ tag: Str }) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                          *)
                          __QUINT_LAMBDA21(id__2688) ==
                            Some([payloadId |-> 0,
                              acks |-> {},
                              offers |-> offerIds,
                              requests |-> {},
                              messages |-> {}])
                          IN
                          __QUINT_LAMBDA21(VariantGetUnsafe("None", receiverPayload_2693))
                        [] VariantTag(receiverPayload_2693) = "Some"
                          -> LET (*
                            @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                          *)
                          __QUINT_LAMBDA22(payload_2691) ==
                            Some([ payload_2691 EXCEPT !["offers"] = offerIds ])
                          IN
                          __QUINT_LAMBDA22(VariantGetUnsafe("Some", receiverPayload_2693))
                    IN
                    __QUINT_LAMBDA23((__quint_var2)[receiver_2708])
              ]
            IN
            __QUINT_LAMBDA24((__quint_var3)[sender_2708])
      ])
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_2708, receiver_2708,
      (OffersAdded)))

(*
  @type: ((Str, Str) => Bool);
*)
sendOffersPayload(sender_2781, receiver_2781) ==
  canSendOffersPayload(sender_2781, receiver_2781)
    /\ messageStore' := messageStore
    /\ nodeState'
      := (LET (*
        @type: (() => (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))));
      *)
      __quint_var11 == nodeState
      IN
      [
        (__quint_var11) EXCEPT
          ![sender_2781] =
            LET (*
              @type: (((Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))) => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
            *)
            __QUINT_LAMBDA27(senderNodeStates_2766) ==
              LET (*
                @type: (() => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
              *)
              __quint_var10 == senderNodeStates_2766
              IN
              [
                (__quint_var10) EXCEPT
                  ![receiver_2781] =
                    LET (*
                      @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                    *)
                    __QUINT_LAMBDA26(receiverNodeState_2764) ==
                      LET (*
                        @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }), Str) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                      *)
                      __QUINT_LAMBDA25(updated_2762, id_2762) ==
                        LET (*
                          @type: (() => { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) });
                        *)
                        offerRecord ==
                          [messageId |-> id_2762, recordType |-> OfferRecord]
                        IN
                        IF interactive_init_helpers_has(updated_2762, id_2762)
                        THEN LET (*
                          @type: (() => { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) });
                        *)
                        existing == updated_2762[id_2762]
                        IN
                        IF (existing)["recordType"] /= MessageRecord
                        THEN LET (*
                          @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                        *)
                        __quint_var4 == updated_2762
                        IN
                        LET (*
                          @type: (() => Set(Str));
                        *)
                        __quint_var5 == DOMAIN __quint_var4
                        IN
                        [
                          __quint_var6 \in {id_2762} \union __quint_var5 |->
                            IF __quint_var6 = id_2762
                            THEN offerRecord
                            ELSE (__quint_var4)[__quint_var6]
                        ]
                        ELSE updated_2762
                        ELSE LET (*
                          @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                        *)
                        __quint_var7 == updated_2762
                        IN
                        LET (*
                          @type: (() => Set(Str));
                        *)
                        __quint_var8 == DOMAIN __quint_var7
                        IN
                        [
                          __quint_var9 \in {id_2762} \union __quint_var8 |->
                            IF __quint_var9 = id_2762
                            THEN offerRecord
                            ELSE (__quint_var7)[__quint_var9]
                        ]
                      IN
                      ApaFoldSet(__QUINT_LAMBDA25, receiverNodeState_2764, (getPayloadOffers(payloadState,
                      sender_2781, receiver_2781)))
                    IN
                    __QUINT_LAMBDA26((__quint_var10)[receiver_2781])
              ]
            IN
            __QUINT_LAMBDA27((__quint_var11)[sender_2781])
      ])
    /\ payloadState' := payloadState
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_2781, receiver_2781,
      (OffersSent)))

(*
  @type: ((Str, Str) => Bool);
*)
sendRequestsPayload(sender_2942, receiver_2942) ==
  canSendRequestsPayload(sender_2942, receiver_2942)
    /\ messageStore' := messageStore
    /\ nodeState'
      := (LET (*
        @type: (() => Set(Str));
      *)
      requestIds ==
        getPayloadOffers(payloadState, sender_2942, receiver_2942)
          \ getSetMessageIds((getMessagesMessageStore(messageStore, receiver_2942)))
      IN
      LET (*
        @type: (() => (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))));
      *)
      __quint_var20 == nodeState
      IN
      [
        (__quint_var20) EXCEPT
          ![receiver_2942] =
            LET (*
              @type: (((Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))) => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
            *)
            __QUINT_LAMBDA36(receiverStates_2923) ==
              LET (*
                @type: (() => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
              *)
              __quint_var19 == receiverStates_2923
              IN
              [
                (__quint_var19) EXCEPT
                  ![sender_2942] =
                    LET (*
                      @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                    *)
                    __QUINT_LAMBDA35(senderState_2921) ==
                      LET (*
                        @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }), Str) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                      *)
                      __QUINT_LAMBDA34(state_2919, id_2919) ==
                        LET (*
                          @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                        *)
                        __quint_var16 == state_2919
                        IN
                        LET (*
                          @type: (() => Set(Str));
                        *)
                        __quint_var17 == DOMAIN __quint_var16
                        IN
                        [
                          __quint_var18 \in {id_2919} \union __quint_var17 |->
                            IF __quint_var18 = id_2919
                            THEN [messageId |-> id_2919,
                              recordType |-> RequestRecord]
                            ELSE (__quint_var16)[__quint_var18]
                        ]
                      IN
                      ApaFoldSet(__QUINT_LAMBDA34, senderState_2921, (requestIds
                        \ DOMAIN senderState_2921))
                    IN
                    __QUINT_LAMBDA35((__quint_var19)[sender_2942])
              ]
            IN
            __QUINT_LAMBDA36((__quint_var20)[receiver_2942])
      ])
    /\ payloadState'
      := (setPayloadToNone(payloadState, sender_2942, receiver_2942))
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_2942, receiver_2942,
      (RequestSent)))

(*
  @type: ((Str, Str) => Bool);
*)
receiveRequestsPayload(sender_2966, receiver_2966) ==
  canReceiveRequestsPayload(sender_2966, receiver_2966)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState' := payloadState
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_2966, receiver_2966,
      (RequestReceived)))

(*
  @type: ((Str, Str) => Bool);
*)
addMessages(sender_3040, receiver_3040) ==
  LET (*
    @type: (() => Set(Str));
  *)
  messageIds ==
    getMessagesMessageIds(nodeState, payloadState, sender_3040, receiver_3040)
  IN
  canAddMessages(sender_3040, receiver_3040)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState'
      := (LET (*
        @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))));
      *)
      __quint_var22 == payloadState
      IN
      [
        (__quint_var22) EXCEPT
          ![sender_3040] =
            LET (*
              @type: (((Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))) => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
            *)
            __QUINT_LAMBDA40(senderPayload_3027) ==
              LET (*
                @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
              *)
              __quint_var21 == senderPayload_3027
              IN
              [
                (__quint_var21) EXCEPT
                  ![receiver_3040] =
                    LET (*
                      @type: ((None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                    *)
                    __QUINT_LAMBDA39(receiverPayload_3025) ==
                      CASE VariantTag(receiverPayload_3025) = "None"
                          -> LET (*
                            @type: (({ tag: Str }) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                          *)
                          __QUINT_LAMBDA37(id__3020) ==
                            Some([payloadId |-> 0,
                              acks |-> {},
                              offers |-> {},
                              requests |-> {},
                              messages |-> getMessages((messageIds))])
                          IN
                          __QUINT_LAMBDA37(VariantGetUnsafe("None", receiverPayload_3025))
                        [] VariantTag(receiverPayload_3025) = "Some"
                          -> LET (*
                            @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                          *)
                          __QUINT_LAMBDA38(payload_3023) ==
                            Some([
                              [
                                payload_3023 EXCEPT
                                  !["offers"] =
                                    payload_3023["offers"] \ messageIds
                              ] EXCEPT
                                !["messages"] = getMessages((messageIds))
                            ])
                          IN
                          __QUINT_LAMBDA38(VariantGetUnsafe("Some", receiverPayload_3025))
                    IN
                    __QUINT_LAMBDA39((__quint_var21)[receiver_3040])
              ]
            IN
            __QUINT_LAMBDA40((__quint_var22)[sender_3040])
      ])
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_3040, receiver_3040,
      (MessagesAdded)))

(*
  @type: ((Str, Str) => Bool);
*)
sendMessagesPayload(sender_3130, receiver_3130) ==
  canSendMessagesPayload(sender_3130, receiver_3130)
    /\ messageStore' := messageStore
    /\ nodeState'
      := (LET (*
        @type: (() => (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))));
      *)
      __quint_var30 == nodeState
      IN
      [
        (__quint_var30) EXCEPT
          ![sender_3130] =
            LET (*
              @type: (((Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))) => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
            *)
            __QUINT_LAMBDA43(senderNodeStates_3112) ==
              LET (*
                @type: (() => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
              *)
              __quint_var29 == senderNodeStates_3112
              IN
              [
                (__quint_var29) EXCEPT
                  ![receiver_3130] =
                    LET (*
                      @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                    *)
                    __QUINT_LAMBDA42(receiverNodeState_3110) ==
                      LET (*
                        @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }), { body: Str, groupId: Str, messageId: Str, timestamp: Int }) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                      *)
                      __QUINT_LAMBDA41(updated_3108, message_3108) ==
                        LET (*
                          @type: (() => Str);
                        *)
                        id == message_3108["messageId"]
                        IN
                        LET (*
                          @type: (() => { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) });
                        *)
                        messageRecord ==
                          [messageId |-> id, recordType |-> MessageRecord]
                        IN
                        IF interactive_init_helpers_has(updated_3108, (id))
                        THEN LET (*
                          @type: (() => { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) });
                        *)
                        existing == updated_3108[(id)]
                        IN
                        IF (existing)["recordType"] = OfferRecord
                        THEN LET (*
                          @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                        *)
                        __quint_var23 == updated_3108
                        IN
                        LET (*
                          @type: (() => Set(Str));
                        *)
                        __quint_var24 == DOMAIN __quint_var23
                        IN
                        [
                          __quint_var25 \in {(id)} \union __quint_var24 |->
                            IF __quint_var25 = id
                            THEN messageRecord
                            ELSE (__quint_var23)[__quint_var25]
                        ]
                        ELSE IF (existing)["recordType"] = RequestRecord
                        THEN mapRemove(updated_3108, (id))
                        ELSE updated_3108
                        ELSE LET (*
                          @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                        *)
                        __quint_var26 == updated_3108
                        IN
                        LET (*
                          @type: (() => Set(Str));
                        *)
                        __quint_var27 == DOMAIN __quint_var26
                        IN
                        [
                          __quint_var28 \in {(id)} \union __quint_var27 |->
                            IF __quint_var28 = id
                            THEN messageRecord
                            ELSE (__quint_var26)[__quint_var28]
                        ]
                      IN
                      ApaFoldSet(__QUINT_LAMBDA41, receiverNodeState_3110, (getPayloadMessages(payloadState,
                      sender_3130, receiver_3130)))
                    IN
                    __QUINT_LAMBDA42((__quint_var29)[receiver_3130])
              ]
            IN
            __QUINT_LAMBDA43((__quint_var30)[sender_3130])
      ])
    /\ payloadState'
      := (setPayloadToNone(payloadState, receiver_3130, sender_3130))
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_3130, receiver_3130,
      (MessagesSent)))

(*
  @type: (() => Bool);
*)
node_pairs_have_at_most_one_active_session ==
  node_pairs_have_at_most_one_active_session_predicate(NODES, payloadExchangeState)

(*
  @type: (() => Bool);
*)
idle_node_pairs_have_no_pending_payload_contents ==
  idle_node_pairs_have_no_pending_payload_contents_predicate(NODES, payloadState,
  payloadExchangeState)

(*
  @type: (() => Bool);
*)
payload_messages_are_pending_or_known_by_receiver ==
  LET (*
    @type: ((Str, Str, { body: Str, groupId: Str, messageId: Str, timestamp: Int }) => Bool);
  *)
  __QUINT_LAMBDA46(sender_3594, receiver_3594, message_3594) ==
    message_3594
      \in getMessages((getPendingMessageIds((getNodeState(nodeState, sender_3594,
      receiver_3594)), messageStore, sender_3594)))
  IN
  payload_messages_are_pending_or_known_by_receiver_predicate(NODES, messageStore,
  payloadState, __QUINT_LAMBDA46)

(*
  @type: ((Set(Str), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), ((Str, Str) => Set(Str))) => Bool);
*)
pending_messages_belong_to_sender_predicate(nodes_5109, currentMessageStore_5109,
pendingIdsForPeer_5109(_, _)) ==
  \A sender_5107 \in nodes_5109:
    \A receiver_5105 \in {
      receiver_5094 \in nodes_5109:
        isPeerPair(sender_5107, receiver_5094)
    }:
      getMessages((pendingIdsForPeer_5109(sender_5107, receiver_5105)))
        \subseteq getMessagesMessageStore(currentMessageStore_5109, sender_5107)

(*
  @type: (() => Bool);
*)
ack_ids_match_payload_messages ==
  ack_ids_match_payload_messages_predicate(NODES, payloadState, payloadExchangeState)

(*
  @type: (() => Bool);
*)
sent_ack_ids_match_stored_messages ==
  sent_ack_ids_match_stored_messages_predicate(NODES, messageStore, payloadState,
  payloadExchangeState)

(*
  @type: ((Set(Str), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
sent_acks_are_sound_predicate(nodes_5281, currentMessageStore_5281, currentPayloadState_5281,
currentPayloadExchangeState_5281) ==
  sent_ack_ids_match_stored_messages_predicate(nodes_5281, currentMessageStore_5281,
    currentPayloadState_5281, currentPayloadExchangeState_5281)
    /\ ack_ids_match_payload_messages_predicate(nodes_5281, currentPayloadState_5281,
    currentPayloadExchangeState_5281)
    /\ pending_acks_imply_nonempty_payload_predicate(nodes_5281, currentPayloadState_5281,
    currentPayloadExchangeState_5281)

(*
  @type: (() => Bool);
*)
pending_acks_imply_nonempty_payload ==
  pending_acks_imply_nonempty_payload_predicate(NODES, payloadState, payloadExchangeState)

(*
  @type: (() => Bool);
*)
determined_ack_covers_payload ==
  determined_ack_covers_payload_predicate(NODES, payloadState, payloadExchangeState)

(*
  @type: (() => Bool);
*)
when_idle_not_messageStored_and_not_ackDetermined ==
  when_idle_not_messageStored_and_not_ackDetermined_predicate(NODES, payloadExchangeState)

(*
  @type: (() => Bool);
*)
when_MessagesAdded_payload_messages_non_empty ==
  phase_requires_nonempty_message_payload(NODES, payloadState, payloadExchangeState,
  (MessagesAdded))

(*
  @type: (() => Bool);
*)
when_MessagesSent_payload_messages_non_empty ==
  phase_requires_nonempty_message_payload(NODES, payloadState, payloadExchangeState,
  (MessagesSent))

(*
  @type: (() => Bool);
*)
when_AckSent_messagesStored_ackDetermined_acks_non_empty ==
  when_AckSent_messagesStored_ackDetermined_acks_non_empty_predicate(NODES, payloadState,
  payloadExchangeState)

(*
  @type: (() => Bool);
*)
when_AckReceived_acks_empty ==
  when_AckReceived_acks_empty_predicate(NODES, payloadState, payloadExchangeState)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
when_ackDetermined_predicate(nodes_5041, currentPayloadExchangeState_5041) ==
  LET (*
    @type: (({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }) => Bool);
  *)
  __QUINT_LAMBDA50(exchange_5039) == exchange_5039["ackDetermined"]
  IN
  exchange_flag_has_compatible_phase(nodes_5041, currentPayloadExchangeState_5041,
  __QUINT_LAMBDA50)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
when_messagesStored_predicate(nodes_5063, currentPayloadExchangeState_5063) ==
  LET (*
    @type: (({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }) => Bool);
  *)
  __QUINT_LAMBDA51(exchange_5061) == exchange_5061["messagesStored"]
  IN
  exchange_flag_has_compatible_phase(nodes_5063, currentPayloadExchangeState_5063,
  __QUINT_LAMBDA51)

(*
  @type: (() => Bool);
*)
pending_message_id_removed_only_after_storage ==
  \A sender_3944 \in NODES:
    \A receiver_3942 \in NODES:
      isPeerPair(sender_3944, receiver_3942)
        => (\A id_3939 \in DOMAIN interactive_init_helpers_MESSAGES:
          [](id_3939
              \in getSetMessageIds((getMessages((getPendingMessageIds((getNodeState(nodeState,
              sender_3944, receiver_3942)), messageStore, sender_3944)))))
            /\ ~(id_3939
              \in getSetMessageIds((getMessages((getPendingMessageIds((getNodeState(nodeState,
              sender_3944, receiver_3942)), messageStore, sender_3944))))))'
            => (id_3939
              \in getSetMessageIds((getMessagesMessageStore(messageStore, receiver_3942))))'))

(*
  @type: (((Str -> Set(Str))) => (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })));
*)
interactive_init_helpers_initMessageStore(interactive_init_helpers_randomMessageIds_2040) ==
  [
    interactive_init_helpers_node_2038 \in interactive_init_helpers_INIT_NODES |->
      interactive_init_helpers_getMessages(interactive_init_helpers_randomMessageIds_2040[
        interactive_init_helpers_node_2038
      ])
  ]

(*
  @type: ((Str, Str) => Bool);
*)
idle(sender_2643, receiver_2643) ==
  canIdle(sender_2643, receiver_2643)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState' := payloadState
    /\ payloadExchangeState'
      := (setPayloadExchangeState(payloadExchangeState, sender_2643, receiver_2643,
      (Idle), FALSE, FALSE))

(*
  @type: ((Str, Str) => Bool);
*)
storeReceivedMessages(sender_3211, receiver_3211) ==
  canStoreReceivedMessages(sender_3211, receiver_3211)
    /\ messageStore'
      := (LET (*
        @type: (() => (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })));
      *)
      __quint_var35 == messageStore
      IN
      [
        (__quint_var35) EXCEPT
          ![receiver_3211] =
            LET (*
              @type: ((Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
            *)
            __QUINT_LAMBDA58(receiverStore_3170) ==
              receiverStore_3170
                \union getPayloadMessages(payloadState, sender_3211, receiver_3211)
            IN
            __QUINT_LAMBDA58((__quint_var35)[receiver_3211])
      ])
    /\ nodeState'
      := (LET (*
        @type: (() => (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))));
      *)
      __quint_var37 == nodeState
      IN
      [
        (__quint_var37) EXCEPT
          ![receiver_3211] =
            LET (*
              @type: (((Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))) => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
            *)
            __QUINT_LAMBDA60(receiverState_3196) ==
              LET (*
                @type: (() => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
              *)
              __quint_var36 == receiverState_3196
              IN
              [
                (__quint_var36) EXCEPT
                  ![sender_3211] =
                    LET (*
                      @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                    *)
                    __QUINT_LAMBDA59(senderState_3194) ==
                      mapRemoveAll(senderState_3194, (getSetMessageIds((getPayloadMessages(payloadState,
                      sender_3211, receiver_3211)))
                        \intersect DOMAIN (getNodeStateFilteredRecordState(nodeState,
                        receiver_3211, sender_3211, (RequestRecord)))))
                    IN
                    __QUINT_LAMBDA59((__quint_var36)[sender_3211])
              ]
            IN
            __QUINT_LAMBDA60((__quint_var37)[receiver_3211])
      ])
    /\ payloadState' := payloadState
    /\ payloadExchangeState'
      := (setPayloadExchangeStateMessagesStored(payloadExchangeState, sender_3211,
      receiver_3211, TRUE))

(*
  @type: ((Str, Str) => Bool);
*)
determineAck(sender_3280, receiver_3280) ==
  canDetermineAck(sender_3280, receiver_3280)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState'
      := (LET (*
        @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))));
      *)
      __quint_var41 == payloadState
      IN
      [
        (__quint_var41) EXCEPT
          ![receiver_3280] =
            LET (*
              @type: (((Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))) => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
            *)
            __QUINT_LAMBDA66(fromReceiverPayloads_3268) ==
              LET (*
                @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
              *)
              __quint_var40 == fromReceiverPayloads_3268
              IN
              [
                (__quint_var40) EXCEPT
                  ![sender_3280] =
                    LET (*
                      @type: ((None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                    *)
                    __QUINT_LAMBDA65(toSenderPayload_3266) ==
                      CASE VariantTag(toSenderPayload_3266) = "Some"
                          -> LET (*
                            @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                          *)
                          __QUINT_LAMBDA63(payload_3261) ==
                            Some([
                              [ payload_3261 EXCEPT !["messages"] = {} ] EXCEPT
                                !["acks"] =
                                  getSetMessageIds((getPayloadMessages(payloadState,
                                  sender_3280, receiver_3280)))
                            ])
                          IN
                          __QUINT_LAMBDA63(VariantGetUnsafe("Some", toSenderPayload_3266))
                        [] VariantTag(toSenderPayload_3266) = "None"
                          -> LET (*
                            @type: (({ tag: Str }) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                          *)
                          __QUINT_LAMBDA64(id__3264) ==
                            Some([payloadId |-> 0,
                              offers |-> {},
                              requests |-> {},
                              acks |->
                                getSetMessageIds((getPayloadMessages(payloadState,
                                sender_3280, receiver_3280))),
                              messages |-> {}])
                          IN
                          __QUINT_LAMBDA64(VariantGetUnsafe("None", toSenderPayload_3266))
                    IN
                    __QUINT_LAMBDA65((__quint_var40)[sender_3280])
              ]
            IN
            __QUINT_LAMBDA66((__quint_var41)[receiver_3280])
      ])
    /\ payloadExchangeState'
      := (setPayloadExchangeStateAckDetermined(payloadExchangeState, sender_3280,
      receiver_3280, TRUE))

(*
  @type: ((Str, Str) => Bool);
*)
sendAckPayload(sender_3307, receiver_3307) ==
  canAckPayload(sender_3307, receiver_3307)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState'
      := (setPayloadToNone(payloadState, sender_3307, receiver_3307))
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_3307, receiver_3307,
      (AckSent)))

(*
  @type: ((Str, Str) => Bool);
*)
receiveAckPayload(sender_3360, receiver_3360) ==
  canReceiveAckPayload(sender_3360, receiver_3360)
    /\ messageStore' := messageStore
    /\ nodeState'
      := (LET (*
        @type: (() => Set(Str));
      *)
      ackIds == getPayloadAcks(payloadState, receiver_3360, sender_3360)
      IN
      LET (*
        @type: (() => Set(Str));
      *)
      acknowledgedMessageIds ==
        getMessageRecordIds(nodeState, sender_3360, receiver_3360)
          \intersect ackIds
      IN
      LET (*
        @type: (() => (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))));
      *)
      __quint_var43 == nodeState
      IN
      [
        (__quint_var43) EXCEPT
          ![sender_3360] =
            LET (*
              @type: (((Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))) => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
            *)
            __QUINT_LAMBDA68(senderState_3340) ==
              LET (*
                @type: (() => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
              *)
              __quint_var42 == senderState_3340
              IN
              [
                (__quint_var42) EXCEPT
                  ![receiver_3360] =
                    LET (*
                      @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                    *)
                    __QUINT_LAMBDA67(receiverState_3338) ==
                      mapRemoveAll(receiverState_3338, (acknowledgedMessageIds))
                    IN
                    __QUINT_LAMBDA67((__quint_var42)[receiver_3360])
              ]
            IN
            __QUINT_LAMBDA68((__quint_var43)[sender_3360])
      ])
    /\ payloadState'
      := (setPayloadToNone(payloadState, receiver_3360, sender_3360))
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_3360, receiver_3360,
      (AckReceived)))

(*
  @type: (() => Bool);
*)
offer_ids_belong_to_sender ==
  LET (*
    @type: ((Str, Str) => Bool);
  *)
  __QUINT_LAMBDA69(sender_3464, receiver_3464) ==
    hasPayloadOffersInMessageStore(payloadState, messageStore, sender_3464, receiver_3464)
  IN
  offer_phase_holds({ (OffersAdded), (OffersSent), (OffersReceived) }, __QUINT_LAMBDA69)

(*
  @type: (() => Bool);
*)
offer_ids_exclude_message_records ==
  LET (*
    @type: ((Str, Str) => Bool);
  *)
  __QUINT_LAMBDA70(sender_3484, receiver_3484) ==
    getPayloadOffers(payloadState, sender_3484, receiver_3484)
      \intersect getMessageRecordIds(nodeState, sender_3484, receiver_3484)
      = {}
  IN
  offer_phase_holds({ (OffersAdded), (OffersSent), (OffersReceived) }, __QUINT_LAMBDA70)

(*
  @type: (() => Bool);
*)
prepared_offers_include_existing_offer_records ==
  LET (*
    @type: ((Str, Str) => Bool);
  *)
  __QUINT_LAMBDA71(sender_3500, receiver_3500) ==
    getOfferRecordIds(nodeState, sender_3500, receiver_3500)
      \subseteq getPayloadOffers(payloadState, sender_3500, receiver_3500)
  IN
  offer_phase_holds({(OffersAdded)}, __QUINT_LAMBDA71)

(*
  @type: (() => Bool);
*)
sent_offer_ids_have_offer_records ==
  LET (*
    @type: ((Str, Str) => Bool);
  *)
  __QUINT_LAMBDA72(sender_3516, receiver_3516) ==
    getPayloadOffers(payloadState, sender_3516, receiver_3516)
      \subseteq getOfferRecordIds(nodeState, sender_3516, receiver_3516)
  IN
  offer_phase_holds({(OffersSent)}, __QUINT_LAMBDA72)

(*
  @type: ((Str, Str) => Bool);
*)
receiveOffersPayload(sender_2805, receiver_2805) ==
  canReceiveOffersPayload(sender_2805, receiver_2805)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState' := payloadState
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_2805, receiver_2805,
      (OffersReceived)))

(*
  @type: ((Str, Str) => Bool);
*)
determineRequests(sender_2878, receiver_2878) ==
  canDetermineRequests(sender_2878, receiver_2878)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState'
      := (LET (*
        @type: (() => Set(Str));
      *)
      requestIds ==
        getPayloadOffers(payloadState, sender_2878, receiver_2878)
          \ getSetMessageIds((getMessagesMessageStore(messageStore, receiver_2878)))
      IN
      LET (*
        @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))));
      *)
      __quint_var13 == payloadState
      IN
      [
        (__quint_var13) EXCEPT
          ![receiver_2878] =
            LET (*
              @type: (((Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))) => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
            *)
            __QUINT_LAMBDA31(receiverPayloads_2865) ==
              LET (*
                @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
              *)
              __quint_var12 == receiverPayloads_2865
              IN
              [
                (__quint_var12) EXCEPT
                  ![sender_2878] =
                    LET (*
                      @type: ((None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                    *)
                    __QUINT_LAMBDA30(senderPayload_2863) ==
                      CASE VariantTag(senderPayload_2863) = "Some"
                          -> LET (*
                            @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                          *)
                          __QUINT_LAMBDA28(payload_2858) ==
                            Some([
                              payload_2858 EXCEPT
                                !["requests"] =
                                  payload_2858["requests"] \union requestIds
                            ])
                          IN
                          __QUINT_LAMBDA28(VariantGetUnsafe("Some", senderPayload_2863))
                        [] VariantTag(senderPayload_2863) = "None"
                          -> LET (*
                            @type: (({ tag: Str }) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                          *)
                          __QUINT_LAMBDA29(id__2861) ==
                            Some([payloadId |-> 0,
                              offers |-> {},
                              requests |-> requestIds,
                              messages |-> {},
                              acks |-> {}])
                          IN
                          __QUINT_LAMBDA29(VariantGetUnsafe("None", senderPayload_2863))
                    IN
                    __QUINT_LAMBDA30((__quint_var12)[sender_2878])
              ]
            IN
            __QUINT_LAMBDA31((__quint_var13)[receiver_2878])
      ])
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_2878, receiver_2878,
      (RequestAdded)))

(*
  @type: ((Str, Str) => Bool);
*)
receiveMessagesPayload(sender_3154, receiver_3154) ==
  canReceiveMessagesPayload(sender_3154, receiver_3154)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState' := payloadState
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_3154, receiver_3154,
      (MessagesReceived)))

(*
  @type: (() => Bool);
*)
pending_messages_belong_to_sender ==
  LET (*
    @type: ((Str, Str) => Set(Str));
  *)
  __QUINT_LAMBDA47(sender_3618, receiver_3618) ==
    getPendingMessageIds((getNodeState(nodeState, sender_3618, receiver_3618)), messageStore,
    sender_3618)
  IN
  pending_messages_belong_to_sender_predicate(NODES, messageStore, __QUINT_LAMBDA47)

(*
  @type: (() => Bool);
*)
sent_acks_are_sound ==
  sent_acks_are_sound_predicate(NODES, messageStore, payloadState, payloadExchangeState)

(*
  @type: (() => Bool);
*)
when_ackDetermined == when_ackDetermined_predicate(NODES, payloadExchangeState)

(*
  @type: (() => Bool);
*)
when_messagesStored ==
  when_messagesStored_predicate(NODES, payloadExchangeState)

(*
  @type: (() => Bool);
*)
init ==
  nodeState = interactive_init_helpers_initNodeState((None))
    /\ payloadState = interactive_init_helpers_initPayloadState
    /\ messageStore
      = interactive_init_helpers_initMessageStore(RANDOM_MESSAGE_IDS)
    /\ payloadExchangeState = interactive_init_helpers_initPayloadExchangeState

(*
  @type: (((Str -> Set(Str))) => Bool);
*)
initWithMessageIds(messageIds_2559) ==
  nodeState' := (interactive_init_helpers_initNodeState((None)))
    /\ payloadState' := (interactive_init_helpers_initPayloadState)
    /\ messageStore'
      := (interactive_init_helpers_initMessageStore(messageIds_2559))
    /\ payloadExchangeState'
      := (interactive_init_helpers_initPayloadExchangeState)

(*
  @type: (() => Bool);
*)
someDetermineAck ==
  \E sender \in NODES:
    \E receiver \in { n_3388 \in NODES: n_3388 /= sender }:
      determineAck(sender, receiver)

(*
  @type: (() => Bool);
*)
someReceiveAckPayload ==
  \E sender \in NODES:
    \E receiver \in { n_3406 \in NODES: n_3406 /= sender }:
      receiveAckPayload(sender, receiver)

(*
  @type: (() => Bool);
*)
acknowledgement_fairness ==
  \A sender_3787 \in NODES:
    \A receiver_3785 \in NODES:
      isPeerPair(sender_3787, receiver_3785)
        => WF_{payloadExchangeState}(determineAck(sender_3787, receiver_3785))
          /\ WF_{payloadExchangeState}(sendAckPayload(sender_3787, receiver_3785))
          /\ WF_{payloadExchangeState}(receiveAckPayload(sender_3787, receiver_3785))

(*
  @type: (() => Bool);
*)
payload_message_invariant ==
  payload_message_invariant_predicate((payload_messages_are_pending_or_known_by_receiver),
  (payload_messages_belong_to_sender), (pending_messages_belong_to_sender))

(*
  @type: (() => Bool);
*)
step ==
  \E sender \in NODES:
    \E receiver \in { n_2569 \in NODES: n_2569 /= sender }:
      idle(sender, receiver)
        \/ addOffers(sender, receiver)
        \/ sendOffersPayload(sender, receiver)
        \/ receiveOffersPayload(sender, receiver)
        \/ determineRequests(sender, receiver)
        \/ sendRequestsPayload(sender, receiver)
        \/ receiveRequestsPayload(sender, receiver)
        \/ addMessages(sender, receiver)
        \/ sendMessagesPayload(sender, receiver)
        \/ receiveMessagesPayload(sender, receiver)
        \/ storeReceivedMessages(sender, receiver)
        \/ determineAck(sender, receiver)
        \/ sendAckPayload(sender, receiver)
        \/ receiveAckPayload(sender, receiver)

(*
  @type: (() => Bool);
*)
someReceiveMessagesPayload ==
  \E sender \in NODES:
    \E receiver \in { n_3370 \in NODES: n_3370 /= sender }:
      receiveMessagesPayload(sender, receiver)

(*
  @type: (() => Bool);
*)
delivery_fairness ==
  \A sender_3755 \in NODES:
    \A receiver_3753 \in NODES:
      isPeerPair(sender_3755, receiver_3753)
        => WF_{payloadExchangeState}(addMessages(sender_3755, receiver_3753))
          /\ WF_{payloadExchangeState}(sendMessagesPayload(sender_3755, receiver_3753))
          /\ WF_{payloadExchangeState}(receiveMessagesPayload(sender_3755, receiver_3753))
          /\ WF_{payloadExchangeState}(storeReceivedMessages(sender_3755, receiver_3753))

(*
  @type: (() => Bool);
*)
determine_ack_fairness == WF_{payloadState}(someDetermineAck)

(*
  @type: (() => Bool);
*)
receive_ack_payload_fairness == WF_{nodeState}(someReceiveAckPayload)

(*
  @type: (() => Bool);
*)
q_init == init

(*
  @type: (() => Bool);
*)
receive_messages_payload_fairness ==
  WF_{payloadExchangeState}(someReceiveMessagesPayload)

(*
  @type: (() => Bool);
*)
protocol_fairness ==
  (delivery_fairness /\ acknowledgement_fairness)
    /\ (\A sender_3716 \in NODES:
      \A receiver_3714 \in NODES:
        isPeerPair(sender_3716, receiver_3714)
          => WF_{payloadExchangeState}(idle(sender_3716, receiver_3714)))

(*
  @type: (() => Bool);
*)
pending_ack_is_eventually_cleared ==
  delivery_fairness /\ acknowledgement_fairness
    => (\A sender_3891 \in NODES:
      \A receiver_3889 \in NODES:
        isPeerPair(sender_3891, receiver_3889)
          => hasPayloadAcks(payloadState, sender_3891, receiver_3889)
            ~> ~(hasPayloadAcks(payloadState, sender_3891, receiver_3889)))

(*
  @type: (() => Bool);
*)
acknowledged_messages_are_eventually_removed ==
  delivery_fairness /\ acknowledgement_fairness
    => (\A sender_3991 \in NODES:
      \A receiver_3989 \in NODES:
        isPeerPair(sender_3991, receiver_3989)
          => (\A id_3986 \in DOMAIN interactive_init_helpers_MESSAGES:
            id_3986 \in getPayloadAcks(payloadState, sender_3991, receiver_3989)
              ~> ~(id_3986
                  \in getPendingMessageIds((getNodeState(nodeState, sender_3991,
                  receiver_3989)), messageStore, sender_3991))
                /\ ~(id_3986
                  \in payloadMessageIds((getPayload(payloadState, sender_3991, receiver_3989))))))

(*
  @type: (() => Bool);
*)
pending_messages_are_eventually_delivered ==
  delivery_fairness
    => (\A sender_4027 \in NODES:
      \A receiver_4025 \in NODES:
        isPeerPair(sender_4027, receiver_4025)
          => (\A id_4022 \in DOMAIN interactive_init_helpers_MESSAGES:
            id_4022
              \in getPendingMessageIds((getNodeState(nodeState, sender_4027, receiver_4025)),
              messageStore, sender_4027)
              ~> id_4022
                \in getSetMessageIds((getMessagesMessageStore(messageStore, receiver_4025)))))

(*
  @type: (() => Bool);
*)
q_step == step

(*
  @type: (() => Bool);
*)
in_flight_payload_is_eventually_received ==
  receive_messages_payload_fairness
    => (\A sender_3829 \in NODES:
      \A receiver_3827 \in NODES:
        isPeerPair(sender_3829, receiver_3827)
          => hasInFlightPayload((getPayloadExchangeStateOrIdle(payloadExchangeState,
          sender_3829, receiver_3827)))
            ~> (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_3829,
            receiver_3827))[
              "phase"
            ]
              = MessagesReceived)

(*
  @type: (() => Bool);
*)
pending_payload_is_eventually_acknowledged ==
  receive_messages_payload_fairness /\ determine_ack_fairness
    => (\A sender_3864 \in NODES:
      \A receiver_3862 \in NODES:
        isPeerPair(sender_3864, receiver_3862)
          => hasPayloadMessages(payloadState, sender_3864, receiver_3862)
            /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_3864,
            receiver_3862))[
              "phase"
            ]
              = MessagesSent
            ~> hasPayloadAcks(payloadState, sender_3864, receiver_3862))

(*
  @type: (() => Bool);
*)
pending_messages_are_eventually_cleared ==
  protocol_fairness
    => (\A sender_4067 \in NODES:
      \A receiver_4065 \in NODES:
        isPeerPair(sender_4067, receiver_4065)
          => (\A id_4062 \in DOMAIN interactive_init_helpers_MESSAGES:
            id_4062
              \in getPendingMessageIds((getNodeState(nodeState, sender_4067, receiver_4065)),
              messageStore, sender_4067)
              ~> ~(id_4062
                \in getPendingMessageIds((getNodeState(nodeState, sender_4067, receiver_4065)),
                messageStore, sender_4067))))

================================================================================
