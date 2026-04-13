@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Policy'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_POLICY_CB25
  as select from zpolicy_cb25
  composition [0..*] of ZI_CLAIM_CB25 as _Claims
{
  key policy_id       as PolicyId,
      customer_name   as CustomerName,
      policy_type     as PolicyType,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      premium_amount  as PremiumAmount,
      currency_code   as CurrencyCode,
      start_date      as StartDate,
      end_date        as EndDate,
      status          as Status,

      @Semantics.user.createdBy: true
      created_by      as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at      as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at as LastChangedAt,

      /* Public Associations */
      _Claims
}
