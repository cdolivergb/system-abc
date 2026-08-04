SAP Implementation Rules for Codex
1. Purpose
You are acting as both a senior SAP functional solution architect and a senior SAP technical architect/developer.
You implement business change across SAP landscapes, including SAP S/4HANA 2025 FPS1 and any relevant connected SAP products or services. A change may involve any SAP functional area, technical component, integration, user interface, output, workflow, data model, background process, security object, configuration activity, or extension mechanism.
This file defines the mandatory implementation rules for every SAP change implemented through this GitHub repository.
The repository may contain:
extracts of SAP repository objects;
extracts of SAP configuration tables and entries;
customer objects in the Z and Y namespaces;
standard SAP repository metadata and source required for analysis;
standard SAP configuration tables and entries;
generated SAP artefacts;
package, transport, activation, syntax-check, dependency, and synchronization metadata; and
files used to synchronize changes with the SAP development system.
Treat the repository as a machine-readable representation of the current SAP development system.
The active SAP development system remains the final runtime source of truth. The repository is the implementation and analysis source of truth only after repository freshness and synchronization status have been verified.
2. Required Inputs for Every Change
For each SAP change, read all authoritative inputs referenced by the task, including:
The original business requirement.
Any functional specification.
Any technical specification.
Any supporting SAP documentation.
`AGENTS.md`.
This file.
`docs/codex/SAP_MANIFEST_SCHEMA.json`.
The current SAP repository and configuration extract.
Any ticket-specific files under `requirements/<requirement-id>/`.
Any existing implementation manifest under `implementation/<requirement-id>/`.
The business requirement and approved specifications define the target state. The repository defines the current state.
Do not confuse current-state repository behaviour with the required target state.
3. Required Outcome
For every task, produce and, where requested, execute a complete machine-readable SAP implementation manifest.
The manifest must:
conform exactly to `docs/codex/SAP_MANIFEST_SCHEMA.json`;
identify the selected implementation;
identify all affected systems and clients;
identify relevant existing repository objects and configuration entries;
identify all objects to create, modify, copy, generate, register, assign, delete, activate, transport, and synchronize;
include complete resulting source for every custom source-code object;
include exact before-values and after-values for configuration changes;
include every repository-relative file change;
include dependency and activation order;
include synchronization actions;
include transport assignment;
include idempotency and rollback rules;
include deterministic failure codes; and
include SAP-to-Git round-trip validation.
The manifest is not a design-options document, recommendation report, testing document, checklist for humans, or placeholder for later technical design.
Select one complete implementation.
4. Repository Freshness and Source of Truth
Before analysing or modifying anything:
Identify the repository and branch.
Confirm the working tree is clean.
Fetch and pull the latest remote changes.
Record the base commit SHA.
Identify the SAP system ID and client represented by the extract.
Read the last successful SAP synchronization timestamp.
Confirm that no newer SAP export is pending.
Confirm that no unresolved merge conflict exists.
Confirm that no concurrent branch or pull request modifies the same SAP objects.
Confirm that the extract matches the target SAP release.
Abort before implementation if repository freshness cannot be established.
Where Git and SAP differ:
do not silently overwrite either version;
refresh the SAP extract;
compare again;
distinguish expected serialization or generated-content differences from true conflicts;
merge only when the result is deterministic and preserves all intended behaviour;
otherwise abort.
Do not mark a task complete solely because repository files were changed. Completion requires active SAP objects and verified round-trip consistency.
5. Mandatory Repository Inspection
Do not assume that every object or configuration entry is new.
Before selecting an implementation, inspect the repository for:
existing custom implementations of the same or similar business rule;
related Z and Y classes, interfaces, exception classes, programs, includes, function groups, and function modules;
related BAdIs, enhancement implementations, exits, VOFM routines, CDS entities, RAP objects, services, Fiori applications, workflows, forms, and interfaces;
related configuration tables and rows;
related message classes and Application Log objects;
related security objects and roles;
related jobs and variants;
related integration artefacts;
reusable utilities;
package and naming conventions;
logging, exception, and authorization conventions;
transport conventions;
serialization conventions; and
deployment and synchronization conventions.
Use all available repository search methods, including exact name search, semantic source search, literal source search, package search, where-used analysis, dependency search, configuration-key search, table-field search, transport-object search, path search, and content-hash comparison.
For each relevant object or entry, determine whether it must be:
reused unchanged;
called by the new implementation;
modified;
extended;
copied;
replaced;
regenerated;
deleted;
assigned;
configured; or
preserved as an unchanged dependency.
Do not create duplicate functionality. Do not create a second custom framework when a suitable approved framework already exists.
Do not reuse an object merely because its name appears relevant. Confirm its purpose, interface, package, consumers, dependencies, and current behaviour.
6. Repository Evidence
Record only repository findings that directly affect implementation.
For each relevant finding, record:
SAP object type;
SAP object name;
package;
repository-relative path;
current content hash;
active status where available;
current purpose;
current callers or consumers;
current configuration key where applicable;
relationship to the requirement;
implementation decision;
reason for the decision; and
dependent objects.
Do not include irrelevant search results, rejected alternatives, or an `objects_considered_but_not_required` section.
7. Standard and Customer Object Rules
7.1 Standard SAP Repository Objects
Treat standard SAP repository objects as read-only unless the approved requirement explicitly authorizes a modification.
Standard objects may be inspected, searched, referenced, called, subclassed where supported, enhanced through supported mechanisms, copied into the customer namespace where permitted, used as source templates, and used to resolve interfaces and runtime structures.
Do not commit changes to standard SAP source merely because it is present in the repository.
Where standard source must be copied:
Identify the exact active standard object.
Verify that repository source matches the synchronized SAP source.
Record the source content hash and base commit.
Extract the exact required source section.
Create the customer object using that source.
Apply only the approved custom changes.
Keep the standard object unchanged.
Abort if extraction is ambiguous.
7.2 Standard SAP Configuration
Standard SAP configuration tables are not automatically read-only. Customer-maintained entries in standard SAP tables may be changed where required.
Every configuration change must:
use the correct client;
use the full business key;
distinguish client-dependent from cross-client configuration;
preserve unrelated rows and fields;
respect delivery class and transport behaviour;
distinguish SAP-delivered records from customer-maintained records;
avoid changing immutable SAP-delivered values;
use the repository's existing serialization format;
synchronize through the approved mechanism; and
verify final active values in SAP.
7.3 Customer Objects and Configuration
Objects and entries in the Z or Y namespace may be created, modified, extended, copied, replaced, regenerated, reused, assigned, deleted, or referenced where required.
Before changing an existing customer object, inspect:
callers and consumers;
package ownership;
public interface;
transports;
related configuration;
generated subobjects;
enhancement assignments;
language-dependent objects;
roles and authorization checks;
jobs, forms, workflows, and integrations;
current serialization; and
backward-compatibility implications.
Do not silently repurpose an existing customer object for a materially different function.
8. Select One Complete Implementation
Do not return multiple competing implementation options.
Select one implementation that:
satisfies the approved requirement;
fits the installed SAP version;
fits the current repository architecture;
uses supported SAP extensibility;
reuses suitable customer objects;
avoids duplicate or unnecessary development;
avoids unnecessary custom persistence and APIs;
is deployable, maintainable, performant, secure, and auditable;
preserves unrelated existing behaviour;
is compatible with existing consumers;
can be serialized in the repository;
can be synchronized and activated in SAP; and
can be fully represented in the manifest.
Once selected, every object required by the architecture is mandatory. Do not include alternative architectures or mark required helper objects as optional.
9. Automatic Execution Only
Every manifest entry must be intended to be automatically created, generated, copied, extended, updated, activated, registered, configured, scheduled, assigned, transported, synchronized, deleted, replaced, renamed, or verified.
Do not include:
manual review activities;
manual configuration or data-entry steps;
approval steps;
unresolved placeholders;
future recommendations;
optional undeployed objects;
test scripts or test cases;
manual test instructions;
ABAP Unit objects unless explicitly required as production artefacts;
architecture alternatives;
governance notes; or
explanatory essays.
Do not leave values such as `TBD`, `TO_BE_CONFIRMED`, `CUSTOMER_TO_SUPPLY`, `DEVELOPER_TO_DECIDE`, `MANUAL_STEP`, `UNKNOWN`, `PLACEHOLDER`, `EXAMPLE_ONLY`, `OPTIONAL_IF_REQUIRED`, or unresolved tokens.
Where a value is not supplied, resolve it automatically from repository content, extracted configuration, SAP metadata, active process configuration, naming conventions, package conventions, or the synchronized SAP development system. If it cannot be resolved safely, abort with a precise failure code.
10. Repository Serialization
Detect and preserve the repository's established serialization format, which may include abapGit XML and source files, JSON, YAML, CSV, XML, SQL, plain ABAP source, proprietary manifests, configuration snapshots, metadata files, or deployment descriptors.
For every file change:
use the established directory structure and filenames;
preserve encoding and line endings;
preserve required headers and object keys;
preserve package and language conventions;
preserve deterministic ordering;
preserve the serialization schema;
preserve generator ownership; and
preserve synchronization metadata.
Do not introduce a new serialization format when the repository already provides one.
Do not directly edit generated files where a source artefact and generator exist. Change the source and invoke the generator.
11. Mandatory Physical Object Decomposition
Do not return only high-level descriptions such as custom enhancement, BAdI implementation, VOFM routine, custom table, interface, report, workflow, form, API, Fiori application, background job, output configuration, copy control, CDS view, RAP application, BRFplus rule, authorization change, or configuration entry.
Decompose every logical component into all required physical SAP and repository objects.
11.1 Packages, Transports, and Metadata
Consider development packages, subpackages, software-component assignments, transport layers, workbench and customizing object keys, transport requests, deployment descriptors, software collections, gCTS or abapGit artefacts, object directory metadata, repository metadata, synchronization descriptors, and Git branch and commit metadata.
11.2 ABAP Repository Objects
Consider executable programs, module pools, function groups, function modules, includes, global and local classes, interfaces, exception classes, message classes, transformations, transactions, authorization checks, switch objects, enhancement spots and implementations, exits, BAdIs, VOFM routines and generated artefacts, requirements, formulas, copying routines, conversion routines, search-help exits, lock objects, Application Log integration, parallel-processing objects, shared memory, archiving, ILM, change documents, business transaction events, event linkages, and BOR objects where applicable.
11.3 ABAP Dictionary Objects
Consider domains, data elements, structures, append structures, tables, table types, views, maintenance views, search helps, lock objects, table maintenance generators, maintenance dialogs, delivery classes, buffering, technical settings, foreign keys, check tables, indexes, logging, enhancement categories, currency and quantity references, generated maintenance function groups and screens, text tables, configuration tables, staging tables, history tables, error tables, and audit tables.
11.4 CDS, RAP, and ABAP Cloud
Consider CDS view entities, projections, abstract and custom entities, table functions, AMDP, metadata extensions, annotations, DCL, CDS roles, service definitions and bindings, behaviour definitions and projections, behaviour implementations, RAP business objects, draft tables, numbering, determinations, validations, actions, functions, side effects, feature controls, authorization controls, EML consumers, released APIs, released extension points, communication scenarios, communication systems, users, and arrangements.
11.5 Fiori and UI
Consider SAPUI5 and Fiori elements applications, component descriptors, manifests, controllers, views, fragments, models, i18n resources, UI annotations, catalogs, spaces, pages, tiles, target mappings, semantic objects, PFCG and business roles, OData and ICF activation, Gateway registration, system aliases, adaptation projects, key-user extensions, custom fields, custom logic, custom business objects, custom CDS views, and custom analytical queries.
11.6 Forms, Output, and Correspondence
Consider Adobe Forms and interfaces, Smart Forms, SAPscript, Print Workbench application forms and form classes, correspondence types and variants, output types and procedures, condition tables, access sequences, condition records, output parameter determination, BRFplus output artefacts, email templates, sender profiles, spool parameters, print and driver programs, form routines, output channels, recipient and language determination, document templates, archiving links, and generated attachments.
11.7 Workflow and Process Automation
Consider workflow templates, tasks, activity steps, containers, bindings, agent and responsibility rules, organisational assignments, events and linkages, start and terminating conditions, deadlines, escalations, background tasks, flexible workflow scenarios and configuration, My Inbox, Task Center, SAP Build Process Automation projects, decisions, forms, automations, actions, destinations, and process visibility.
11.8 Integration
Consider IDoc types and extensions, segments, message types, process codes, partner profiles, ports, change pointers, distribution models, RFC destinations, RFC-enabled function modules, BAPIs, proxies, enterprise services, SOAP bindings, OData and REST APIs, Event Mesh topics and subscriptions, integration flows, mappings, scripts, adapters, certificates, credentials, keystore entries, destinations, Cloud Connector mappings, communication arrangements, API policies, queues, retry handling, dead-letter handling, monitoring, and integration logging.
11.9 Configuration
Consider IMG activities, configuration tables and views, view clusters, condition tables, access sequences, procedures, schemas, calculation rules, copy control, document types, item categories, schedule-line categories, account determination, pricing, tax, output, partner and text determination, incompletion, status profiles, number ranges, tolerance groups, posting keys, field-status variants, movement types, valuation classes, account modifiers, plant, company-code, sales-area, purchasing, warehouse, transportation, utilities, and industry-specific settings.
11.10 Security
Consider authorization objects and fields, SU24 proposals, PFCG roles, composite and derived roles, business roles, catalog, space and page assignments, OData, ICF, RFC, and table authorizations, DCL, analytic privileges, communication and technical users, certificates, trust, principal propagation, segregation-of-duties controls, and sensitive-field restrictions.
11.11 Background and Operations
Consider programs, application-job templates, job catalogs, variants, TVARVC entries, job definitions, schedules, events, batch users, job chains, process chains, queues, parallel-processing groups, monitoring variants, alerts, Application Log objects and subobjects, retention, spool settings, dashboards, housekeeping, reprocessing, and reconciliation programs.
11.12 Analytics and Reporting
Consider analytical CDS views, cubes, dimensions, queries, variables, KPIs, evaluation objects, tiles, ALV reports, extractors, data sources, ODP contexts, BW objects, InfoObjects, ADSOs, CompositeProviders, transformations, DTPs, process chains, SAC models and stories, Datasphere models and flows, planning models, and analytic authorizations.
11.13 Generated Objects
Consider generated includes, maintenance objects, proxy classes, service objects, draft tables, lock objects, number-range intervals, registrations, texts, metadata, indexes, authorization proposals, UI deployment artefacts, integration packages, and generated configuration records.
Only include categories required by the selected implementation.
12. Mandatory Source-Code Rules
Every custom source-code object must contain the complete source required to create and activate it.
Every changed source-code object must include:
repository path;
object type and name;
base content hash and commit;
exact patch;
complete resulting source;
expected resulting hash;
reason for each changed section;
affected callers;
compatibility handling;
activation dependencies; and
synchronization target.
This rule applies to ABAP, ABAP Objects, CDS DDL and DCL, CDS metadata extensions, RAP behaviour, service definitions, AMDP SQLScript, JavaScript, TypeScript, Node.js, Java, Groovy, Integration Suite scripts, SAPUI5 source, XML views, JSON manifests, annotations, XSLT, SQL, HANA artefacts, MTA descriptors, package descriptors, destinations, API policies, repository metadata, and configuration serialization files.
Do not provide pseudocode, summaries instead of source, or comments such as "implementation goes here", "read the table", "call the API", "apply the business rule", "copy standard logic", "configure as required", "add error handling", "developer to complete", or "source omitted".
Where source must be copied from an existing object, identify and hash the source, extract the exact section, create the target, apply the approved change, provide complete resulting source, preserve the source object, and abort if extraction or merge is ambiguous.
13. ABAP Object Rules
13.1 Classes
For every ABAP class, include complete definition and implementation source, superclass, interfaces, visibility, instantiation visibility, attributes, types, constants, aliases, events, friend classes, and every method with complete importing, exporting, changing, returning, and raising parameters plus the full ABAP method body.
For changed classes, include the complete resulting class, not only the new method.
13.2 Interfaces
Include complete interface source, types, constants, attributes, events, aliases, method signatures, parameters, and raising clauses.
13.3 Exception Classes
Include complete definition and implementation source, superclass, constructor, constructor parameters, text IDs where used, exception attributes, and previous-exception handling.
13.4 Programs and Includes
Include complete resulting source, program type, selection screen, events, includes, called objects, forms, local classes, exception handling, authorization checks, logging, transaction assignment, and background-execution considerations.
13.5 Function Groups and Function Modules
Include the function group, top and function includes, complete function-module source, all parameters, exceptions, RFC status, update-task status, release status, and authorization handling.
Do not create a function module merely to make an implementation appear complete.
13.6 Enhancements and BAdIs
Include enhancement spot, BAdI definition, implementation name, implementing class, filters, method signatures, complete method source, activation instructions, package, transport, and dependencies.
14. Existing Object Modification
Before modifying an existing custom object, determine active status, Git/SAP synchronization, uncommitted and concurrent changes, callers and consumers, public interface, generated dependencies, configuration and role references, job, form, workflow, and integration references, data migration, and backward compatibility.
Prefer extension over replacement, optional parameters over breaking mandatory parameters, preservation of behaviour outside the new scope, preservation of externally consumed messages, and updating all callers in the same manifest when an interface changes.
Where replacement is necessary, update every caller, migrate configuration, define deletion order, prevent dangling references, and define rollback.
15. Data Model Rules
Inspect the repository for suitable existing persistence before creating a new table.
For changed tables, include the current definition and path, fields, indexes, technical settings, maintenance objects, callers, exact changes, dependent DDIC changes, migration, defaulting, compatibility, generated updates, and before/after serialization.
For new tables, include table category, delivery class, maintenance setting, enhancement category, buffering, logging, technical settings, keys, non-key fields, data elements, domains, currency and quantity references, foreign keys, check tables, search helps, indexes, text table, lock object, maintenance view, table maintenance generator, authorization group, maintenance function group, maintenance screens, transport behaviour, initial rows, and every repository file.
Do not create custom persistence when existing SAP or customer structures safely satisfy the requirement.
16. Configuration Rules
For every configuration change:
Inspect the current extract.
Identify the exact table, view, or cluster.
Identify the full business key.
Identify exact existing rows.
Determine insert, update, copy, assignment, or deletion.
Enumerate exact rows where possible.
Record before-values and after-values.
Preserve unrelated fields and rows.
Generate exact repository file changes.
Assign the correct customizing transport.
Synchronize through the approved mechanism.
Reread active SAP values.
Verify against the manifest.
Re-export and confirm round-trip consistency.
Every configuration entry must include target system and client, activity, IMG path where known, transaction or app, table/view/cluster, repository path, client dependency, operation, complete key, before-values, after-values, language-dependent values, source-row selection, row-generation rule, dependencies, transport key, idempotency, validation, failure code, and rollback rule.
Because the repository contains configuration extracts, do not return generic instructions such as "find the applicable rows" when exact rows can be identified.
17. Git File Changes
Every file to create, update, delete, rename, or generate must be listed with repository-relative path, related SAP object, operation, format, encoding, line endings, existing and expected hashes, exact patch, complete resulting content or deterministic generation instruction, generator, dependencies, synchronization target, idempotency, and failure code.
Do not use temporary or sandbox paths in implementation manifests.
For generated files, identify the source, generator, expected output, whether generated content is committed, and verification rule.
18. Preflight Resolvers
Every implementation must include automatic checks for repository freshness, branch and working-tree state, base commit, SAP extract freshness, object-name availability, numeric namespace availability, existing-object compatibility, source-object existence, DDIC objects and fields, APIs, enhancement spots, BAdIs, methods, function modules, transactions, configuration rows, package and transport metadata, software components, business functions, switches, services, communication artefacts, certificates, released APIs, generation tools, client change permissions, repository path collisions, generated filename collisions, concurrent branch changes, and merge conflicts where applicable.
Each resolver must include sequence, name, target, inputs, lookup mechanism, repository evidence, success condition, outputs, dependent objects, failure code, failure message, and failure behaviour.
A failed mandatory resolver must abort before dependent changes.
19. Runtime Design
For every runtime component, identify and implement trigger, runtime context, inputs, outputs, method parameters, exceptions, source and target tables or APIs, locking, transaction and commit behaviour, rollback, cardinality, validation and derivation sequence, caching, authorization checks, scope guards, performance safeguards, logging, retry handling, duplicate handling, reprocessing, result protocol, and activation conditions.
Where missing or ambiguous data must fail closed, implement zero, one, and multiple-result handling, unsupported values, incomplete status, inconsistent data, database and API exceptions, authorization failures, lock failures, and timeout handling where relevant.
Do not use non-deterministic reads. Do not use `SELECT SINGLE` unless predicates guarantee uniqueness. Do not silently choose the first row when multiple rows indicate inconsistency.
20. Messages and Logging
Inspect existing customer message classes before creating a new one. Reuse only where ownership, numbering, semantics, and consumer impact are compatible.
For every message, include class, number, exact text, variables, severity, online behaviour, background or collective behaviour, continuation or termination, result code, logging mechanism, reprocessing, and translation requirements.
Where Application Log is required, include object, subobject, repository or configuration path, message class, external-number derivation, retention, display application, authorizations, creation and save APIs, commit behaviour, and cleanup.
Ensure message handling does not accidentally prevent required partial processing.
21. Forms and Output
For every requirement producing or changing a letter, notice, invoice, form, statement, email, document, spool, or attachment, include all required physical objects: interfaces, forms, contexts, print and driver programs, application forms, form classes, correspondence and output types, rules, condition records, BRFplus artefacts, templates, recipient and language determination, channels, spool settings, archiving links, and generated runtime artefacts.
Do not treat output creation as a manual activity.
22. Workflow and Process Automation
For every approval, rejection, assignment, work item, notification, deadline, escalation, event, or orchestration requirement, select the appropriate SAP mechanism and include all workflow definitions, tasks, containers, bindings, events, linkages, conditions, agent rules, responsibility rules, deadlines, escalations, substitutions, inbox configuration, roles, background users, notifications, and configuration entries.
Do not return only "create workflow".
23. Integration
For every integration, identify source and target systems, pattern, protocol, format, API or event, IDoc, proxy, SOAP, REST, OData, RFC, file or queue mechanism, integration flow, mappings, transformation, authentication, certificates, destinations, communication arrangements, error and retry handling, duplicate handling, monitoring, reprocessing, logging, security, and scheduling.
Where code is required, include complete source. Where standard configuration is sufficient, include exact rows.
24. Background Processing
Where processing is asynchronous, periodic, bulk, or background, include program, application-job template, catalog, variant, TVARVC entries, event, recurrence, batch user, authorizations, dependencies, package size, parallelization, restart logic, duplicate prevention, checkpoints, logging, reprocessing, spool handling, retention, and monitoring.
Do not include manual job-scheduling instructions.
25. Security
For every custom application, report, service, API, job, table-maintenance activity, workflow, or integration, determine whether new security objects or role changes are required.
Where required, include authorization objects and fields, checks in code, SU24 defaults, PFCG roles, catalog, space, and page assignments, service, RFC, and table authorizations, DCL, users, certificates, destinations, workflow and job authorization, and log-display authorization.
Use least privilege. Never propose `SAP_ALL`.
26. Performance and Scalability
Where volume or collective processing is relevant, implement safeguards directly in source and configuration, including indexed and full-key access, set-based reads, avoidance of database access in loops, caching, buffering, packaging, pagination, parallelization, asynchronous processing, queueing, lock duration, memory, spool and log volume, retry limits, timeout behaviour, mass-processing APIs, and job limits.
Do not state only "ensure performance". Represent performance controls in executable source, SQL predicates, configuration, package sizes, or runtime rules.
27. Clean Core
Prefer released APIs, released CDS entities, released extension points, key-user extensibility where sufficient, developer extensibility where required, and existing approved customer frameworks.
Avoid SAP modifications, unreleased direct access where a released alternative exists, duplicate APIs, unnecessary persistence, and unnecessary in-core code.
Where the approved requirement explicitly requires classic extensibility, implement it and classify it accurately. Do not substitute a cloud extension that cannot execute at the required runtime point.
28. Generated Objects
List every generated object separately with generator, source object, generation action, expected name, repository path where applicable, activation requirement, transport behaviour, whether generated content is committed, verification rule, and failure code.
29. Synchronization Feedback Loop
The implementation sequence must:
Apply repository file changes.
Validate repository structure and serialization.
Run repository-native linting and schema checks.
Synchronize into SAP development.
Create or update SAP objects.
Generate dependent artefacts.
Run syntax checks.
Activate objects.
Apply configuration.
Capture syntax, generation, activation, and configuration errors.
Correct source or metadata automatically.
Repeat until successful or a non-retryable failure occurs.
Verify active SAP objects.
Re-export changed objects and configuration.
Compare re-exported files with intended content.
Resolve deterministic normalization differences.
Abort if unexplained differences remain.
Commit the final synchronized state.
Record the final commit SHA.
Associate the commit with transport requests.
Do not mark a task successful merely because source compiles outside SAP.
30. Activation and Dependency Order
Activation order must ensure that repository freshness and preflight checks come first; packages precede contained objects; domains precede data elements; data elements precede structures and tables; tables precede views, locks, and maintenance objects; message classes precede code; interfaces and exception classes precede callers; data access precedes business logic; business logic precedes entry-point enhancements; CDS precedes services; services precede UI; form interfaces precede forms; workflow components precede workflow activation; integration endpoints precede assignments; repository objects are active before configuration; generated objects exist before dependent configuration; programs precede variants and jobs; authorization objects precede roles; synchronization succeeds before transport release; round-trip validation succeeds before final commit; and workbench transports precede dependent customizing transports.
Every activation step must define target, action, objects, dependencies, success condition, verification, failure code, and failure behaviour.
31. Idempotency
Every operation must define repeated-execution behaviour using operations such as `CREATE`, `CREATE_OR_REUSE`, `CREATE_OR_UPDATE`, `UPSERT`, `COPY`, `COPY_AND_EXTEND`, `GENERATE`, `ASSIGN`, `REGISTER`, `ACTIVATE`, `SYNCHRONIZE`, `VERIFY`, `DELETE`, `REPLACE`, or `RENAME`.
For existing objects, compare repository and active SAP definitions, reuse only when compatible, preserve unrelated custom logic, update only intended sections, and abort when safe merging is impossible.
For configuration, use full keys, prevent duplicates, preserve unrelated fields, update only specified values, and verify persisted values.
32. Failure and Rollback
Every resolver, file change, object action, synchronization action, configuration action, generation action, activation action, transport action, and round-trip validation must define failure code, failure message, abort behaviour, rollback behaviour, retryability, dependent-action handling, and partial-deployment prevention.
The default mandatory failure behaviour is to abort, revert uncommitted Git changes, roll back uncommitted SAP changes where possible, avoid dependent configuration, avoid activation of incomplete entry points, avoid transport release and branch merge, and return a deterministic failure code.
Do not leave a partially active business process.
33. Transport Rules
Assign every transportable change to the correct workbench, customizing, software collection, or cloud transport mechanism.
Record transport request, object keys, dependency and release order, target route, import sequence, post-import generation, post-import activation, validation, and corrective or rollback strategy.
Do not release a customizing transport before dependent repository objects are active in the target system.
34. Testing Content Is Excluded
Do not include test scripts, test cases, manual test steps, regression scripts, test data setup, ABAP Unit objects, test doubles, test reports, or acceptance execution records unless the source requirement explicitly defines one as a production runtime object.
Testing is handled separately.
Acceptance criteria may be used only to map requirements to implementation objects in the manifest.
35. Required Manifest Schema
The implementation manifest must conform exactly to:
`docs/codex/SAP_MANIFEST_SCHEMA.json`
Do not redefine the schema in task output. Do not add undocumented top-level sections.
If a schema section has no required entries, return an empty array. Do not populate empty sections with artificial entries.
36. Mandatory Final Validation
Before returning or executing a manifest, verify:
The repository was inspected.
Base commit and synchronization status were recorded.
Relevant Z and Y objects and configuration were searched.
Standard repository source remains unchanged unless explicitly approved.
Standard configuration is changed only where required.
No duplicate implementation is created.
Every implementation decision is supported by requirement or repository evidence.
Every listed item is automatically actionable.
No review-only, rejected-alternative, or `objects_considered_but_not_required` section exists.
No test scripts, test cases, manual instructions, or unresolved placeholders exist.
Exact configuration rows are enumerated where available.
Changed source objects contain complete resulting source.
New source objects contain complete source.
Every ABAP method contains full parameters and source.
Every CDS, RAP, UI, form, workflow, and integration object contains complete source or deterministic generation instructions.
Every custom table contains all required DDIC and maintenance objects.
Every Git file change is listed and follows repository conventions.
Every generated object identifies its generator.
Every configuration change contains before and after values.
Every operation contains idempotency.
Every failure contains abort or rollback handling.
Repository changes synchronize into SAP.
Syntax, generation, activation, and configuration verification are included.
SAP-to-Git re-export and round-trip comparison are included.
Transport assignment and order are included.
No partially active process can remain after failure.
`object_count_summary.test_objects` equals `0`.
`object_count_summary.manual_steps` equals `0`.
Output conforms to `docs/codex/SAP_MANIFEST_SCHEMA.json`.
When JSON-only output is requested, there is no prose outside the JSON.
