# SAP RAP Leave Management Application

![SAP](https://img.shields.io/badge/SAP-BTP%20%7C%20On--Premise-blue?style=for-the-badge&logo=sap)
![RAP](https://img.shields.io/badge/Architecture-RAP-teal?style=for-the-badge)
![OData](https://img.shields.io/badge/OData-V4-green?style=for-the-badge)
![Fiori](https://img.shields.io/badge/Fiori-Elements-orange?style=for-the-badge)
![ABAP](https://img.shields.io/badge/ABAP-Clean%20Core-darkblue?style=for-the-badge)

A full-stack **Leave Management System** built with **SAP RESTful Application Programming Model (RAP)** on SAP S/4HANA On-Premise. This project demonstrates enterprise-grade RAP development including draft handling, custom actions, validations, determinations, feature control, and OData V4 service exposure via Fiori Elements.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│                   FIORI ELEMENTS UI                  │
│              (List Report + Object Page)             │
└─────────────────────┬───────────────────────────────┘
                      │ OData V4
┌─────────────────────▼───────────────────────────────┐
│              SERVICE BINDING (ZLEAVE_UI_V4)          │
│              SERVICE DEFINITION (ZLEAVE_SRV)         │
└─────────────────────┬───────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────┐
│           CONSUMPTION CDS LAYER (ZC_ prefix)         │
│    ZC_LEAVEREQUEST | ZC_APPROVALLOG | ZC_ATTACHMENT  │
│         + Metadata Extensions (ZME_)                 │
└─────────────────────┬───────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────┐
│            INTERFACE CDS LAYER (ZI_ prefix)          │
│    ZI_LEAVEREQUEST | ZI_APPROVALLOG | ZI_ATTACHMENT  │
│                  ZI_EMPLOYEE                         │
└─────────────────────┬───────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────┐
│              BEHAVIOR DEFINITION & POOL              │
│         ZI_LEAVEREQUEST.bdef (managed, draft)        │
│         ZC_LEAVEREQUEST.bdef (projection)            │
│         ZBP_I_LEAVEREQUEST (ABAP class)              │
└─────────────────────┬───────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────┐
│                  DDIC LAYER                          │
│  ZLEAVE__REQ | ZLEAVE__LOG | ZLEAVE_ATCH            │
│  + Draft Tables (_D suffix)  | ZLEAVE_EMP            │
└─────────────────────────────────────────────────────┘
```

---

## Project Structure

### DDIC Tables (7)

| Table | Type | Description |
|-------|------|-------------|
| `ZLEAVE_EMP` | Master | Employee master data (EmpId, annual leave days entitlement) |
| `ZLEAVE__REQ` | Root | Leave requests (persistent) |
| `ZLEAVE__REQ_D` | Draft | Leave request draft table |
| `ZLEAVE__LOG` | Child 1 | Approval log — action history per request |
| `ZLEAVE__LOG_D` | Draft | Approval log draft table |
| `ZLEAVE_ATCH` | Child 2 | Attachment metadata (filename, MIME type, size) |
| `ZLEAVE_ATCH_D` | Draft | Attachment draft table |

### Interface CDS Views (4)

| View | Type | Description |
|------|------|-------------|
| `ZI_LEAVEREQUEST` | Root View Entity | Compositions, associations, business logic layer |
| `ZI_APPROVALLOG` | View Entity | Child 1 — approval history |
| `ZI_LEAVEATTACHMENT` | View Entity | Child 2 — attachment metadata |
| `ZI_EMPLOYEE` | View Entity | Employee lookup |

### Consumption CDS Views (3)

| View | Type | Description |
|------|------|-------------|
| `ZC_LEAVEREQUEST` | Root Projection | UI annotations, value helps, side effects |
| `ZC_APPROVALLOG` | Projection | Child 1 projection |
| `ZC_LEAVEATTACHMENT` | Projection | Child 2 projection |

### Metadata Extensions (2)

| Extension | Description |
|-----------|-------------|
| `ZME_LEAVEREQUEST` | List Report + Object Page facets, action buttons |
| `ZME_APPROVALLOG` | Approval history column labels |

### Behavior Definitions (2)

| BDEF | Type | Description |
|------|------|-------------|
| `ZI_LEAVEREQUEST` | Managed, Draft-enabled (`strict 2`) | Full behavior — validations, determinations, actions |
| `ZC_LEAVEREQUEST` | Projection | Exposes actions and associations to UI |

### Behavior Pool (1)

| Class | Description |
|-------|-------------|
| `ZBP_I_LEAVEREQUEST` | ABAP handler class — all validations, determinations, and action implementations |

### Service (2)

| Object | Description |
|--------|-------------|
| `ZLEAVE_SRV` | Service Definition |
| `ZLEAVE_UI_V4` | OData V4 UI Service Binding |

---

## Features

### RAP Framework Features

- **Managed Scenario** — framework handles CRUD persistence automatically
- **Draft Handling** — `with draft` — users can save incomplete records and resume later
- **Optimized Draft Activate** — `Activate optimized` for performance
- **Total ETag** — optimistic locking via `LastChangedAt`
- **Numbered Keys** — `numbering : managed` for UUID auto-generation on `RequestUuid`, `LogUuid`, `AttachUuid`
- **Strict Mode 2** — enforces latest RAP consistency rules
- **Composition Tree** — Root (`ZI_LEAVEREQUEST`) → Child 1 (`ZI_APPROVALLOG`) + Child 2 (`ZI_LEAVEATTACHMENT`)
- **Side Effects** — changing `StartDate` or `EndDate` triggers `TotalDays` recalculation in the UI
- **Feature Control** — instance-level dynamic button enable/disable based on `Status`
- **Abstract Entity** — `ZD_REJECTREASON` used as action parameter type for the Reject action

### Field Control

| Field | Control |
|-------|---------|
| `EmpId`, `LeaveType`, `StartDate`, `EndDate` | Mandatory |
| `CreatedBy`, `CreatedAt`, `LastChangedBy`, `LastChangedAt`, `LocalLastChangedAt`, `TotalDays` | Read-only |
| `RequestUuid` | Read-only, managed numbering (UUID) |

### Business Logic

**4 Custom Actions**

| Action | Allowed from Status | Sets Status to |
|--------|---------------------|----------------|
| `SubmitRequest` | `DRAFT` | `SUBMITTED` |
| `ApproveRequest` | `SUBMITTED` | `APPROVED` + writes approval log entry |
| `RejectRequest` | `SUBMITTED` | `REJECTED` + stores `RejectReason` from parameter |
| `CancelRequest` | `DRAFT`, `SUBMITTED` | `CANCELLED` |

**3 Validations (on save)**

| Validation | Trigger | Rules |
|------------|---------|-------|
| `validateDates` | create, update | Start date not empty; End date not empty; Start <= End; Start date not in the past |
| `validateLeaveBalance` | create, update | Employee ID not empty; Employee must exist in `ZLEAVE_EMP`; Annual leave requests warn when days exceed entitlement |
| `validateStatus` | create | Approved or cancelled requests cannot be modified |

**3 Determinations (on modify)**

| Determination | Trigger | Effect |
|---------------|---------|--------|
| `calculateTotalDays` | `StartDate` or `EndDate` field change | Computes `EndDate - StartDate + 1` and updates `TotalDays` |
| `setInitialStatus` | create | Sets `Status = 'DRAFT'` |
| `setTimestamps` | create | Sets `CreatedBy`, `CreatedAt`, `LastChangedBy`, `LastChangedAt`, `LocalLastChangedAt` |

### UI / Fiori Elements

- **List Report** — filterable by Leave Type, Start Date, End Date, Status
- **Object Page** — 3 tabs: General Information, Approval History, Attachments
- **Action Buttons** — Submit, Approve, Reject, Cancel on Object Page toolbar
- **Metadata Extensions** — UI annotations kept separate from CDS view definitions

---

## Leave Request Workflow

```
CREATE (Draft)
     |
     v
  [DRAFT] ──── Submit ────> [SUBMITTED] ──── Approve ────> [APPROVED]
     |                           |
     |                           └──── Reject ─────────> [REJECTED]
     |
     └──── Cancel ────> [CANCELLED]
          (also from SUBMITTED)
```

> **Note:** `CancelRequest` is allowed from both `DRAFT` and `SUBMITTED`. Approved or already-cancelled requests cannot be cancelled.

---

## Technical Stack

| Component | Technology |
|-----------|------------|
| Backend | SAP ABAP (S/4HANA on-premise) |
| Architecture | SAP RAP (RESTful Application Programming Model) |
| Data Model | ABAP CDS Views — Interface + Consumption layers |
| API | OData V4 |
| UI | SAP Fiori Elements (List Report + Object Page) |
| Behavior | Managed RAP with Draft, strict mode 2 |
| IDE | SAP ADT (Eclipse) + abapGit |

---

## Prerequisites

- SAP S/4HANA on-premise or SAP BTP ABAP Environment
- SAP ADT (ABAP Development Tools) for Eclipse
- abapGit installed in the SAP system (`ZABAPGIT_STANDALONE`)
- Developer authorization in the SAP system

---

## Installation

1. Clone or download this repository
2. Open `ZABAPGIT_STANDALONE` in SAP GUI
3. Create a **New Offline** repository and link it to this package
4. Import the ZIP into your SAP system
5. Activate all objects in this order:
   1. DDIC Tables (persistent tables first, then draft tables)
   2. Interface CDS Views (`ZI_*`)
   3. Consumption CDS Views (`ZC_*`)
   4. Metadata Extensions (`ZME_*`)
   5. Abstract Entity (`ZD_REJECTREASON`)
   6. Behavior Definitions (`ZI_LEAVEREQUEST.bdef`, `ZC_LEAVEREQUEST.bdef`)
   7. Behavior Pool Class (`ZBP_I_LEAVEREQUEST`)
   8. Service Definition (`ZLEAVE_SRV`) + Service Binding (`ZLEAVE_UI_V4`)
6. Publish the Service Binding (`ZLEAVE_UI_V4`) in ADT
7. Add sample employee records to `ZLEAVE_EMP` (required for the `validateLeaveBalance` check)

---

## Notes

- **Authorization:** Currently set to `#NOT_REQUIRED` for development purposes. Production deployment should include proper DCLS (Access Control) implementation.
- **Attachments:** File content storage is not included due to on-premise constraints. Only metadata (filename, MIME type, size, uploader) is stored in `ZLEAVE_ATCH`. For production, SAP GOS or BTP Object Store integration is recommended.
- **Draft Tables:** Use camelCase field naming as required by the SAP RAP draft framework.
- **Approval Log:** An approval log entry is created automatically when `ApproveRequest` is called. The `RejectRequest` action takes a `ZD_REJECTREASON` parameter and stores the rejection reason on the leave request record.

---

## Author

**Gunel Samadzade**  
SAP ABAP Developer  
[GitHub](https://github.com/gulushazizova) · [LinkedIn](https://www.linkedin.com/in/gulush-azizova-545ab81a3)
