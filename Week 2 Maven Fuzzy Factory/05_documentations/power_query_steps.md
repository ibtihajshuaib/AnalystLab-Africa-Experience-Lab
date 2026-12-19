# Power Query Transformation Steps
## order_item_refunds
```powerquery
let
    Source = Csv.Document(File.Contents("C:\Users\Bishir\Desktop\Maven Fuzzy Factory E-Commerce Analysis\01_raw_data\order_item_refunds.csv"),[Delimiter=",", Columns=5, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"order_item_refund_id", Int64.Type}, {"created_at", type text}, {"order_item_id", Int64.Type}, {"order_id", Int64.Type}, {"refund_amount_usd", type number}}),
    #"Changed Type with Locale" = Table.TransformColumnTypes(#"Changed Type", {{"created_at", type datetime}}, "en-US"),
    #"Removed Duplicates" = Table.Distinct(#"Changed Type with Locale", {"order_item_refund_id"})
in
    #"Removed Duplicates"
```

## order_items
```powerquery
    let
    Source = Csv.Document(File.Contents("C:\Users\Bishir\Desktop\Maven Fuzzy Factory E-Commerce Analysis\01_raw_data\order_items.csv"),[Delimiter=",", Columns=7, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"order_item_id", Int64.Type}, {"created_at", type text}, {"order_id", Int64.Type}, {"product_id", Int64.Type}, {"is_primary_item", Int64.Type}, {"price_usd", type number}, {"cogs_usd", type number}}),
    #"Changed Type with Locale" = Table.TransformColumnTypes(#"Changed Type", {{"created_at", type datetime}}, "en-US"),
    #"Removed Duplicates" = Table.Distinct(#"Changed Type with Locale", {"order_item_id"})
in
    #"Removed Duplicates"
```

## orders_mav
```powerquery
    let
    Source = Csv.Document(File.Contents("C:\Users\Bishir\Desktop\Maven Fuzzy Factory E-Commerce Analysis\01_raw_data\orders_mav.csv"),[Delimiter=",", Columns=8, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"order_id", Int64.Type}, {"created_at", type text}, {"website_session_id", Int64.Type}, {"user_id", Int64.Type}, {"primary_product_id", Int64.Type}, {"items_purchased", Int64.Type}, {"price_usd", type number}, {"cogs_usd", type number}}),
    #"Changed Type with Locale" = Table.TransformColumnTypes(#"Changed Type", {{"created_at", type datetime}}, "en-US"),
    #"Added Custom" = Table.AddColumn(#"Changed Type with Locale", "date", each Date.From([created_at])),
    #"Changed Type1" = Table.TransformColumnTypes(#"Added Custom",{{"date", type date}, {"order_id", Int64.Type}}),
    #"Removed Duplicates" = Table.Distinct(#"Changed Type1", {"order_id"})
in
    #"Removed Duplicates"
```

## products
```powerquery
    let
    Source = Csv.Document(File.Contents("C:\Users\Bishir\Desktop\Maven Fuzzy Factory E-Commerce Analysis\01_raw_data\products.csv"),[Delimiter=",", Columns=3, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"product_id", Int64.Type}, {"created_at", type text}, {"product_name", type text}}),
    #"Changed Type with Locale" = Table.TransformColumnTypes(#"Changed Type", {{"created_at", type datetime}}, "en-US"),
    #"Removed Duplicates" = Table.Distinct(#"Changed Type with Locale", {"product_id"})
in
    #"Removed Duplicates"
```

## website_sessions
```powerquery
    let
  Source = Csv.Document(File.Contents("C:\Users\Bishir\Desktop\Maven Fuzzy Factory E-Commerce Analysis\01_raw_data\website_sessions.csv"),
           [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
  Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
  Typed = Table.TransformColumnTypes(Promoted,
           {{"website_session_id", Int64.Type}, {"created_at", type datetime},
            {"user_id", Int64.Type}, {"is_repeat_session", Int64.Type}}, "en-US"),
  NullFix = Table.ReplaceValue(Typed, "NULL", null, Replacer.ReplaceValue,
           {"utm_source","utm_campaign","utm_content","http_referer"}),
  Channel = Table.AddColumn(NullFix, "marketing_source",
           each if [utm_source] <> null then [utm_source]
                else if [http_referer] = null then "direct" else "organic search", type text),
    #"Added Custom" = Table.AddColumn(Channel, "date", each Date.From([created_at])),
    #"Changed Type" = Table.TransformColumnTypes(#"Added Custom",{{"date", type date}}),
    #"Removed Duplicates" = Table.Distinct(#"Changed Type", {"website_session_id"})
in
  #"Removed Duplicates"
```