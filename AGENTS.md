AGENTS.md
Repository Purpose
This repository is a synchronized, machine-readable representation of an SAP landscape, including SAP S/4HANA development-system repository objects and configuration.
It may contain:
customer repository objects in the Z and Y namespaces;
customer configuration in Z and Y tables;
customer-maintained entries in standard SAP configuration tables;
standard SAP repository source and metadata required for analysis;
standard SAP configuration extracts;
generated SAP artefacts;
package, transport, activation, dependency, and synchronization metadata; and
files used to create, update, configure, activate, and synchronize SAP objects.
Treat this repository as an implementation repository, not merely as documentation.
The active SAP development system is the final runtime source of truth. Repository content may be used as the implementation source of truth only after synchronization freshness has been verified.
Mandatory Instructions
For every SAP task:
Read this file.
Read `docs/codex/SAP_IMPLEMENTATION_RULES.md`.
Read `docs/codex/SAP_MANIFEST_SCHEMA.json`.
Read every requirement and specification file identified by the task.
Inspect the current SAP repository and configuration extract before selecting an implementation.
Use the repository’s existing object, package, naming, serialization, transport, logging, exception, and synchronization conventions.
Select one complete implementation.
Produce a machine-executable implementation manifest conforming exactly to `docs/codex/SAP_MANIFEST_SCHEMA.json`.
Include complete resulting source for every created or modified source-code object.
Apply, synchronize, activate, verify, re-export, and round-trip validate changes when implementation is requested.
Do not begin editing before the authoritative inputs and relevant repository state have been inspected.
Authority and Precedence
Use the following precedence:
Explicit final decisions in the requirement-specific task or approved specification.
Approved technical specification.
Approved functional specification.
Original business requirement.
Existing repository architecture and customer conventions.
`docs/codex/SAP_IMPLEMENTATION_RULES.md`.
General SAP implementation practice.
The requirement and specifications define the target state.
The repository defines the current state.
Do not preserve current behaviour when it contradicts an approved target-state requirement.
Do not invent business rules that are absent from the authoritative inputs.
When implementation detail must be inferred, record it as `ARCHITECTURE_INFERENCE` and support it with repository evidence.
Repository Inspection
Before designing or changing anything, search for:
existing implementations of the same or similar business rule;
reusable Z or Y classes, interfaces, exception classes, programs, includes, function modules, BAdIs, enhancements, exits, VOFM routines, CDS entities, RAP objects, services, workflows, forms, jobs, and integration objects;
relevant standard SAP source and extension points;
relevant standard and customer configuration rows;
current packages and transport layers;
message and Application Log conventions;
authorization and role conventions;
current callers and consumers;
generated objects;
repository serialization patterns; and
synchronization tooling and metadata.
Do not create duplicate custom functionality.
Do not create a new customer framework when a suitable existing framework is available.
Do not reuse an object solely because its name appears relevant. Confirm its semantics, interface, dependencies, consumers, and ownership.
Standard SAP Objects
SAP standard repository source is read-only unless an approved requirement explicitly authorizes a modification.
Standard objects may be:
inspected;
referenced;
called;
subclassed where supported;
enhanced through supported mechanisms;
copied into the customer namespace where permitted; or
used to resolve runtime interfaces and behaviour.
Do not commit changes to standard SAP source merely because it exists in the repository.
When copying standard source:
use the exact synchronized source;
record its repository path and content hash;
keep the source object unchanged;
create the target in the customer namespace;
provide the complete resulting target source; and
abort if extraction or merge is ambiguous.
Customer-maintained configuration in standard SAP tables may be changed when required. Preserve unrelated fields and rows.
Customer Objects
Existing Z and Y objects and configuration must be inspected before creating new objects.
An existing customer object may be:
reused;
called;
extended;
modified;
copied;
replaced;
regenerated; or
deleted
only when the selected implementation requires it.
Before modifying an existing object, inspect:
current source;
active status;
package;
callers;
consumers;
configuration references;
roles;
jobs;
forms;
workflows;
integrations;
generated dependencies;
concurrent branch changes; and
backward compatibility.
Preserve behaviour outside the approved scope.
Do not silently repurpose an existing object for a materially different function.
Implementation Manifest
For each requirement, create or update:
`implementation/<requirement-id>/implementation-manifest.json`
The manifest must validate against:
`docs/codex/SAP_MANIFEST_SCHEMA.json`
The manifest must include, where applicable:
repository snapshot and base commit;
relevant repository findings;
assumptions and automatic preflight resolvers;
repository objects;
complete source code;
exact configuration changes;
Git file changes;
integration objects;
security objects;
operational objects;
synchronization actions;
activation sequence;
transport assignment;
rollback and failure rules;
round-trip validation; and
requirement coverage.
If a section is not required, use an empty array.
Do not create artificial entries merely to populate a section.
Source-Code Completeness
Do not list a custom source-code object without complete source or deterministic generation instructions.
For created or changed ABAP objects, include complete definitions and implementations.
For every ABAP method, include:
visibility;
static or instance designation;
importing parameters;
exporting parameters;
changing parameters;
returning parameters;
raised exceptions; and
complete method body.
For modified objects, provide:
baseline repository path;
baseline content hash;
source patch;
complete resulting source; and
expected resulting hash.
The same completeness rule applies to CDS, DCL, RAP, UI5, JavaScript, TypeScript, Java, Groovy, SQLScript, integration scripts, service definitions, deployment descriptors, and other source artefacts.
Do not provide pseudocode.
Do not use incomplete comments such as:
implementation goes here;
apply business logic;
read relevant table;
call standard API;
configure as required;
source omitted; or
developer to complete.
Configuration
Inspect the configuration extract and identify exact rows whenever the repository contains enough information.
For every configuration change:
identify the table, view, or cluster;
identify the full business key;
record before-values;
record after-values;
preserve unrelated fields;
preserve unrelated rows;
identify the repository file;
identify the transport key;
synchronize the change;
reread the active SAP value;
re-export it; and
verify round-trip consistency.
Do not return generic instructions such as “find the applicable entries” when exact entries can be resolved from the repository.
Do not guess values that are available in repository data.
Physical Object Decomposition
Do not describe only high-level logical components.
Decompose each component into the actual physical objects needed to implement it, including generated and dependent objects.
Examples include:
packages;
classes;
interfaces;
exception classes;
programs;
includes;
function groups;
function modules;
enhancements;
BAdI implementations;
VOFM routines and generated includes;
message classes;
domains;
data elements;
structures;
tables;
table types;
indexes;
lock objects;
maintenance views;
table maintenance generators;
CDS entities;
DCL objects;
RAP objects;
services;
UI applications;
launchpad objects;
forms;
workflows;
integration objects;
jobs;
variants;
log objects;
authorization objects;
configuration rows;
transport keys; and
generated runtime artefacts.
Only include physical objects required by the selected implementation.
No Manual Completion
Do not include:
manual implementation steps;
manual configuration instructions;
review-only content;
approval steps;
unresolved placeholders;
alternative architectures;
optional objects that will not be deployed;
test scripts;
test cases;
manual test instructions; or
objects considered but not required.
Testing is handled separately unless a test artefact is explicitly required as a production runtime object.
Values such as `TBD`, `UNKNOWN`, `CUSTOMER_TO_SUPPLY`, and `DEVELOPER_TO_DECIDE` are prohibited.
Resolve missing values from the repository, SAP metadata, configuration, naming conventions, or automatic preflight checks. Abort with a deterministic error when safe resolution is impossible.
Git File Changes
List every repository file to create, update, delete, rename, or generate.
Preserve:
repository-relative paths;
file formats;
encoding;
line endings;
object metadata;
package references;
deterministic ordering;
generated-file ownership; and
synchronization conventions.
Do not edit generated files directly when a source object and generator own them.
Do not use temporary or sandbox paths in implementation manifests.
Synchronization and Activation
When implementation is requested, use this feedback loop:
Verify repository freshness.
Create a task branch when required by repository policy.
Apply repository changes.
Validate serialization and schema.
Synchronize into the SAP development system.
Generate dependent objects.
Run SAP syntax checks.
Activate repository objects.
Apply configuration.
Capture SAP errors.
Correct source or metadata automatically.
Repeat until successful or a non-retryable error occurs.
Verify active SAP objects and configuration.
Re-export changed SAP content.
Compare the export with intended repository content.
Resolve deterministic normalization differences.
Abort on unexplained differences.
Commit the final synchronized state.
Record the final commit SHA.
Associate the commit with the relevant transport requests.
Changing Git files alone does not complete the task.
Activation Order
Respect dependency order. In general:
Packages.
Domains.
Data elements.
Structures and tables.
Views, locks, and maintenance objects.
Message classes.
Interfaces and exception classes.
Data-access classes.
Business-logic classes.
Entry-point enhancements.
CDS and behaviour objects.
Services.
UI, forms, workflows, and integrations.
Generated objects.
Configuration.
Jobs and schedules.
Roles and assignments.
Transport release.
Target-system import and post-import generation.
Repository objects must be active before dependent configuration is applied.
Workbench transports must precede dependent customizing transports.
Idempotency
All implementation operations must be idempotent.
Use compatible operations such as:
`CREATE`;
`CREATE_OR_REUSE`;
`CREATE_OR_UPDATE`;
`UPSERT`;
`COPY`;
`COPY_AND_EXTEND`;
`GENERATE`;
`REGISTER`;
`ASSIGN`;
`ACTIVATE`;
`SYNCHRONIZE`;
`VERIFY`;
`DELETE`;
`REPLACE`; or
`RENAME`.
Repeated execution must:
avoid duplicate objects;
avoid duplicate configuration rows;
preserve unrelated fields;
preserve unrelated source;
compare active SAP and Git state;
update only approved sections; and
abort when safe merging is impossible.
Failure and Rollback
Every mandatory action must define:
failure code;
failure message;
retryability;
rollback rule;
dependent-action rule; and
partial-deployment prevention.
On mandatory failure:
abort;
revert uncommitted Git changes;
roll back uncommitted SAP changes where possible;
do not apply dependent configuration;
do not activate incomplete entry points;
do not release transports;
do not merge the task branch; and
return a deterministic failure code.
Do not leave a partially active SAP business process.
Clean Core
Prefer:
released APIs;
released CDS entities;
released extension points;
key-user extensibility where sufficient;
developer extensibility where required;
approved existing customer frameworks.
Avoid:
SAP modifications;
unreleased direct access when a released alternative exists;
duplicate APIs;
unnecessary persistence;
unnecessary custom frameworks; and
unnecessary in-core code.
When the approved requirement mandates a classic extension point, implement that mechanism rather than substituting an extension that cannot execute at the required runtime point.
Output Rules
When the task requests the implementation manifest:
return valid JSON only;
conform to `docs/codex/SAP_MANIFEST_SCHEMA.json`;
include no prose outside JSON;
include no Markdown outside JSON string values;
include no unresolved tokens;
include no test content;
include no manual steps;
ensure `object_count_summary.test_objects` is `0`;
ensure `object_count_summary.manual_steps` is `0`.
When the task requests implementation as well as manifest generation:
create the manifest first;
implement only the selected approved manifest;
update the manifest with actual paths, hashes, transport requests, activation outcomes, and round-trip results;
commit the final synchronized repository state.
