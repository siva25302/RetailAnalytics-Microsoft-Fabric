"""Static allowlisted Gold model derived from the inspected Silver Delta schemas."""
from pathlib import Path
import json
ROOT=Path(__file__).parent
SOURCES = json.loads((ROOT / 'silver-source-schema.json').read_text(encoding='utf-8'))
DIMS={'Customer':('Customers','CustomerID','CustomerKey',2),'Product':('Products','ProductID','ProductKey',2),'Store':('Stores','StoreID','StoreKey',1),'Promotion':('Promotions','PromotionID','PromotionKey',1)}
FACTS={'Sales':('Sales','SalesKey',['SalesID']),'Returns':('Returns','ReturnKey',['ReturnID']),'Targets':('Targets','TargetKey',['Month','StoreID'])}
def width(name):return 128 if name.endswith('ID') else 512 if name.endswith('Name') or name=='ReturnReason' else 256
def sql_type(name,dtype):
    return {'string':f'varchar({width(name)})','integer':'int','long':'bigint','date':'date','timestamp':'datetime2(6)'}.get(dtype,dtype)
def col(name,typ,nullable=True,source=None,rule='Exact preservation'):return {'name':name,'type':typ,'nullable':nullable,'source':source,'rule':rule}
TABLES={}
for entity,(source,bk,sk,scd) in DIMS.items():
    fields=[col(sk,'bigint',False,rule='Transactional stable key allocation; 0 Unknown, Promotion -1 Nonpromotional')]
    fields += [col(n,sql_type(n,t),True,source+'.'+n) for n,t in SOURCES[source].items()]
    fields += [col('MemberType','varchar(24)',False,rule='BUSINESS / UNKNOWN / NONPROMOTIONAL'),col('GoldBatchID','varchar(64)',False),col('SourceRecordID','varchar(64)',True,source+'._source_record_id')]
    if scd==2:fields += [col('ValidFrom','datetime2(6)',False,rule='Actual first/change observation UTC; no invented history'),col('ValidTo','datetime2(6)',False,rule='Exclusive boundary'),col('IsCurrent','bit',False),col('IsInitialBaseline','bit',False)]
    if scd==2:fields += [col('ValidToDisplay','datetime2(6)',True,rule='Presentation only; exact open-ended sentinel maps to 9999-12-31 00:00:00; never use for SCD attribution'),col('ValidToSourceText','varchar(40)',True,rule='Exact canonical endpoint as ISO text with six fractional digits')]
    TABLES['Dim'+entity]=fields
TABLES['DimDate']=[col('DateKey','int',False,rule='YYYYMMDD; 0 Unknown')]+[col(n,t,True,rule='Gregorian calendar; no fiscal rules') for n,t in [('Date','date'),('Year','smallint'),('Quarter','smallint'),('MonthNumber','smallint'),('MonthName','varchar(16)'),('YearMonth','char(7)'),('YearMonthSort','int'),('DayOfWeek','smallint'),('DayName','varchar(16)')]]
REQ={'Sales':set(SOURCES['Sales'])-{'PromotionID'},'Returns':set(SOURCES['Returns'])-{'ReturnReason'},'Targets':set(SOURCES['Targets'])}
for fact,(source,sk,bks) in FACTS.items():
    fields=[col(sk,'bigint',False,rule='Persistent transactional allocation; unchanged reruns retain key')]
    fields += [col(n,sql_type(n,t),n not in REQ[fact],source+'.'+n) for n,t in SOURCES[source].items()]
    if fact=='Returns':fields += [col('StoreID','varchar(128)',False,'Sales.StoreID','Derive via unique SalesID, D03')]
    fields += [col(k,'bigint',False,rule='Validated conformed dimension lookup') for k in (['CustomerKey','ProductKey','StoreKey','PromotionKey'] if fact=='Sales' else ['CustomerKey','ProductKey','StoreKey'] if fact=='Returns' else ['StoreKey'])]
    fields += [col('DateKey' if fact=='Sales' else 'ReturnDateKey' if fact=='Returns' else 'MonthDateKey','int',False,rule='UTC sale / return calendar date / first-of-month target')]
    if fact in ('Sales','Returns'):fields += [col('CustomerBaselineAttributed','bit',False,rule='D01 explicit pre-observation fallback flag'),col('ProductBaselineAttributed','bit',False,rule='D01 explicit pre-observation fallback flag')]
    fields += [col('SourceWarningCodesJson','varchar(2048)',False,'Native Silver._dq_warning_codes','Canonical native array evidence; no recomputation'),col('SourceRecordID','varchar(64)',False,source+'._source_record_id'),col('SourceRecordHash','varchar(64)',False,source+'._source_record_hash'),col('SilverBatchID','varchar(64)',False,source+'._batch_id'),col('BronzeDeltaVersion','bigint',False,source+'._source_delta_version'),col('SilverDeltaVersion','bigint',False,rule='Verified Silver Delta snapshot version; separate from Bronze lineage'),col('SourceRuleVersion','varchar(256)',False,source+'._rule_version'),col('SourceProcessedAtUTC','datetime2(6)',False,source+'._processed_at_utc'),col('GoldBatchID','varchar(64)',False)]
    if fact=='Sales':fields += [col(n,'bit',False,'Native Silver warning array','Membership of preserved array') for n in ['PromotionPeriodWarning','PromotionDiscountWarning','OtherSourceWarning']]
    TABLES['Fact'+fact]=fields
KEYS={'Dim'+k:v[2] for k,v in DIMS.items()}|{'DimDate':'DateKey'}|{'Fact'+k:v[1] for k,v in FACTS.items()}
