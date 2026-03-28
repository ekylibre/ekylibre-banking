# Ekylibre Banking

Allow to grab bank data for bank statement and payments from GoCardless

## Description

Work with https://bankaccountdata.gocardless.com/

## QuickStart

Add into your .env NORDIGEN_SECRET_ID & NORDIGEN_SECRET_KEY

https://developer.gocardless.com/bank-account-data/quick-start-guide

## Documentation

### API

https://developer.gocardless.com/bank-account-data/overview

### Gem

https://github.com/nordigen/nordigen-ruby/tree/master

## Resources

Some resource exist on Github for UI

https://github.com/nordigen/nordigen-bank-ui

## TEST

In rails console

Launch the console

`rails c`

Swith to the current tenant

`Ekylibre::Tenant.switch 'your-tenant'`

Set the secrets

`SECRET_ID = ENV['NORDIGEN_SECRET_ID']`

`SECRET_KEY = ENV['NORDIGEN_SECRET_KEY']`

Initiate client

`@client = Nordigen::NordigenClient.new(secret_id: SECRET_ID, secret_key: SECRET_KEY)`

Get token

`@client.generate_token`

Get requisition id previously link to your cash (example of cash_id = 1)

`requisition_id = Preference.find_by(name: "requisition_id_cash_id_1")&.value`

Get requisition

`requisition = @client.requisition.get_requisition_by_id(requisition_id)`

Get one of the account in the requisition

`account_uuid = "26a85940-bec5-4c8f-yyyy-xxxxxxxxxxxxxxx"`

`account = @client.account(account_uuid)`

Get transaction of your account

`transactions = account.get_transactions.deep_symbolize_keys`

You will have something like that

```
{:transactions=>
  {:booked=>
    [{:entryReference=>"7679610090111",
      :bookingDate=>"2025-01-10",
      :valueDate=>"2025-01-11",
      :transactionAmount=>{:amount=>"-13.5", :currency=>"EUR"},
      :remittanceInformationUnstructuredArray=>["PRELEVEMENT Facture Crédit Agricole 2024-12"],
      :internalTransactionId=>"3eef3dae8d8df7a941957f8e358e9111"},
     {:entryReference=>"7678470318111",
      :bookingDate=>"2025-01-10",
      :valueDate=>"2025-01-10",
      :transactionAmount=>{:amount=>"-39.99", :currency=>"EUR"},
      :remittanceInformationUnstructuredArray=>["PRELEVEMENT Free Telecom", "Free HautDebit 1348095111", "FHD-1348095111", "42039111", "FR83ZZZ459111"],
      :internalTransactionId=>"7c5ba27460f7c13a4b57b55e25669111"},
      ...
```