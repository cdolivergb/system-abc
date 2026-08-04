# ERP-3409 Implementation Task

## Objective

Implement ERP-3409 — Advanced I/C billing at internal transfer of title.

## Authoritative Inputs

Read these files in full:

- `/AGENTS.md`
- `/docs/codex/SAP_IMPLEMENTATION_RULES.md`
- `/docs/codex/SAP_MANIFEST_SCHEMA.json`
- `/requirements/ERP-3409/business-requirement.docx`
- `/requirements/ERP-3409/technical-specification.pdf`

## Repository Context

Inspect the complete synchronized SAP repository and configuration extract before selecting an implementation.

This includes:

- existing Z and Y repository objects;
- existing Z and Y configuration;
- customer-maintained entries in standard SAP configuration tables;
- relevant standard SAP source and metadata;
- packages;
- transports;
- generated objects;
- current callers and dependencies.

Do not assume that custom objects or configuration entries are new.

## Required Manifest

Create:

`/implementation/ERP-3409/implementation-manifest.json`

The manifest must validate against:

`/docs/codex/SAP_MANIFEST_SCHEMA.json`

It must include:

- repository evidence;
- exact existing objects to reuse or modify;
- all new SAP objects;
- complete resulting source;
- exact configuration before-values and after-values;
- repository file changes;
- generation actions;
- synchronization actions;
- activation order;
- transport assignments;
- failure and rollback rules;
- SAP-to-Git round-trip validation.

## Restrictions

Do not include:

- test scripts;
- test cases;
- manual implementation steps;
- unresolved placeholders;
- objects considered but not required;
- alternative architectures.

Do not modify SAP standard repository source.

Select one complete implementation.
