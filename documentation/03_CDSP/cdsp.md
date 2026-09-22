---
date: 10-07-2026
version: 0.1.0
version_type: draft     # draft | review | final
authors: 
    - J. Sweers
linked_rfcs: 
    - https://tools.ietf.org/html/rfc2119
---

# Chunked Data Synchronisation Protocol (CDSP)
Part of Data Synchronisation Emergency Protocol

## Table of Contents

1. [Changelog](#changelog)
1. [Abstract](#abstract)
2. [Definitions](#definitions)
3. [Wire Protocol](#wire-protocol)
4. [Synchronisation](#synchronisation)
5. [Footnotes](#footnotes)
6. [Acknowledgements](#acknowledgements)

## Changelog
###

## Abstract

## Definitions

## Wire Protocol

### Secure Transport

### Payloads

```
RecordType: Ack | Offer | Request

MessageId: str

Message {
  message_id: bytes
  group_id: bytes
  timestamp: int64
  body: bytes
}

Payload {
  acks: bytes[]
  offers: bytes[]
  requests: bytes[]
  messages: Message[]
}

MessageStore {
  messages: Message[]
}

NodeState {
  offers: bytes[]
  requests: bytes[]
  messages: Message[]
}
```

## Synchronisation


### State

### Flow


#### Interactive Mode


#### Batch Mode



@import "../../formal_verification/versions/01/batch/diagrams/sequence/sequenceDiagram-batch_global.mermaid"

## Footnotes

## Acknowledgements