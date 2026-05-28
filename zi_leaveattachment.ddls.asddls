@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Leave Attachment - Interface View'

define view entity ZI_LEAVEATTACHMENT
  as select from zleave_atch

  association to parent ZI_LEAVEREQUEST as _LeaveRequest
    on $projection.RequestUuid = _LeaveRequest.RequestUuid

{
  key attach_uuid     as AttachUuid,
  key request_uuid    as RequestUuid,
      file_name       as FileName,
      mime_type       as MimeType,
      file_size       as FileSize,
      uploaded_by     as UploadedBy,
      uploaded_at     as UploadedAt,
      last_changed_at as LastChangedAt,

      _LeaveRequest
}
