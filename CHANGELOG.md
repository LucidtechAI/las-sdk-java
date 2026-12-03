# Changelog 

## Version 4.0.1 - 2026-12-02

- Updated org.json:json to 20260814 (CVE-2022-45688, CVE-2023-5072, CVE-2026-59171)
- Updated org.apache.httpcomponents:httpclient to 4.5.14 (CVE-2020-13956)
- Replaced org.apache.commons:commons-io 1.3.2 with commons-io:commons-io 2.22.0 (CVE-2021-29425)
- Updated junit to 4.13.2 in tests (CVE-2020-15250)
- Published on JitPack as com.github.LucidtechAI:las-sdk-java instead of on Maven Central, see the README

## Version 4.0.0 - 2021-10-22

- Removed apiKey from Credentials

## Version 3.0.0 - 2021-10-14

- Removed all support for batches. Use datasets instead.
- Added UpdateDocumentOptions to updateDocument
- Added datasetId, groundTruth and retentionInDays to UpdateDocumentOptions

## Version 2.0.0 - 2021-08-31

- Bugfixes for List and Delete Options
- Added argument datasetId to ListDocumentsOptions 
- Added argument datasetId to DeleteDocumentsOptions
- Removed toList function from Options

## Version 1.2.0 - 2021-05-21

- Added createModel (POST /models)
- Added getModel (GET /models/:id)
- Added updateModel (PATCH /models/:id)
- Added updateBatch (PATCH /batches/:id)
- Added updateAppClient (PATCH /appClients/:id)

## Version 1.1.0 - 2021-05-04

- Added createAppClient (POST /appClients)
- Added listAppClients (GET /appClients)
- Added deleteAppClient (DELETE /appClients/:id)
- Added deleteAsset (DELETE /assets/:id)
- Added listBatches (GET /batches)
- Added deleteBatch (DELETE /batches/:id)
- Updated deleteDocuments (DELETE /documents) to use options including batchId, consentId, maxResults and nextToken 
- Added listLogs (GET /logs)
- Added deleteSecret (DELETE /secrets/:id)
- Updated CreateTransitionOptions to use dedicated types for DockerTransitionParameters and ManualTransitionParameters
- Added completedConfig to CreateWorkflowOptions 
- Updated CreateWorkflowOptions to use dedicated types for WorkflowErrorConfig and WorkflowCompletedConfig
