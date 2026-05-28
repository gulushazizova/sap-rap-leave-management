# 🏖️ SAP RAP Leave Management Application

![SAP](https://img.shields.io/badge/SAP-BTP%20%7C%20On--Premise-blue?style=for-the-badge&logo=sap)
![RAP](https://img.shields.io/badge/Architecture-RAP-teal?style=for-the-badge)
![OData](https://img.shields.io/badge/OData-V4-green?style=for-the-badge)
![Fiori](https://img.shields.io/badge/Fiori-Elements-orange?style=for-the-badge)
![ABAP](https://img.shields.io/badge/ABAP-Clean%20Core-darkblue?style=for-the-badge)

A full-stack **Leave Management System** built with **SAP RESTful Application Programming Model (RAP)** on SAP S/4HANA On-Premise. This project demonstrates enterprise-grade RAP development including draft handling, custom actions, validations, determinations, feature control, and OData V4 service exposure via Fiori Elements.

---

## 📐 Architecture Overview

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
│    ZC_LEAVEREQUEST │ ZC_APPROVALLOG │ ZC_ATTACHMENT  │
│         + Metadata Extensions (ZME_)                 │
└─────────────────────┬───────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────┐
│            INTERFACE CDS LAYER (ZI_ prefix)          │
│    ZI_LEAVEREQUEST │ ZI_APPROVALLOG │ ZI_ATTACHMENT  │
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
│  ZLEAVE__REQ │ ZLEAVE__LOG │ ZLEAVE_ATCH            │
│  + Draft Tables (_D suffix)  │ ZLEAVE_EMP            │
└─────────────────────────────────────────────────────┘
```

---

## 🗂️ Project Structure

### DDIC Tables (7)
| Table | Type | Description |
|-------|------|-------------|
| `ZLEAVE_EMP` | Master | Employee master data |
| `ZLEAVE__REQ` | Root | Leave requests |
| `ZLEAVE__REQ_D` | Draft | Leave request draft table |
| `ZLEAVE__LOG` | Child 1 | Approval log |
| `ZLEAVE__LOG_D` | Draft | Approval log draft table |
| `ZLEAVE_ATCH` | Child 2 | Attachments metadata |
| `ZLEAVE_ATCH_D` | Draft | Attachment draft table |

### Interface CDS Views (4)
| View | Type | Description |
|------|------|-------------|
| `ZI_LEAVEREQUEST` | Root View Entity | Compositions, associations, business logic layer |
| `ZI_APPROVALLOG` | View Entity | Child 1 — approval history |
| `ZI_LEAVEATTACHMENT` | View Entity | Child 2 — attachment metadata |
| `ZI_EMPLOYEE` | View Entity | Employee lookup with full-text search |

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
| `ZI_LEAVEREQUEST` | Managed, Draft-enabled | Full behavior — validations, determinations, actions |
| `ZC_LEAVEREQUEST` | Projection | Exposes actions and associations to UI |

### Behavior Pool (1)
| Class | Description |
|-------|-------------|
| `ZBP_I_LEAVEREQUEST` | ABAP implementation — all handlers |

### Service (2)
| Object | Description |
|--------|-------------|
| `ZLEAVE_SRV` | Service Definition |
| `ZLEAVE_UI_V4` | OData V4 UI Service Binding |

---

## ✨ Features

### RAP Framework Features
- ✅ **Managed Scenario** — framework handles CRUD persistence automatically
- ✅ **Draft Handling** — `with draft` — users can save incomplete records
- ✅ **Optimized Draft Activate** — `Activate optimized`
- ✅ **Total ETag** — optimistic locking with `LastChangedAt`
- ✅ **Numbered Keys** — `numbering : managed` for UUID auto-generation
- ✅ **Composition Tree** — Root → Child 1 (ApprovalLog) + Child 2 (Attachment)
- ✅ **Side Effects** — `StartDate`/`EndDate` changes trigger `TotalDays` recalculation
- ✅ **Feature Control** — instance-level dynamic button enable/disable based on Status
- ✅ **Abstract Entity** — `ZD_REJECTREASON` as action parameter type

### Business Logic
- ✅ **4 Custom Actions** — Submit, Approve, Reject (with parameter), Cancel
- ✅ **3 Validations** — date validation, leave balance check, status validation
- ✅ **3 Determinations** — auto-calculate total days, set initial status, set timestamps
- ✅ **Value Help** — Employee lookup with `@Consumption.valueHelpDefinition`
- ✅ **Approval Log** — every action automatically logged to child entity

### UI / Fiori Elements
- ✅ **List Report** — filterable by Leave Type, Start Date, End Date, Status
- ✅ **Object Page** — 3 facets: Basic Data, Date Information sections
- ✅ **3 Tabs** — General Information, Approval History, Attachments
- ✅ **Action Buttons** — Submit, Approve, Reject, Cancel on Object Page toolbar
- ✅ **Metadata Extensions** — annotations separated from CDS views

---

## 🔄 Leave Request Workflow

```
CREATE (Draft)
     │
     ▼
[DRAFT] ──── Submit ────▶ [SUBMITTED] ──── Approve ────▶ [APPROVED]
                │                    │
                │                    └──── Reject ─────▶ [REJECTED]
                │
                └──── Cancel ────▶ [CANCELLED]
```

---

## 🛠️ Technical Stack

| Component | Technology |
|-----------|------------|
| Backend | SAP ABAP (on-premise S/4HANA) |
| Architecture | SAP RAP (RESTful Application Programming) |
| Data Model | ABAP CDS Views (Interface + Consumption) |
| API | OData V4 |
| UI | SAP Fiori Elements (List Report + Object Page) |
| Behavior | Managed RAP with Draft |
| IDE | SAP ADT (Eclipse) + abapGit |

---

## 📋 Prerequisites

- SAP S/4HANA on-premise or SAP BTP ABAP Environment
- SAP ADT (ABAP Development Tools) for Eclipse
- abapGit installed in SAP system (`ZABAPGIT_STANDALONE`)
- Developer authorization in SAP system

---

## 🚀 Installation

1. Clone or download this repository
2. Open `ZABAPGIT_STANDALONE` in SAP GUI
3. Create **New Offline** repository, link to this package
4. Import ZIP into your SAP system
5. Activate all objects in this order:
   - DDIC Tables (persistent → draft)
   - Interface CDS Views
   - Consumption CDS Views
   - Metadata Extensions
   - Behavior Definitions
   - Behavior Pool Class
   - Service Definition + Binding
6. Publish Service Binding (`ZLEAVE_UI_V4`)
7. Add sample employee data to `ZLEAVE_EMP`

---

## 📝 Notes

- **Authorization**: Currently set to `#NOT_REQUIRED` for development purposes. Production deployment should include proper DCLS (Access Control) implementation.
- **Attachments**: File content storage is excluded due to on-premise type constraints. Metadata (filename, MIME type, size) is stored. For production, SAP GOS or BTP Object Store is recommended.
- **Draft Tables**: Follow camelCase field naming convention required by SAP RAP draft framework.

---

## 👩‍💻 Author

**Gunel Samadzade**  
SAP ABAP Developer  
[GitHub](https://github.com/gulushazizova) · [LinkedIn](www.linkedin.com/in/gulush-azizova-545ab81a3)

---

*Built with ❤️ using SAP RAP — RESTful Application Programming Model*
