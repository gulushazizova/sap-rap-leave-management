@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Employee - Interface View'
@Search.searchable: true

define view entity ZI_EMPLOYEE
  as select from zleave_emp

{
  key emp_id                          as EmpId,

  @Search.defaultSearchElement: true
  @Search.fuzzinessThreshold: 0.8
      first_name                      as FirstName,

  @Search.defaultSearchElement: true
  @Search.fuzzinessThreshold: 0.8
      last_name                       as LastName,

      email                           as Email,
      department                      as Department,
      manager_id                      as ManagerId,
      annual_leave_days               as AnnualLeaveDays,
      created_by                      as CreatedBy,
      created_at                      as CreatedAt,
      last_changed_by                 as LastChangedBy,
      last_changed_at                 as LastChangedAt,

      concat( first_name,
        concat( ' ', last_name ) )    as FullName
}
