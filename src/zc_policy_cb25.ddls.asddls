@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Policy'
@Metadata.allowExtensions: true
define root view entity ZC_POLICY_CB25
  provider contract transactional_query
  as projection on ZI_POLICY_CB25
{
  key PolicyId,
      CustomerName,
      PolicyType,
      PremiumAmount,
      CurrencyCode,
      StartDate,
      EndDate,
      Status,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,

      /* Associations */
      _Claims : redirected to composition child ZC_CLAIM_CB25
}
