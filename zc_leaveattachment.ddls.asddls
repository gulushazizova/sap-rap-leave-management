@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Leave Attachment - Consumption View'

define view entity ZC_LEAVEATTACHMENT
  as projection on ZI_LEAVEATTACHMENT

{
  key AttachUuid,
  key RequestUuid,
      FileName,
      MimeType,
      FileSize,
      UploadedBy,
      UploadedAt,
      LastChangedAt,

      _LeaveRequest : redirected to parent ZC_LEAVEREQUEST
}
